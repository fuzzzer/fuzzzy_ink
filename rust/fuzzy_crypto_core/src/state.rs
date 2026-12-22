//! Per-chat state — the body of every sealed `<chat_id>.state` file (plan §B.6).
//!
//! `serde` here is for the file body only; nothing in this module is a wire
//! format. The Olm pickles are serialised as the structs vodozemac ships, never
//! through `AccountPickle::encrypt` (deterministic IV, 8-byte MAC — pitfall §F.12).

use std::io::{self, Write};

use serde::{Deserialize, Serialize};
use vodozemac::olm::{Account, AccountPickle, Session, SessionPickle};
use zeroize::{Zeroize, ZeroizeOnDrop, Zeroizing};

use crate::error::CoreError;
use crate::pq::{ChatIds, PqState};

/// The state body version written into every file (PQ_LAYER.md §12.2): 2
/// since the post-quantum layer, with a present `pq`. Version 1 is read and
/// migrated in memory ([`LEGACY_STATE_FORMAT_VERSION`]); anything else is
/// `UnsupportedFormat`.
pub const STATE_FORMAT_VERSION: u8 = 2;
/// The state body version every build before the post-quantum layer wrote.
pub const LEGACY_STATE_FORMAT_VERSION: u8 = 1;

/// Serialises `value` as JSON into an **exactly sized** `Zeroizing` buffer.
///
/// `serde_json::to_vec` starts at 128 bytes and doubles, so for anything larger
/// it reallocates and each freed block keeps an unwiped partial copy of the
/// secret (a ~542 B account pickle reallocates three times; a 5×40-skipped-keys
/// state reaches > 30 KiB) — pitfall §F.11. Count the bytes with a
/// zero-allocation writer first, allocate once, then serialise into it, so the
/// only heap copy is the one `Zeroizing` wipes. Shared by `seal_state`,
/// [`ChatState::account`] and [`ChatState::session`] (F2-2 R1, F2-3 R4).
pub(crate) fn serialize_exact<T: Serialize>(value: &T) -> Result<Zeroizing<Vec<u8>>, CoreError> {
    struct Counter(usize);
    impl Write for Counter {
        fn write(&mut self, buf: &[u8]) -> io::Result<usize> {
            self.0 += buf.len();
            Ok(buf.len())
        }
        fn flush(&mut self) -> io::Result<()> {
            Ok(())
        }
    }

    let mut counter = Counter(0);
    serde_json::to_writer(&mut counter, value).map_err(|_| CoreError::Internal)?;
    let mut buffer = Zeroizing::new(Vec::with_capacity(counter.0));
    serde_json::to_writer(&mut *buffer, value).map_err(|_| CoreError::Internal)?;
    Ok(buffer)
}

/// Which side of the handshake this device took.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize, Zeroize)]
pub enum Role {
    Inviter,
    Accepter,
}

