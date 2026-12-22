//! Text messages on the live Olm session (plan §B.2 step 4, §B.4), with the
//! post-quantum outer layer of `PQ_LAYER.md` around them once a chat has an
//! epoch.
//!
//! Pure functions over [`ChatState`] — no I/O. The API layer (`api/messages.rs`)
//! wraps them in `OpenStore::with_state_mut`, which persists **before** the
//! result leaves Rust and, crucially, saves **only on `Ok`**: every `Err` path
//! here leaves the chat's state file byte-identical, so the validation chain can
//! mutate a cloned session freely and still never advance the on-disk ratchet on
//! a rejection (plan §B.4 "persist before returning", §B.6 crash semantics).
//!
//! The Olm step itself — inner header, ratchet, counter policy — is shared with
//! the chat-mode file key of F3-2 through [`encrypt_payload`] /
//! [`decrypt_classical`] / [`decrypt_protected`]; the text functions are the
//! `content_type 0x01` face of it, the file container's key envelope the `0x02`
//! one. One implementation of the inner-header rules, never two.

use subtle::ConstantTimeEq;
use vodozemac::olm::{Message as OlmNormalMessage, OlmMessage, PreKeyMessage, Session};
use zeroize::{Zeroize, Zeroizing};

use crate::counters;
use crate::error::CoreError;
use crate::formats::{
    decode_envelope, BlobKind, ContentType, Direction, InnerHeader, InnerOffer, InnerPq, InnerSlot,
    Message, OlmType, PqSlot, ProtectedMessage, COUNTER_CAP_FLAG, COUNTER_SEQ_MASK,
};
use crate::pq::{self, PqRecvChain, PqState, Secret32};
use crate::safety;
use crate::state::{ChatState, Role};
use crate::store;

/// Largest text of one message, in UTF-8 bytes (PROTOCOL.md §7.1). A longer
/// one is refused before anything is spent, on both sides, so every result
/// the core keeps for the app (PROTOCOL.md §10.3a) fits one database row.
pub const MAX_TEXT_LEN: usize = 1 << 20;
/// Largest message blob (decoded) that is opened: a text of [`MAX_TEXT_LEN`]
/// with everything a message can carry around it (the Olm message, both
/// headers, an offer's key, an answer's ciphertext — under 4 KiB together).
pub const MAX_MESSAGE_BLOB_LEN: usize = MAX_TEXT_LEN + (16 << 10);

/// `UnsupportedFormat` for a message blob longer than any this build makes
/// ([`MAX_MESSAGE_BLOB_LEN`]); checked before any key is touched.
pub fn check_blob_len(blob: &[u8]) -> Result<(), CoreError> {
    if blob.len() > MAX_MESSAGE_BLOB_LEN {
        return Err(CoreError::UnsupportedFormat);
    }
    Ok(())
}

/// The direction this device stamps on the messages it sends: the inviter is
/// A→B, the accepter is B→A (F2-3).
fn our_direction(role: Role) -> Direction {
    match role {
        Role::Inviter => Direction::AToB,
        Role::Accepter => Direction::BToA,
    }
}

/// The direction the peer stamps on what we receive — the opposite side.
fn peer_direction(role: Role) -> Direction {
    match role {
        Role::Inviter => Direction::BToA,
        Role::Accepter => Direction::AToB,
    }
}

/// What [`encrypt_payload`] made: a classical Olm message (epoch 0), or the
/// parts of a protected one that the caller seals once it knows its header
/// bytes (the `0x07` blob or the `0x0A` file header).
pub(crate) enum Sealed {
    Classical(Message),
    Protected(ProtectedOut),
}

/// A protected payload before its outer seal: the slot header, the one-use
/// message key `mk_n` (wiped on drop) and the Olm message.
pub(crate) struct ProtectedOut {
    pub slot: PqSlot,
    pub mk: Secret32,
    pub olm_type: OlmType,
    pub olm_body: Vec<u8>,
}

