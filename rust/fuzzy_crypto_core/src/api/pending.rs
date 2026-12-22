//! Results the core has spent a key for and the app has not yet saved
//! (PROTOCOL.md §10.3a).
//!
//! The spending calls here do what `decrypt_text`, `encrypt_text` and
//! `complete_handshake` do and, in the same atomic state write, keep the
//! result: the text sealed under the chat's history key, bound to its history
//! row, or the acceptance. The app writes its own record, then acknowledges
//! the receipt; whatever it never acknowledged (a kill, a database error, a
//! lock in between) it reads back with [`CryptoCore::pending_items`] at the
//! next unlock. The rule "state is on disk before a result is returned" holds
//! as before; now the result is on disk too.

use flutter_rust_bridge::frb;

use crate::api::core::CryptoCore;
use crate::api::pairing::ChatStatus;
use crate::error::CoreError;
use crate::formats::{decode_pasted, encode_text, TEXT_PREFIX};
use crate::state::{ChatState, PendingKind as StoredKind};
use crate::store::{seal_local, validate_chat_id};
use crate::{messages, pairing};

/// Direction byte of a sent history row (PROTOCOL.md §10.4).
const ROW_SENT: u8 = 0x01;
/// Direction byte of a received history row.
const ROW_RECEIVED: u8 = 0x00;

/// The history row of a message (PROTOCOL.md §10.4): the direction byte ‖
/// the blob's text without `Fuzz/`. Formed here from the blob's bytes, never
/// taken from the caller, so the seal kept with it always opens for exactly
/// the row the app writes from it.
fn history_row(direction: u8, blob_text: &str) -> Result<Vec<u8>, CoreError> {
    let body = blob_text
        .strip_prefix(TEXT_PREFIX)
        .ok_or(CoreError::Internal)?;
    let mut row = Vec::with_capacity(1 + body.len());
    row.push(direction);
    row.extend_from_slice(body.as_bytes());
    Ok(row)
}

/// An opened message and what keeps it until the app has saved it.
#[frb(non_opaque)]
pub struct OpenedText {
    pub text: String,
    /// The history row to write (PROTOCOL.md §10.4): `00` ‖ the blob's text
    /// without `Fuzz/`, whitespace removed.
    pub row: Vec<u8>,
    /// The `0x20` history seal of `text` for `row`: the row's
    /// `sealedPlaintext`.
    pub seal: Vec<u8>,
    pub receipt: String,
}

/// A sent message and what keeps it until the app has saved it.
#[frb(non_opaque)]
pub struct SentText {
    /// The `Fuzz/` message blob.
    pub blob: String,
    /// The history row to write: `01` ‖ `blob` without `Fuzz/`.
    pub row: Vec<u8>,
    /// The `0x20` history seal of the text for `row`.
    pub seal: Vec<u8>,
    pub receipt: String,
}

/// What a pending item holds the result of.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PendingKind {
    /// An opened message: `row` is its history row binding, `seal` its text.
    ReceivedText,
    /// A sent message: `row` is its history row binding, `seal` its text.
    SentText,
    /// A received chat file: `row` is the app's tag for the kept container,
    /// `seal` the kept file key, `name` the sender's file name.
    ReceivedFile,
    /// A completed handshake on the inviter's side: `row` is the acceptance.
    Paired,
}

/// One result still waiting for the app's acknowledgement.
#[frb(non_opaque)]
pub struct PendingEntry {
    pub receipt: String,
    pub kind: PendingKind,
    pub row: Vec<u8>,
    pub seal: Vec<u8>,
    pub name: Option<String>,
}

/// A chat the store holds a state file for.
#[frb(non_opaque)]
pub struct StoredChat {
    pub chat_id: String,
    pub status: ChatStatus,
    /// How many results wait for the app's acknowledgement.
    pub pending: u32,
}