/// Everything the core remembers about one chat. Zeroised on drop; the two
/// pickles are skipped because vodozemac already zeroises the key material they
/// hold when they drop (plan §A.2).
#[derive(Serialize, Deserialize, ZeroizeOnDrop)]
pub struct ChatState {
    pub format_version: u8,
    pub role: Role,
    pub chat_id: String,
    #[zeroize(skip)]
    pub account: AccountPickle,
    #[zeroize(skip)]
    pub session: Option<SessionPickle>,
    pub our_ed25519: [u8; 32],
    pub peer_curve25519: Option<[u8; 32]>,
    pub peer_ed25519: Option<[u8; 32]>,
    pub send_counter: u64,
    pub recv_highest: u64,
    pub recv_seen_bitmap: u64,
    pub verified: bool,
    pub last_invitation: Option<Vec<u8>>,
    pub last_acceptance: Option<Vec<u8>>,
    /// Seals this chat's message history (owner decision D-1, F2-12): 32 random
    /// bytes drawn when the chat's own key material is created, never derived
    /// from the store key, so one chat's key opens no other chat's history.
    /// Wiped with the rest of the state; lives only inside the sealed file.
    pub history_key: [u8; 32],
    /// The safety-pictures secret `r` (PROTOCOL.md §5.2). The inviter draws it
    /// with the chat and reveals it on every A→B message; the accepter stores
    /// it once a revealed value matches [`ChatState::pictures_commit`]. Absent
    /// (and not written) for chats paired before the pictures existed, so their
    /// state files stay exactly as they were.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pictures_secret: Option<[u8; 32]>,
    /// Accepter only: the commitment from the invitation it accepted, or `None`
    /// for a plain `0x01` invitation (no pictures for that chat).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pictures_commit: Option<[u8; 32]>,
    /// Accepter only, sticky: a revealed secret did not match the commitment.
    /// The pictures are never shown again for this chat; the app warns instead.
    #[serde(default, skip_serializing_if = "is_false")]
    pub pictures_mismatch: bool,
    /// Whether `verified` was set by the safety pictures (a one-guess, 32-bit
    /// check) rather than by the full 60-digit number. Only meaningful while
    /// `verified` is true; a later pictures mismatch clears a pictures-based
    /// check but never a number-based one. Absent (false) in older files: a
    /// check from before the pictures came from the number.
    #[serde(default, skip_serializing_if = "is_false")]
    pub verified_by_pictures: bool,
    /// Results whose key is spent but which the app has not yet saved
    /// (PROTOCOL.md §10.3a): kept by the same atomic write that spends the
    /// key, removed when the app acknowledges its own save. Omitted when
    /// empty, so a state without any writes the bytes it wrote before.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub pending: Vec<PendingItem>,
    /// Keys of received files whose container was proven damaged
    /// (PROTOCOL.md §10.3a), oldest first, at most [`MAX_DAMAGED_FILES`].
    /// Omitted when empty.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub damaged: Vec<DamagedFile>,
    /// The post-quantum layer's state (PQ_LAYER.md §12.1), written last.
    /// Always present in a version 2 body; absent in version 1, which
    /// `store::open_state` migrates (§12.3).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pq: Option<PqState>,
}

/// What a [`PendingItem`] holds the result of.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize, Zeroize)]
pub enum PendingKind {
    /// An opened message: `row` is its history row, `seal` its text.
    ReceivedText,
    /// A sent message: `row` is its history row, `seal` its text.
    SentText,
    /// A received chat file: `row` is the app's tag for the kept container
    /// (its stored path), `seal` the kept file key, `name` the sender's name.
    ReceivedFile,
    /// A completed handshake (inviter): `row` is the acceptance text.
    Paired,
}

/// One result the core has spent a key for and the app has not yet
/// acknowledged (PROTOCOL.md §10.3a). Holds no plaintext and no key: a text
/// is sealed under the chat's history key, bound to its row, exactly as the
/// history row the app writes from it.
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PendingItem {
    /// 16 lowercase hex characters, unique within the chat.
    pub receipt: String,
    pub kind: PendingKind,
    pub row: Vec<u8>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub seal: Vec<u8>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    /// A received file only: the fingerprint of its container's header
    /// ([`crate::files::header_fingerprint`]), so the key can wait for an
    /// intact copy when this one turns out damaged (see [`DamagedFile`]).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub header: Option<[u8; 16]>,
    /// A received file only, when its key came from [`ChatState::damaged`]
    /// (an earlier copy of the container proved damaged): how long the key
    /// has waited already. Carried through the retry so that showing a
    /// damaged copy again never starts the wait over.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub waited: Option<DamagedWait>,
}

/// How long a damaged file's key has waited for an intact copy, counted
/// both ways from the first proof of damage (PROTOCOL.md §10.3a).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize, Zeroize)]
pub struct DamagedWait {
    /// Results kept in the chat since the key was first set aside.
    pub age: u32,
    /// The device's clock time (seconds since 1970) after which the key is
    /// dropped: the first proof of damage plus [`DAMAGED_FILE_KEPT_SECS`].
    pub until: u64,
}

impl DamagedWait {
    /// A wait that starts at `now`.
    fn starting(now: u64) -> Self {
        Self {
            age: 0,
            until: now.saturating_add(DAMAGED_FILE_KEPT_SECS),
        }
    }

    /// Whether the key must go: [`DAMAGED_FILE_KEPT_FOR`] results were kept
    /// since, the time is up, or the clock stands further before the end
    /// than a whole wait (it was set back; the wait is never made longer).
    fn over(self, now: u64) -> bool {
        self.age >= DAMAGED_FILE_KEPT_FOR
            || now >= self.until
            || self.until - now > DAMAGED_FILE_KEPT_SECS
    }
}