impl ProtectedOut {
    /// `AEAD(mk, slot.nonce, aad, olm_type ‖ olm_body)` (§4.6).
    pub(crate) fn seal(&self, aad: &[u8]) -> Result<Vec<u8>, CoreError> {
        pq::seal_outer(
            &self.mk,
            &self.slot.nonce,
            aad,
            self.olm_type,
            &self.olm_body,
        )
    }
}

/// Encrypts `text` and returns the `Fuzz/` blob: a classical `0x03` while the
/// chat has no epoch, a protected `0x07` from then on (PQ_LAYER.md §9.1). The
/// counter, the ratchet and the outer chain are written into `state`; the
/// caller persists before the blob is returned, so a crash can only lose a
/// blob the user never saw — a counter and an outer index are never reused.
/// A text over [`MAX_TEXT_LEN`] is `UnsupportedFormat`, nothing spent.
pub fn encrypt_text(state: &mut ChatState, text: &str) -> Result<String, CoreError> {
    if text.len() > MAX_TEXT_LEN {
        return Err(CoreError::UnsupportedFormat);
    }
    let blob = match encrypt_payload(state, ContentType::Text, text.as_bytes())? {
        Sealed::Classical(message) => message.encode()?,
        Sealed::Protected(out) => {
            let aad = ProtectedMessage::aad_for(&out.slot)?;
            let sealed = out.seal(&aad)?;
            ProtectedMessage {
                slot: out.slot.clone(),
                sealed,
            }
            .encode()?
        }
    };
    Ok(crate::formats::encode_text(&blob))
}

/// Decrypts a pasted message blob: a classical `0x03` (plan §B.4, with the
/// additions of PQ_LAYER.md §9.3) or a protected `0x07` (the ordered checks of
/// §9.2). Nothing is committed to `state` until every check has passed (and
/// the caller only persists on `Ok`).
pub fn decrypt_text(state: &mut ChatState, blob: &[u8]) -> Result<String, CoreError> {
    check_blob_len(blob)?;
    let parse = |body: Vec<u8>| String::from_utf8(body).map_err(|_| CoreError::Corrupt);
    match decode_envelope(blob)?.0 {
        BlobKind::Message => {
            let message = Message::decode(blob)?;
            decrypt_classical(
                state,
                message.olm_type,
                &message.olm_body,
                ContentType::Text,
                parse,
            )
        }
        BlobKind::ProtectedMessage => {
            let (message, aad) = ProtectedMessage::decode(blob)?;
            decrypt_protected(
                state,
                &message.slot,
                &aad,
                &message.sealed,
                ContentType::Text,
                parse,
            )
        }
        _ => Err(CoreError::UnsupportedFormat),
    }
}

/// One Olm message carrying `body` under `content_type`, stamped with our next
/// send counter, with the capability flag (§7.1) — and, once the chat has an
/// epoch, the outer layer's slot (§9.1). Commits the incremented counter, the
/// ratcheted session and the advanced outer chain to `state` — all or
/// nothing, and only once the message exists.
pub(crate) fn encrypt_payload(
    state: &mut ChatState,
    content_type: ContentType,
    body: &[u8],
) -> Result<Sealed, CoreError> {
    encrypt_payload_tweaked(state, content_type, body, &|_, _| {})
}