impl From<StoredKind> for PendingKind {
    fn from(kind: StoredKind) -> Self {
        match kind {
            StoredKind::ReceivedText => Self::ReceivedText,
            StoredKind::SentText => Self::SentText,
            StoredKind::ReceivedFile => Self::ReceivedFile,
            StoredKind::Paired => Self::Paired,
        }
    }
}

fn status_of(state: &ChatState) -> ChatStatus {
    if state.session.is_some() {
        ChatStatus::Connected
    } else {
        ChatStatus::Invited
    }
}

impl CryptoCore {
    /// [`CryptoCore::decrypt_text`], and in the same state write the text
    /// sealed under the chat's history key for its history row (direction
    /// `00` ‖ the blob's text without `Fuzz/`, formed here) and kept until
    /// [`CryptoCore::acknowledge`]. Every failure of `decrypt_text` is the
    /// same here and spends nothing; a chat with too many unsaved results is
    /// `Io`, also before anything is spent. A blob longer than any message
    /// this build makes ([`messages::MAX_MESSAGE_BLOB_LEN`]) is
    /// `UnsupportedFormat` before any key is touched.
    pub fn decrypt_text_kept(
        &mut self,
        chat_id: String,
        blob: String,
    ) -> Result<OpenedText, CoreError> {
        validate_chat_id(&chat_id)?;
        let (_, bytes) = decode_pasted(&blob)?;
        messages::check_blob_len(&bytes)?;
        let row = history_row(ROW_RECEIVED, &encode_text(&bytes))?;
        self.opened_mut()?.with_state_mut(&chat_id, |state| {
            let text = messages::decrypt_text(state, &bytes)?;
            let seal = seal_local(&state.history_key, &chat_id, &row, text.as_bytes())?;
            let receipt =
                state.keep_pending(StoredKind::ReceivedText, row.clone(), seal.clone(), None)?;
            Ok(OpenedText {
                text,
                row,
                seal,
                receipt,
            })
        })
    }

    /// [`CryptoCore::encrypt_text`], and in the same state write the text
    /// sealed under the chat's history key for the sent row (direction `01`
    /// ‖ the blob text without `Fuzz/`) and kept, with the blob, until
    /// [`CryptoCore::acknowledge`]. A chat with too many unsaved results is
    /// `Io`, and a text over [`messages::MAX_TEXT_LEN`] UTF-8 bytes is
    /// `UnsupportedFormat`, before the counter or a key is spent.
    pub fn encrypt_text_kept(
        &mut self,
        chat_id: String,
        text: String,
    ) -> Result<SentText, CoreError> {
        validate_chat_id(&chat_id)?;
        self.opened_mut()?.with_state_mut(&chat_id, |state| {
            let blob = messages::encrypt_text(state, &text)?;
            let row = history_row(ROW_SENT, &blob)?;
            let seal = seal_local(&state.history_key, &chat_id, &row, text.as_bytes())?;
            let receipt =
                state.keep_pending(StoredKind::SentText, row.clone(), seal.clone(), None)?;
            Ok(SentText {
                blob,
                row,
                seal,
                receipt,
            })
        })
    }

    /// [`CryptoCore::complete_handshake`], and in the same state write the
    /// acceptance (its text without whitespace) kept until
    /// [`CryptoCore::acknowledge`], so an app killed before it marked the
    /// chat connected can finish that at the next unlock. Returns the
    /// receipt.
    pub fn complete_handshake_kept(
        &mut self,
        chat_id: String,
        acceptance: String,
    ) -> Result<String, CoreError> {
        validate_chat_id(&chat_id)?;
        let store = self.opened_mut()?;
        let (_, blob) = decode_pasted(&acceptance)?;
        let verified = pairing::verify_acceptance(&chat_id, &blob)?;
        store.with_state_mut(&chat_id, |state| {
            pairing::complete_handshake(state, &verified)?;
            state.keep_pending(
                StoredKind::Paired,
                encode_text(&blob).into_bytes(),
                Vec::new(),
                None,
            )
        })
    }