/// The key of a received file whose container was proven damaged after its
/// key message was spent (PROTOCOL.md §10.3a): the sealed file key (as a
/// kept result holds it) waits here for an intact copy of the same
/// container, which the spent key message could never open again.
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct DamagedFile {
    /// [`crate::files::header_fingerprint`] of the container's header.
    pub header: [u8; 16],
    /// The kept file key seal (`0x20`, under the chat's history key).
    pub seal: Vec<u8>,
    /// The sender's file name, made safe.
    pub name: String,
    /// How long it has waited, from the first proof of damage.
    pub wait: DamagedWait,
}

/// Most unsaved results one chat keeps (PROTOCOL.md §10.3a).
pub const MAX_PENDING_ITEMS: usize = 32;
/// Most bytes (`row`, `seal`, `name`) of one kept result. Nothing the core
/// keeps comes near it: the largest is a text of [`crate::messages::MAX_TEXT_LEN`]
/// with its blob, about 2.5 MiB, far below what the app's database takes in
/// one row — so no kept result is ever too large to save.
pub const MAX_PENDING_ITEM_BYTES: usize = 3 << 20;
/// Most bytes one chat keeps in all. At least two results of the largest
/// size fit, so one result the app has not saved yet never stops the next.
pub const MAX_PENDING_BYTES: usize = 8 << 20;
/// Most damaged files one chat keeps a key for; the oldest goes first.
pub const MAX_DAMAGED_FILES: usize = 4;
/// A damaged file's key is dropped once this many further results were kept
/// in the chat (the width of the counter window), counted from the first
/// proof of damage: showing the damaged copy again does not start it over.
pub const DAMAGED_FILE_KEPT_FOR: u32 = 64;
/// A damaged file's key is dropped at the latest this many seconds (seven
/// days) after the first proof of damage, whatever else happens in the
/// chat. With [`DAMAGED_FILE_KEPT_FOR`] the forward-secrecy bound of the
/// wait for an intact copy.
pub const DAMAGED_FILE_KEPT_SECS: u64 = 7 * 24 * 60 * 60;

impl PendingItem {
    fn size(&self) -> usize {
        self.row.len() + self.seal.len() + self.name.as_ref().map_or(0, String::len)
    }
}

/// `skip_serializing_if` helper: keep `false` out of the file body.
fn is_false(value: &bool) -> bool {
    !*value
}

impl ChatState {
    /// A freshly created chat: no session, no peer, nothing sent or received.
    pub fn new(
        role: Role,
        chat_id: String,
        account: AccountPickle,
        our_ed25519: [u8; 32],
        history_key: [u8; 32],
    ) -> Self {
        Self {
            format_version: STATE_FORMAT_VERSION,
            role,
            chat_id,
            account,
            session: None,
            our_ed25519,
            peer_curve25519: None,
            peer_ed25519: None,
            send_counter: 0,
            recv_highest: 0,
            recv_seen_bitmap: 0,
            verified: false,
            last_invitation: None,
            last_acceptance: None,
            history_key,
            pictures_secret: None,
            pictures_commit: None,
            pictures_mismatch: false,
            verified_by_pictures: false,
            pending: Vec::new(),
            damaged: Vec::new(),
            pq: Some(PqState::default()),
        }
    }

    /// A state body as every build before the post-quantum layer wrote it:
    /// version 1, no `pq`. Test-only: the `state_file` vector and the
    /// migration tests.
    #[cfg(test)]
    pub fn new_legacy(
        role: Role,
        chat_id: String,
        account: AccountPickle,
        our_ed25519: [u8; 32],
        history_key: [u8; 32],
    ) -> Self {
        let mut state = Self::new(role, chat_id, account, our_ed25519, history_key);
        state.format_version = LEGACY_STATE_FORMAT_VERSION;
        state.pq = None;
        state
    }

    /// The post-quantum state; every loaded or new state has one (`Internal`
    /// otherwise).
    pub fn pq(&self) -> Result<&PqState, CoreError> {
        self.pq.as_ref().ok_or(CoreError::Internal)
    }