/// [`encrypt_payload`] with a hook that may rewrite the inner header and the
/// slot just before the Olm step — production passes a no-op; tests use it to
/// play a dishonest sender whose messages still authenticate under the real
/// session and the real outer key.
pub(crate) fn encrypt_payload_tweaked(
    state: &mut ChatState,
    content_type: ContentType,
    body: &[u8],
    tweak: &dyn Fn(&mut InnerHeader, Option<&mut PqSlot>),
) -> Result<Sealed, CoreError> {
    // The chat must be connected; a pending invite has no session.
    let mut session = state.session()?.ok_or(CoreError::Internal)?;
    let peer_ed25519 = state.peer_ed25519.ok_or(CoreError::Internal)?;
    let seq = state.send_counter;
    if seq >= COUNTER_SEQ_MASK {
        return Err(CoreError::Internal);
    }
    let mut pq = state.pq()?.try_clone_zeroizing()?;

    // The inviter reveals its pictures secret on every A→B message (it is
    // useless to an attacker once the acceptance has fixed both keys, and B
    // may miss or reorder single messages); nobody else sends one.
    let pictures_secret = match state.role {
        Role::Inviter => state.pictures_secret,
        Role::Accepter => None,
    };
    let mut header = InnerHeader {
        chat_id: state.chat_id.clone(),
        sender_ed25519: state.our_ed25519,
        recipient_ed25519: peer_ed25519,
        direction: our_direction(state.role),
        counter: seq | COUNTER_CAP_FLAG,
        content_type,
        pictures_secret,
        pq: None,
        body: body.to_vec(),
    };

    let protected = if pq::emulating_1_1_7_sender() {
        // Tests only: the 1.1.7 build's message, no flag, no offer.
        if pq.epoch != 0 {
            return Err(CoreError::Internal);
        }
        header.counter = seq;
        None
    } else if pq.epoch == 0 {
        // Classical; with the upgrade offer once the partner showed the flag.
        if let Some((epoch, ek)) = pq.upgrade_offer()? {
            header.pq = Some(InnerPq {
                slot: None,
                answer_ct_hash: None,
                offer: Some(InnerOffer { epoch, ek }),
            });
        }
        None
    } else {
        let offer = pq.offer_to_send(state.role)?;
        let send = pq.send.as_mut().ok_or(CoreError::Internal)?;
        let (n, mk) = send.next_key()?;
        let kem_ct = pq.answer.as_ref().map(|answer| answer.ct.clone());
        header.pq = Some(InnerPq {
            slot: Some(InnerSlot {
                epoch: pq.epoch,
                n,
                since: pq.my_since.ok_or(CoreError::Internal)?,
            }),
            answer_ct_hash: kem_ct.as_deref().map(pq::ct_hash),
            offer: offer.map(|(epoch, ek)| InnerOffer { epoch, ek }),
        });
        pq.since_epoch = pq.since_epoch.saturating_add(1);
        Some((
            PqSlot {
                epoch: pq.epoch,
                n,
                nonce: store::random_array()?,
                kem_ct,
            },
            mk,
        ))
    };

    let mut protected = protected;
    tweak(&mut header, protected.as_mut().map(|(slot, _)| slot));
    // The body may be a file key: both copies of it are wiped once encrypted.
    let plaintext = Zeroizing::new(header.encode()?);
    header.body.zeroize();
    let (olm_type, olm_body) = match session
        .encrypt(&*plaintext)
        .map_err(|_| CoreError::Internal)?
    {
        OlmMessage::PreKey(message) => (OlmType::PreKey, message.to_bytes()),
        OlmMessage::Normal(message) => (OlmType::Normal, message.to_bytes()),
    };

    // Commit only after the message is built, and all-or-nothing.
    state.send_counter = seq + 1;
    state.session = Some(session.pickle());
    state.pq = Some(pq);
    Ok(match protected {
        None => Sealed::Classical(Message { olm_type, olm_body }),
        Some((slot, mk)) => Sealed::Protected(ProtectedOut {
            slot,
            mk,
            olm_type,
            olm_body,
        }),
    })
}

/// The Olm message of `olm_type` / `olm_body` (`Corrupt` when it does not
/// parse).
fn olm_message(olm_type: OlmType, olm_body: &[u8]) -> Result<OlmMessage, CoreError> {
    Ok(match olm_type {
        OlmType::PreKey => {
            OlmMessage::PreKey(PreKeyMessage::from_bytes(olm_body).map_err(|_| CoreError::Corrupt)?)
        }
        OlmType::Normal => OlmMessage::Normal(
            OlmNormalMessage::from_bytes(olm_body).map_err(|_| CoreError::Corrupt)?,
        ),
    })
}