    /// Every result of `chat_id` still waiting for the app, oldest first.
    /// Read-only: nothing is written.
    pub fn pending_items(&mut self, chat_id: String) -> Result<Vec<PendingEntry>, CoreError> {
        validate_chat_id(&chat_id)?;
        self.opened_mut()?.with_state(&chat_id, |state| {
            state
                .pending
                .iter()
                .map(|item| PendingEntry {
                    receipt: item.receipt.clone(),
                    kind: item.kind.into(),
                    row: item.row.clone(),
                    seal: item.seal.clone(),
                    name: item.name.clone(),
                })
                .collect()
        })
    }

    /// The app has saved the result of `receipt`: it is dropped from the
    /// chat's state (atomic write). A receipt the chat does not hold (already
    /// acknowledged) and a chat the store no longer has are success, so the
    /// app may acknowledge any number of times. The app acknowledges only
    /// after its own write is durable (PROTOCOL.md §10.3a): this write is
    /// synced to disk, so a kept result must never be dropped ahead of the
    /// record that replaces it.
    ///
    /// One exception to "dropped": a received file whose run in this process
    /// proved its container damaged keeps its file key in the chat's state
    /// (bounded, see [`crate::state::DamagedFile`]), so an intact copy of
    /// the same container still opens although its key message is spent.
    /// An acknowledgement whose state write failed (`Io`) changed nothing,
    /// the word of damage included: acknowledging again is the same call.
    pub fn acknowledge(&mut self, chat_id: String, receipt: String) -> Result<(), CoreError> {
        validate_chat_id(&chat_id)?;
        let store = self.opened_mut()?;
        let held = match store.with_state(&chat_id, |state| {
            state.pending.iter().any(|item| item.receipt == receipt)
        }) {
            Ok(held) => held,
            Err(CoreError::UnknownChat) => return Ok(()),
            Err(error) => return Err(error),
        };
        if !held {
            return Ok(());
        }
        // The word of damage is only read here and forgotten once the write
        // is on disk: a write that fails leaves the kept result and the word
        // as they were, so the app's next acknowledgement does the same.
        let damaged = crate::api::files::is_damaged_run(&receipt);
        let now = crate::store::now_secs();
        store.with_state_mut(&chat_id, |state| {
            state.acknowledge(&receipt, damaged, now);
            Ok(())
        })?;
        crate::api::files::forget_damaged_run(&receipt);
        Ok(())
    }

    /// Every chat the store holds a state file for, with its handshake
    /// status and its number of unsaved results, sorted by chat id. A state
    /// that does not open (damaged, or written by a newer build) is left
    /// out, never an error for the whole list. Also drops, with one state
    /// write per chat that has one, every damaged file's key whose wait is
    /// over (PROTOCOL.md §10.3a).
    pub fn stored_chats(&mut self) -> Result<Vec<StoredChat>, CoreError> {
        let store = self.opened_mut()?;
        let mut chats = Vec::new();
        let now = crate::store::now_secs();
        for chat_id in store.chat_ids()? {
            // The app asks at every unlock: the moment a damaged file's key
            // whose time is up leaves a chat in which nothing else happens.
            // (`with_state_mut` drops them before it writes.) A failure here
            // never hides the chat; the next state change drops them too.
            if matches!(
                store.with_state(&chat_id, |state| state.has_expired_damaged(now)),
                Ok(true)
            ) {
                let _ = store.with_state_mut(&chat_id, |_| Ok(()));
            }
            if let Ok((status, pending)) = store.with_state(&chat_id, |state| {
                (
                    status_of(state),
                    u32::try_from(state.pending.len()).unwrap_or(u32::MAX),
                )
            }) {
                chats.push(StoredChat {
                    chat_id,
                    status,
                    pending,
                });
            }
        }
        Ok(chats)
    }
}

#[cfg(test)]
mod tests;