    /// Keeps a spent key's result until the app acknowledges it and returns
    /// the item's receipt. Over a bound ([`MAX_PENDING_ITEMS`],
    /// [`MAX_PENDING_ITEM_BYTES`], [`MAX_PENDING_BYTES`]) it is `Io`: called
    /// inside `with_state_mut`, the error discards the whole mutation, so the
    /// key stays unspent.
    pub fn keep_pending(
        &mut self,
        kind: PendingKind,
        row: Vec<u8>,
        seal: Vec<u8>,
        name: Option<String>,
    ) -> Result<String, CoreError> {
        let mut item = PendingItem {
            receipt: String::new(),
            kind,
            row,
            seal,
            name,
            header: None,
            waited: None,
        };
        let used: usize = self.pending.iter().map(PendingItem::size).sum();
        if self.pending.len() >= MAX_PENDING_ITEMS
            || item.size() > MAX_PENDING_ITEM_BYTES
            || used.saturating_add(item.size()) > MAX_PENDING_BYTES
        {
            return Err(CoreError::Io);
        }
        let receipt = loop {
            let bytes: [u8; 8] = crate::store::random_array()?;
            let receipt: String = bytes.iter().map(|byte| format!("{byte:02x}")).collect();
            if !self.pending.iter().any(|kept| kept.receipt == receipt) {
                break receipt;
            }
        };
        item.receipt.clone_from(&receipt);
        self.pending.push(item);
        // The wait of a damaged file's key is counted in kept results, also
        // while the key is out for another try (the item just added carries
        // its own count already).
        for waiting in self.pending.iter_mut().rev().skip(1) {
            if let Some(wait) = waiting.waited.as_mut() {
                wait.age = wait.age.saturating_add(1);
            }
        }
        for kept in &mut self.damaged {
            kept.wait.age = kept.wait.age.saturating_add(1);
        }
        self.damaged
            .retain(|kept| kept.wait.age < DAMAGED_FILE_KEPT_FOR);
        Ok(receipt)
    }

    /// [`ChatState::keep_pending`] for a received file, remembering the
    /// fingerprint of its container's header and, for a key that came from
    /// [`ChatState::take_damaged`], how long it has waited (`waited`, this
    /// kept result counted in).
    pub fn keep_pending_file(
        &mut self,
        tag: Vec<u8>,
        seal: Vec<u8>,
        name: String,
        header: [u8; 16],
        waited: Option<DamagedWait>,
    ) -> Result<String, CoreError> {
        let receipt = self.keep_pending(PendingKind::ReceivedFile, tag, seal, Some(name))?;
        if let Some(item) = self.pending.last_mut() {
            item.header = Some(header);
            item.waited = waited.map(|wait| DamagedWait {
                age: wait.age.saturating_add(1),
                until: wait.until,
            });
        }
        Ok(receipt)
    }

    /// Drops every damaged file's key whose wait is over at `now` (the
    /// device's clock, seconds since 1970). `true` when one was dropped.
    /// Run before every state change and at every unlock, so the bound holds
    /// in a chat where nothing else happens.
    pub fn expire_damaged(&mut self, now: u64) -> bool {
        let before = self.damaged.len();
        self.damaged.retain(|kept| !kept.wait.over(now));
        self.damaged.len() != before
    }

    /// Whether [`ChatState::expire_damaged`] would drop a key at `now`.
    pub fn has_expired_damaged(&self, now: u64) -> bool {
        self.damaged.iter().any(|kept| kept.wait.over(now))
    }

    /// Drops the kept result of `receipt` (the app saved it, or gave it up).
    /// `damaged`: the run of this received file proved its container
    /// damaged — then the file key is not dropped but waits in
    /// [`ChatState::damaged`] for an intact copy of the same container, for
    /// what is left of its wait: a key that waited before (`waited` on the
    /// item) goes on from there, a first proof of damage starts at `now`.
    pub fn acknowledge(&mut self, receipt: &str, damaged: bool, now: u64) {
        let Some(position) = self.pending.iter().position(|item| item.receipt == receipt) else {
            return;
        };
        let item = self.pending.remove(position);
        if !damaged || item.kind != PendingKind::ReceivedFile {
            return;
        }
        let (Some(header), Some(name)) = (item.header, item.name.clone()) else {
            return;
        };
        let wait = item.waited.unwrap_or_else(|| DamagedWait::starting(now));
        self.damaged.retain(|kept| kept.header != header);
        if wait.over(now) {
            return;
        }
        while self.damaged.len() >= MAX_DAMAGED_FILES {
            self.damaged.remove(0);
        }
        self.damaged.push(DamagedFile {
            header,
            seal: item.seal.clone(),
            name,
            wait,
        });
    }