/// Whether the Olm message (`olm_type`, `olm_body`) was sent on `state`'s
/// session — the routing question of Open, answered without spending
/// anything: the Olm step runs on a **copy** of the session that is dropped,
/// `state` is borrowed read-only and the caller writes nothing, so the message
/// key stays available for the real [`decrypt_text`] / file receive.
///
/// It is this chat's when the copy decrypts it and the inner header binds it
/// (chat id, both identity keys in constant time, the peer's direction), or
/// when Olm answers `MissingMessageKey`: vodozemac only reaches that error
/// after finding a receiving chain under the message's ratchet key, which is a
/// random Curve25519 key of this session alone — so the blob is this chat's
/// and was already opened (or its key evicted). Every other outcome — a MAC
/// failure (another chat's blob), `TooBigMessageGap` (on a fresh chain any
/// session can say that), no session yet — is "not this chat". The plaintext
/// of a match is wiped at once and never leaves this function.
pub(crate) fn is_for_chat(state: &ChatState, olm_type: OlmType, olm_body: &[u8]) -> bool {
    let Ok(olm) = olm_message(olm_type, olm_body) else {
        return false;
    };
    let (Ok(Some(mut session)), Some(peer_ed25519)) = (state.session(), state.peer_ed25519) else {
        return false;
    };
    match session.decrypt(&olm) {
        Ok(plaintext) => {
            let plaintext = Zeroizing::new(plaintext);
            let Ok(mut header) = InnerHeader::decode(&plaintext) else {
                return false;
            };
            let keys_match = header.sender_ed25519.ct_eq(&peer_ed25519)
                & header.recipient_ed25519.ct_eq(&state.our_ed25519);
            let is_ours = header.chat_id == state.chat_id
                && bool::from(keys_match)
                && header.direction == peer_direction(state.role);
            header.body.zeroize();
            is_ours
        }
        Err(vodozemac::olm::DecryptionError::MissingMessageKey(_)) => true,
        Err(_) => false,
    }
}

/// Where a protected message (or `0x0A` header) stands for one chat during a
/// peek (PQ_LAYER.md §9.6).
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) enum Placement {
    /// Its outer layer opens here: it is this chat's and unopened.
    Opens,
    /// This exact blob was accepted here before (its fingerprint): this
    /// chat's, already opened. Authenticated by the earlier acceptance.
    AlreadyOpened,
    /// Not placed here; the clear header alone says `TooOld` or `Replay`
    /// for this chat. Nothing is authenticated: any well-formed protected
    /// blob, another chat's included, can read so.
    Refused(CoreError),
    /// Not this chat's (the AEAD failed, or nothing to try it with).
    NotHere,
}

/// Where a protected message (or `0x0A` header) stands in `state`'s chat
/// (PQ_LAYER.md §9.6): its fingerprint among the blobs accepted here, then
/// checks 2 to 6 of §9.2 on copies — the chain (or the epoch an own offer
/// would create), the outer window, the outer AEAD. Nothing is written and
/// no Olm step runs.
pub(crate) fn placement_protected(
    state: &ChatState,
    slot: &PqSlot,
    aad: &[u8],
    sealed: &[u8],
) -> Placement {
    let Ok(Some(_)) = state.session() else {
        return Placement::NotHere;
    };
    let Ok(stored) = state.pq() else {
        return Placement::NotHere;
    };
    if stored.was_opened(&pq::opened_fingerprint(aad, sealed)) {
        return Placement::AlreadyOpened;
    }
    let Ok(mut pq) = stored.try_clone_zeroizing() else {
        return Placement::NotHere;
    };
    let refused = |error: CoreError| match error {
        CoreError::TooOld | CoreError::Replay => Placement::Refused(error),
        _ => Placement::NotHere,
    };
    match open_outer_layer(state, &mut pq, slot, aad, sealed) {
        Ok((_, _, mut plaintext)) => {
            plaintext.zeroize();
            Placement::Opens
        }
        Err(error) => refused(error),
    }
}

/// Test-only: an attacker who holds a copy of this device's state and follows
/// only the outer layer of the messages it receives (PQ_LAYER.md §8.4): checks
/// 3 to 6 of §9.2 on `state`, and on success the outer effects only — the
/// chain advanced, an epoch its offer creates installed. No Olm step, no
/// counter window. `true` when the outer layer opened.
#[cfg(test)]
pub(crate) fn spy_outer(state: &mut ChatState, blob: &[u8]) -> bool {
    let Ok((message, aad)) = ProtectedMessage::decode(blob) else {
        return false;
    };
    let Ok(Ok(mut pq)) = state.pq().map(PqState::try_clone_zeroizing) else {
        return false;
    };
    let Ok((chain, installing, mut inner)) =
        open_outer_layer(state, &mut pq, &message.slot, &aad, &message.sealed)
    else {
        return false;
    };
    inner.zeroize();
    if let (ChainRef::Installing(chain), Some(epoch)) = (chain, installing) {
        pq.install(state.send_counter, epoch, Some(*chain));
    }
    state.pq = Some(pq);
    true
}

/// Where the receiving chain of a protected message lives during a receive:
/// inside the working copy (an installed epoch) or beside it (the epoch an own
/// offer creates, installed only on commit).
enum ChainRef {
    Existing(u32),
    Installing(Box<PqRecvChain>),
}

impl ChainRef {
    fn get<'a>(&'a mut self, pq: &'a mut PqState) -> &'a mut PqRecvChain {
        match self {
            ChainRef::Installing(chain) => chain,
            ChainRef::Existing(epoch) => pq
                .recv_chain_mut(*epoch)
                .expect("located in this working copy"),
        }
    }
}

/// Checks 3 and 4 of §9.2 on the working copy `pq`: the chat has an epoch or
/// an own offer (`Corrupt`), the slot's epoch has a receiving chain, or it is
/// the epoch our offer creates and the slot carries the answer — then the
/// epoch is derived (on copies) and returned for the commit. An epoch at or
/// below ours without a chain is `TooOld`; anything else `Corrupt`.
fn locate_chain(
    state: &ChatState,
    pq: &mut PqState,
    slot: &PqSlot,
) -> Result<(ChainRef, Option<pq::Epoch>), CoreError> {
    if pq.epoch == 0 && pq.offer.is_none() {
        return Err(CoreError::Corrupt);
    }
    if pq.recv_chain_mut(slot.epoch).is_some() {
        return Ok((ChainRef::Existing(slot.epoch), None));
    }
    if slot.epoch <= pq.epoch {
        return Err(CoreError::TooOld);
    }
    let (Some(kem_ct), Some(offer)) = (&slot.kem_ct, &pq.offer) else {
        return Err(CoreError::Corrupt);
    };
    if offer.epoch != slot.epoch {
        return Err(CoreError::Corrupt);
    }
    let ek = pq::kem_ek(&offer.seed)?;
    let ss = pq::kem_decaps(&offer.seed, kem_ct)?;
    let ids = state.chat_ids()?;
    let th = pq::th_rekey(
        &ids,
        pq::our_direction_byte(state.role),
        slot.epoch,
        pq.th.as_deref(),
        &ek,
        kem_ct,
    )?;
    let epoch = pq::derive_epoch(state.role, pq.rk.as_ref(), &ss, th, slot.epoch)?;
    drop(ss);
    let chain = PqRecvChain::new(slot.epoch, &epoch.recv_ck, &epoch.recv_seed);
    Ok((ChainRef::Installing(Box::new(chain)), Some(epoch)))
}

/// What [`open_outer_layer`] found: the chain the message opened on, the
/// epoch to install with it (an own offer answered) and `olm_type ‖ olm_body`.
type OuterOpened = (ChainRef, Option<pq::Epoch>, Zeroizing<Vec<u8>>);