    /// Takes the waiting key of the damaged file whose container header has
    /// this fingerprint, if there is one.
    pub fn take_damaged(&mut self, header: &[u8; 16]) -> Option<DamagedFile> {
        let position = self
            .damaged
            .iter()
            .position(|kept| kept.header == *header)?;
        Some(self.damaged.remove(position))
    }

    /// Mutable [`ChatState::pq`].
    pub fn pq_mut(&mut self) -> Result<&mut PqState, CoreError> {
        self.pq.as_mut().ok_or(CoreError::Internal)
    }

    /// Our Curve25519 identity key, from the account.
    pub fn our_curve25519(&self) -> Result<[u8; 32], CoreError> {
        Ok(self.account()?.curve25519_key().to_bytes())
    }

    /// The chat id and the four identity keys ordered by role (A = inviter),
    /// for a re-key transcript. `Internal` without a peer.
    pub(crate) fn chat_ids(&self) -> Result<ChatIds<'_>, CoreError> {
        let ours = (self.our_ed25519, self.our_curve25519()?);
        let peer = (
            self.peer_ed25519.ok_or(CoreError::Internal)?,
            self.peer_curve25519.ok_or(CoreError::Internal)?,
        );
        let (a, b) = match self.role {
            Role::Inviter => (ours, peer),
            Role::Accepter => (peer, ours),
        };
        Ok(ChatIds {
            chat_id: &self.chat_id,
            a_ed25519: a.0,
            a_curve25519: a.1,
            b_ed25519: b.0,
            b_curve25519: b.1,
        })
    }

    /// The live Olm account behind the stored pickle. `AccountPickle` is not
    /// `Clone` and `Account::from_pickle` moves, so the copy goes through the
    /// pickle's serde form in a residue-free `Zeroizing` buffer (pitfalls §F.11,
    /// §F.12). Write the mutated account back with `account.pickle()`.
    pub fn account(&self) -> Result<Account, CoreError> {
        let json = serialize_exact(&self.account)?;
        let pickle: AccountPickle =
            serde_json::from_slice(&json).map_err(|_| CoreError::Internal)?;
        Ok(Account::from_pickle(pickle))
    }

    /// The live Olm session behind the stored pickle, or `None` for a chat that
    /// is not yet connected. `SessionPickle` is not `Clone` either, so the copy
    /// goes through the same residue-free serde path as [`account`](Self::account)
    /// (pitfalls §F.11, §F.12). Write the ratcheted session back with
    /// `session.pickle()`.
    pub fn session(&self) -> Result<Option<Session>, CoreError> {
        match &self.session {
            None => Ok(None),
            Some(pickle) => {
                let json = serialize_exact(pickle)?;
                let restored: SessionPickle =
                    serde_json::from_slice(&json).map_err(|_| CoreError::Internal)?;
                Ok(Some(Session::from_pickle(restored)))
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const CHAT_ID: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";

    #[test]
    fn account_serialises_into_an_exactly_sized_buffer() {
        let account = Account::new();
        let our_ed25519 = *account.ed25519_key().as_bytes();
        let state = ChatState::new(
            Role::Inviter,
            CHAT_ID.into(),
            account.pickle(),
            our_ed25519,
            [0x55; 32],
        );

        let body = serialize_exact(&state.account).unwrap();
        assert!(
            body.len() > 400,
            "an account pickle is ~542 B, enough to force reallocation: {} B",
            body.len()
        );
        assert_eq!(
            body.capacity(),
            body.len(),
            "the buffer is sized exactly and never reallocates"
        );

        // And `account()` reconstructs the same identity key.
        assert_eq!(
            *state.account().unwrap().ed25519_key().as_bytes(),
            our_ed25519
        );
        assert!(state.session().unwrap().is_none());
    }
}