/// Checks 4 to 6 of §9.2 on the working copy `pq`: the receiving chain (or
/// the epoch an own offer creates), the outer index window and the outer
/// AEAD. When the chain in use refuses a message of the epoch this device
/// answered and has not yet seen its partner use, the derivations set aside
/// for the other keys it answered are tried (§8.2): the one that opens it is
/// the one the partner holds and becomes the one in use, in `pq`. The error
/// is the first chain's when nothing opens.
fn open_outer_layer(
    state: &ChatState,
    pq: &mut PqState,
    slot: &PqSlot,
    aad: &[u8],
    sealed: &[u8],
) -> Result<OuterOpened, CoreError> {
    let open = |chain: &mut PqRecvChain| {
        let mk = pq::recv_slot(chain, slot.n)?;
        pq::open_outer(&mk, &slot.nonce, aad, sealed).map(Zeroizing::new)
    };
    let (mut chain, installing) = locate_chain(state, pq, slot)?;
    match open(chain.get(pq)) {
        Ok(inner) => Ok((chain, installing, inner)),
        Err(error) => {
            if !matches!(chain, ChainRef::Existing(_)) {
                return Err(error);
            }
            match pq.open_with_aside(slot.epoch, open)? {
                Some(inner) => Ok((chain, installing, inner)),
                None => Err(error),
            }
        }
    }
}

/// Olm decrypt on a cloned session (the clone ratchets; state is untouched
/// until the commit), and the inner header decoded — the shared steps of both
/// receive paths. `MissingMessageKey` → `Replay`, `TooBigMessageGap` →
/// `TooOld`, any other failure → `Corrupt`.
fn olm_open(
    state: &ChatState,
    olm_type: OlmType,
    olm_body: &[u8],
) -> Result<(Session, InnerHeader), CoreError> {
    let olm = olm_message(olm_type, olm_body)?;
    let mut session = state.session()?.ok_or(CoreError::Internal)?;
    let plaintext = Zeroizing::new(session.decrypt(&olm).map_err(|error| {
        use vodozemac::olm::DecryptionError::{MissingMessageKey, TooBigMessageGap};
        match error {
            MissingMessageKey(_) => CoreError::Replay,
            TooBigMessageGap(..) => CoreError::TooOld,
            _ => CoreError::Corrupt,
        }
    })?);
    let header = InnerHeader::decode(&plaintext).map_err(|_| CoreError::Corrupt)?;
    Ok((session, header))
}

/// The inner header's binding: chat id and both identity keys (`WrongChat`),
/// the peer's direction (`Corrupt`).
fn check_binding(state: &ChatState, header: &InnerHeader) -> Result<(), CoreError> {
    if header.chat_id != state.chat_id {
        return Err(CoreError::WrongChat);
    }
    let peer_ed25519 = state.peer_ed25519.ok_or(CoreError::Internal)?;
    let keys_match = header.sender_ed25519.ct_eq(&peer_ed25519)
        & header.recipient_ed25519.ct_eq(&state.our_ed25519);
    if !bool::from(keys_match) {
        return Err(CoreError::WrongChat);
    }
    if header.direction != peer_direction(state.role) {
        return Err(CoreError::Corrupt);
    }
    Ok(())
}

/// The pictures reveal (PROTOCOL.md §5.2, PQ_LAYER.md §11.2): an accepter whose
/// invitation carried a commitment gets `r` on every message from the
/// inviter, and nothing else ever carries one. A missing or unexpected reveal
/// is a dishonest header (`Corrupt`). A reveal that does not open the
/// commitment is not refused — the message itself authenticated under the
/// session — but marks the chat (sticky) so the pictures are never shown for
/// it. `Some(Some(r))` opens, `Some(None)` does not, `None` nothing to check.
#[allow(clippy::option_option)]
fn reveal_outcome(
    state: &ChatState,
    header: &InnerHeader,
) -> Result<Option<Option<[u8; 32]>>, CoreError> {
    let peer_ed25519 = state.peer_ed25519.ok_or(CoreError::Internal)?;
    let commit_ctx = state.pq()?.commit_ctx;
    Ok(
        match (state.role, state.pictures_commit, header.pictures_secret) {
            (Role::Accepter, Some(commit), Some(secret)) => {
                let opens = match &commit_ctx {
                    Some(ctx) => safety::opens_commit_v4(&commit, &state.chat_id, ctx, &secret),
                    None => safety::opens_commit(&commit, &state.chat_id, &peer_ed25519, &secret),
                };
                Some(opens.then_some(secret))
            }
            (Role::Accepter, Some(_), None) | (_, _, Some(_)) => return Err(CoreError::Corrupt),
            _ => None,
        },
    )
}

/// Commits a reveal outcome. A wrong `r`, even after the pictures were shown
/// and compared: the warning wins, and a check that rested on those pictures
/// is withdrawn (with the quantum check it carried, §12.1). A check made with
/// the full number stays.
#[allow(clippy::option_option)]
fn commit_reveal(state: &mut ChatState, reveal: Option<Option<[u8; 32]>>) -> Result<(), CoreError> {
    match reveal {
        Some(Some(secret)) if state.pictures_secret.is_none() => {
            state.pictures_secret = Some(secret);
        }
        Some(None) => {
            state.pictures_mismatch = true;
            if state.verified_by_pictures {
                state.verified = false;
                state.verified_by_pictures = false;
                state.pq_mut()?.verified_pq = false;
            }
        }
        _ => {}
    }
    Ok(())
}

/// A classical message (`0x03`, or the Olm message of a `0x04` chat-mode
/// header): P§7.2 with the additions of PQ_LAYER.md §9.3 — refused in a chat
/// born protected (before any Olm work) and from the partner's switch point
/// on (after the header checks), the counter split into `seq` and the flag,
/// an inner version 3 header only as the carrier of the upgrade offer. Steps:
/// Olm decrypt on a cloned session, the binding, the content type, the
/// reveal, `parse_body`, the counter window — and only then the commit.
pub(crate) fn decrypt_classical<T>(
    state: &mut ChatState,
    olm_type: OlmType,
    olm_body: &[u8],
    content_type: ContentType,
    parse_body: impl FnOnce(Vec<u8>) -> Result<T, CoreError>,
) -> Result<T, CoreError> {
    if state.pq()?.born {
        return Err(CoreError::Unprotected);
    }
    let (session, header) = olm_open(state, olm_type, olm_body)?;
    let offer = match &header.pq {
        None => None,
        Some(fields) => {
            // §5.5, inside a classical blob: no slot, no answer, the offer
            // for epoch 1.
            let Some(offer) = &fields.offer else {
                return Err(CoreError::Corrupt);
            };
            if fields.slot.is_some() || fields.answer_ct_hash.is_some() || offer.epoch != 1 {
                return Err(CoreError::Corrupt);
            }
            pq::kem_validate(&offer.ek)?;
            Some(offer.ek.clone())
        }
    };
    check_binding(state, &header)?;
    if header.content_type != content_type {
        return Err(CoreError::Corrupt);
    }
    let reveal = reveal_outcome(state, &header)?;
    if header.counter >> 63 != 0 {
        return Err(CoreError::Corrupt);
    }
    let seq = header.counter & COUNTER_SEQ_MASK;
    let flagged = header.counter & COUNTER_CAP_FLAG != 0;
    if state.pq()?.peer_since.is_some_and(|since| seq >= since) {
        return Err(CoreError::Unprotected);
    }
    let value = parse_body(header.body)?;

    let (recv_highest, recv_seen_bitmap) =
        counters::accept(state.recv_highest, state.recv_seen_bitmap, seq)?;

    // Commit (the caller persists before returning). The offer is applied on
    // a working copy first, so a failure leaves the state as it was.
    let mut pq = state.pq()?.try_clone_zeroizing()?;
    if flagged {
        pq.peer_capable = true;
    }
    if let Some(ek) = offer {
        let ids = state.chat_ids()?;
        pq.apply_offer(state.role, &ids, state.send_counter, 1, &ek)?;
    }
    state.session = Some(session.pickle());
    state.recv_highest = recv_highest;
    state.recv_seen_bitmap = recv_seen_bitmap;
    state.pq = Some(pq);
    commit_reveal(state, reveal)?;
    Ok(value)
}

/// A protected message or `0x0A` file header: the ordered checks of
/// PQ_LAYER.md §9.2 (3 to 10), every derivation on copies, the commit in one
/// write at the end. `aad` is the received header bytes through the slot.
pub(crate) fn decrypt_protected<T>(
    state: &mut ChatState,
    slot: &PqSlot,
    aad: &[u8],
    sealed: &[u8],
    content_type: ContentType,
    parse_body: impl FnOnce(Vec<u8>) -> Result<T, CoreError>,
) -> Result<T, CoreError> {
    // 3. A session, and an epoch or an own offer.
    if state.session.is_none() {
        return Err(CoreError::Internal);
    }
    let mut pq = state.pq()?.try_clone_zeroizing()?;
    // 4. The receiving chain, or the epoch our offer creates; 5. the outer
    // index window; 6. the outer AEAD.
    let (chain, installing, inner) = open_outer_layer(state, &mut pq, slot, aad, sealed)?;
    // 7. The Olm message, on a session copy.
    let (&olm_type_byte, olm_body) = inner.split_first().ok_or(CoreError::Corrupt)?;
    let olm_type = match olm_type_byte {
        0x00 => OlmType::PreKey,
        0x01 => OlmType::Normal,
        _ => return Err(CoreError::Corrupt),
    };
    let (session, header) = olm_open(state, olm_type, olm_body)?;
    // 8. The inner header.
    let Some(fields) = &header.pq else {
        return Err(CoreError::Corrupt);
    };
    let Some(inner_slot) = fields.slot else {
        return Err(CoreError::Corrupt);
    };
    check_binding(state, &header)?;
    let seq = header.counter & COUNTER_SEQ_MASK;
    if inner_slot.epoch != slot.epoch || inner_slot.n != slot.n {
        return Err(CoreError::Corrupt);
    }
    if inner_slot.since > seq || pq.peer_since.is_some_and(|since| since != inner_slot.since) {
        return Err(CoreError::Corrupt);
    }
    match (&slot.kem_ct, &fields.answer_ct_hash) {
        (None, None) => {}
        (Some(kem_ct), Some(hash)) if bool::from(pq::ct_hash(kem_ct).ct_eq(hash)) => {}
        _ => return Err(CoreError::Corrupt),
    }
    if header.content_type != content_type {
        return Err(CoreError::Corrupt);
    }
    let reveal = reveal_outcome(state, &header)?;
    let epoch_after = installing.as_ref().map_or(pq.epoch, |epoch| epoch.epoch);
    let offer = match &fields.offer {
        None => None,
        Some(offer) => {
            pq::kem_validate(&offer.ek)?;
            // A device writing on epoch e only ever offers e + 1: an offer
            // for any other epoch is not an honest one (a copy of the
            // partner's state from an earlier epoch cannot offer at all).
            if u64::from(offer.epoch) != u64::from(slot.epoch) + 1
                || u64::from(offer.epoch) > u64::from(epoch_after) + 1
            {
                return Err(CoreError::Corrupt);
            }
            Some((offer.epoch, offer.ek.clone()))
        }
    };
    let value = parse_body(header.body)?;
    // 9. The per-direction counter window.
    let (recv_highest, recv_seen_bitmap) =
        counters::accept(state.recv_highest, state.recv_seen_bitmap, seq)?;

    // 10. Commit, in one write.
    match (chain, installing) {
        (ChainRef::Installing(chain), Some(epoch)) => {
            pq.install(state.send_counter, epoch, Some(*chain));
        }
        (ChainRef::Existing(_), None) => {
            if slot.epoch == pq.epoch {
                pq.since_epoch = pq.since_epoch.saturating_add(1);
            }
        }
        _ => return Err(CoreError::Internal),
    }
    pq.peer_since = Some(inner_slot.since);
    pq.peer_capable = true;
    pq.remember_opened(pq::opened_fingerprint(aad, sealed));
    // The partner uses this epoch: an answer for it has arrived and its key
    // is settled; nothing is answered again for it from here on (§8.2).
    pq.partner_uses(slot.epoch);
    if let Some((x, ek)) = offer {
        let ids = state.chat_ids()?;
        pq.apply_offer(state.role, &ids, state.send_counter, x, &ek)?;
    }
    pq.prune();
    state.session = Some(session.pickle());
    state.recv_highest = recv_highest;
    state.recv_seen_bitmap = recv_seen_bitmap;
    state.pq = Some(pq);
    commit_reveal(state, reveal)?;
    Ok(value)
}
