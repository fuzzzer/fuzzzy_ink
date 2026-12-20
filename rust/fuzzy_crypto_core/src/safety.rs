//! Safety number and the verified flag (plan §B.3, finding F-2).
//!
//! After the handshake both sides hold the same two Ed25519 identity keys — the
//! exact keys that authenticate the 3DH — so a fingerprint over them (and the
//! chat id) is identical on both sides and comparable at any time, by voice or
//! in person. Signal's `DisplayableFingerprint` encoding: 5-byte big-endian
//! chunks of the digest, each `mod 100000`, zero-padded to 5 digits. Nothing
//! here is secret and no ephemeral state is involved; the only decision this
//! module records is the user's "I compared them" (`ChatState::verified`).
//!
//! Two checks live here. Version 1 is the 60-digit number above. Version 2,
//! the safety pictures, is 4 indices into a set of 256 drawings that two
//! people say aloud on a call. 32 bits are only safe because the inviter
//! commits to a random secret `r` inside the signed invitation and reveals it
//! only in its first messages, after the acceptance has fixed both identity
//! keys: a man in the middle has to choose its substitute keys before it can
//! know `r`, so it gets one guess at 2⁻³², however much it computes
//! (PROTOCOL.md §5.2; the ZRTP / Matrix SAS commitment idea).
//!
//! Pure functions over [`ChatState`] — no I/O. The API layer (`api/safety.rs`)
//! persists the flag through `OpenStore::with_state_mut`.

use sha2::{Digest, Sha256, Sha512};
use subtle::ConstantTimeEq;

use crate::error::CoreError;
use crate::state::{ChatState, Role};

/// Version of the safety-number computation. It is hashed (as the domain's
/// `V<n>` suffix) and shown next to the digits, so two builds that compute the
/// number differently show different versions instead of silently different
/// digits that look like an attack. Any change to how the digits are derived —
/// the domain string, the inputs, their order or the encoding — bumps it
/// (PROTOCOL.md §5, §12); the golden test below fails until it is bumped.
pub const SAFETY_NUMBER_VERSION: u8 = 1;
/// Domain separator of the digest; the `V<n>` suffix is [`SAFETY_NUMBER_VERSION`]
/// (pinned by the `domain_carries_the_version` test).
const DOMAIN: &[u8] = b"FUZZZYINK_SAFETY_NUMBER_V1";
/// 12 groups × 5 digits = 60 digits (~199 bits of the 512-bit digest).
const GROUPS: usize = 12;
/// Each group is read from 5 digest bytes (< 2^40, so the `u64` never overflows).
const GROUP_BYTES: usize = 5;
const GROUP_MODULUS: u64 = 100_000;

/// Version of the safety-pictures computation (version 2 of the safety check;
/// version 1 is the 60-digit number). Hashed as the domain's `V<n>` suffix and
/// returned with the indices. Any change to the derivation, the commitment or
/// the reveal bumps it (PROTOCOL.md §5.2, §12).
pub const SAFETY_PICTURES_VERSION: u8 = 2;
/// Domain of the pictures digest; the `V<n>` suffix is [`SAFETY_PICTURES_VERSION`].
const PICTURES_DOMAIN: &[u8] = b"FUZZZYINK_SAFETY_PICTURES_V2";
/// Domain of the commitment to the pictures secret; its `V<n>` suffix is
/// [`SAFETY_PICTURES_VERSION`] too (pinned by a test).
const COMMIT_DOMAIN: &[u8] = b"FUZZZYINK_PICTURES_COMMIT_V2";
/// 4 pictures, one digest byte each: an index into a set of 256.
pub const SAFETY_PICTURE_COUNT: usize = 4;

/// Version 3 of the safety number: the digits of a chat with the post-quantum
/// layer also commit to `bind`, the chat's first transcript `th_1`
/// (PQ_LAYER.md §11.1).
pub const SAFETY_NUMBER_VERSION_PQ: u8 = 3;
const DOMAIN_V3: &[u8] = b"FUZZZYINK_SAFETY_NUMBER_V3";
/// Version 4 of the safety pictures: a chat born protected (PQ_LAYER.md §11.2).
pub const SAFETY_PICTURES_VERSION_PQ: u8 = 4;
const PICTURES_DOMAIN_V4: &[u8] = b"FUZZZYINK_SAFETY_PICTURES_V4";
const COMMIT_DOMAIN_V4: &[u8] = b"FUZZZYINK_PICTURES_COMMIT_V4";

/// `ctx = SHA-256(a_curve25519 ‖ a_ed25519 ‖ a_one_time_key ‖ kem_ek)` — the
/// fixed-length invitation fields the version 4 commitment covers.
pub fn commit_ctx(
    a_curve25519: &[u8; 32],
    a_ed25519: &[u8; 32],
    a_one_time_key: &[u8; 32],
    kem_ek: &[u8],
) -> [u8; 32] {
    let mut hasher = Sha256::new();
    hasher.update(a_curve25519);
    hasher.update(a_ed25519);
    hasher.update(a_one_time_key);
    hasher.update(kem_ek);
    hasher.finalize().into()
}

/// `SHA-256("FUZZZYINK_PICTURES_COMMIT_V4" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ ctx ‖ r)`,
/// the commitment of a `0x08` invitation.
pub fn pictures_commit_v4(chat_id: &str, ctx: &[u8; 32], secret: &[u8; 32]) -> [u8; 32] {
    let mut hasher = Sha256::new();
    hasher.update(COMMIT_DOMAIN_V4);
    hasher.update([0u8]);
    hasher.update(chat_id.as_bytes());
    hasher.update([0u8]);
    hasher.update(ctx);
    hasher.update(secret);
    hasher.finalize().into()
}

/// Whether `secret` opens a version 4 `commit`, in constant time.
pub fn opens_commit_v4(
    commit: &[u8; 32],
    chat_id: &str,
    ctx: &[u8; 32],
    secret: &[u8; 32],
) -> bool {
    bool::from(pictures_commit_v4(chat_id, ctx, secret).ct_eq(commit))
}

/// The version 4 pictures: `SHA-512("FUZZZYINK_SAFETY_PICTURES_V4" ‖ 0x00 ‖
/// chat_id ‖ 0x00 ‖ low ‖ high ‖ bind ‖ r)[0..4]`.
pub fn safety_pictures_v4_for(
    chat_id: &str,
    key_1: &[u8; 32],
    key_2: &[u8; 32],
    bind: &[u8],
    secret: &[u8; 32],
) -> [u8; SAFETY_PICTURE_COUNT] {
    let (low, high) = sorted(key_1, key_2);
    let mut hasher = Sha512::new();
    hasher.update(PICTURES_DOMAIN_V4);
    hasher.update([0u8]);
    hasher.update(chat_id.as_bytes());
    hasher.update([0u8]);
    hasher.update(low);
    hasher.update(high);
    hasher.update(bind);
    hasher.update(secret);
    let digest = hasher.finalize();
    let mut pictures = [0u8; SAFETY_PICTURE_COUNT];
    pictures.copy_from_slice(&digest[..SAFETY_PICTURE_COUNT]);
    pictures
}

/// The version 3 number: `SHA-512("FUZZZYINK_SAFETY_NUMBER_V3" ‖ 0x00 ‖
/// chat_id ‖ 0x00 ‖ low ‖ high ‖ bind)`, then the 12 groups of version 1.
pub fn safety_number_v3_for(
    chat_id: &str,
    key_1: &[u8; 32],
    key_2: &[u8; 32],
    bind: &[u8],
) -> String {
    let (low, high) = sorted(key_1, key_2);
    let mut hasher = Sha512::new();
    hasher.update(DOMAIN_V3);
    hasher.update([0u8]);
    hasher.update(chat_id.as_bytes());
    hasher.update([0u8]);
    hasher.update(low);
    hasher.update(high);
    hasher.update(bind);
    digits_of(&hasher.finalize())
}

/// `low, high` in lexicographic byte order, so both sides agree.
fn sorted<'a>(key_1: &'a [u8; 32], key_2: &'a [u8; 32]) -> (&'a [u8; 32], &'a [u8; 32]) {
    if key_1 <= key_2 {
        (key_1, key_2)
    } else {
        (key_2, key_1)
    }
}

/// `SHA-256("FUZZZYINK_PICTURES_COMMIT_V2" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ A_ed25519 ‖ r)`
/// — what the inviter puts in its invitation before anyone can know `r`.
/// Bound to the chat and to the inviter's identity key as well as to `r`, so
/// a commitment means nothing outside the invitation it was made for.
pub fn pictures_commit(chat_id: &str, inviter_ed25519: &[u8; 32], secret: &[u8; 32]) -> [u8; 32] {
    let mut hasher = Sha256::new();
    hasher.update(COMMIT_DOMAIN);
    hasher.update([0u8]);
    hasher.update(chat_id.as_bytes());
    hasher.update([0u8]);
    hasher.update(inviter_ed25519);
    hasher.update(secret);
    hasher.finalize().into()
}

/// Whether `secret` opens `commit` for this chat and inviter, compared in
/// constant time.
pub fn opens_commit(
    commit: &[u8; 32],
    chat_id: &str,
    inviter_ed25519: &[u8; 32],
    secret: &[u8; 32],
) -> bool {
    bool::from(pictures_commit(chat_id, inviter_ed25519, secret).ct_eq(commit))
}

/// The 4 picture indices (each 0..=255) for `chat_id`, the two identity keys
/// (sorted byte-wise, so the argument order is irrelevant) and the inviter's
/// secret `r`:
///
/// ```text
/// digest   = SHA-512("FUZZZYINK_SAFETY_PICTURES_V2" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ low ‖ high ‖ r)
/// pictures = digest[0..4]
/// ```
pub fn safety_pictures_for(
    chat_id: &str,
    key_1: &[u8; 32],
    key_2: &[u8; 32],
    secret: &[u8; 32],
) -> [u8; SAFETY_PICTURE_COUNT] {
    let (low, high) = sorted(key_1, key_2);
    let mut hasher = Sha512::new();
    hasher.update(PICTURES_DOMAIN);
    hasher.update([0u8]);
    hasher.update(chat_id.as_bytes());
    hasher.update([0u8]);
    hasher.update(low);
    hasher.update(high);
    hasher.update(secret);
    let digest = hasher.finalize();
    let mut pictures = [0u8; SAFETY_PICTURE_COUNT];
    pictures.copy_from_slice(&digest[..SAFETY_PICTURE_COUNT]);
    pictures
}

/// Where a chat's safety pictures stand.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PicturesState {
    /// The 4 indices, the same on both phones unless someone is in the middle.
    Ready([u8; SAFETY_PICTURE_COUNT]),
    /// Accepter: the inviter's first message (which reveals `r`) has not been
    /// opened yet.
    WaitingForFirstMessage,
    /// Paired through a plain `0x01` invitation (or made before the pictures
    /// existed): no commitment, so no pictures; only the number can be checked.
    OldInvite,
    /// Accepter: a revealed secret did not open the invitation's commitment.
    /// Never pictures again for this chat; treat as "someone may be in the middle".
    CommitMismatch,
}

/// The version of a chat's safety pictures: 4 for a chat born protected,
/// 2 otherwise (an upgraded chat keeps its version 2 pictures, §11.5).
pub fn safety_pictures_version(state: &ChatState) -> Result<u8, CoreError> {
    Ok(if state.pq()?.born {
        SAFETY_PICTURES_VERSION_PQ
    } else {
        SAFETY_PICTURES_VERSION
    })
}

/// The chat's safety pictures; `UnknownChat` until the peer's identity key is
/// known, like [`safety_number`]. Version 4 for a chat born protected (over
/// `bind`), version 2 otherwise ([`safety_pictures_version`]).
pub fn safety_pictures(state: &ChatState) -> Result<PicturesState, CoreError> {
    let peer_ed25519 = state.peer_ed25519.ok_or(CoreError::UnknownChat)?;
    let pq = state.pq()?;
    let bind = match (pq.born, pq.bind.as_deref()) {
        (true, Some(bind)) => Some(bind),
        (true, None) => return Err(CoreError::Internal),
        (false, _) => None,
    };
    let ready = |secret: &[u8; 32]| {
        PicturesState::Ready(match bind {
            Some(bind) => safety_pictures_v4_for(
                &state.chat_id,
                &state.our_ed25519,
                &peer_ed25519,
                bind,
                secret,
            ),
            None => safety_pictures_for(&state.chat_id, &state.our_ed25519, &peer_ed25519, secret),
        })
    };
    Ok(match state.role {
        Role::Inviter => match &state.pictures_secret {
            Some(secret) => ready(secret),
            None => PicturesState::OldInvite,
        },
        Role::Accepter => {
            if state.pictures_mismatch {
                PicturesState::CommitMismatch
            } else if state.pictures_commit.is_none() {
                PicturesState::OldInvite
            } else {
                match &state.pictures_secret {
                    Some(secret) => ready(secret),
                    None => PicturesState::WaitingForFirstMessage,
                }
            }
        }
    })
}

/// The 60-digit safety number for `chat_id` over two identity keys, as
/// `"12345 67890 …"` (12 groups, single spaces). The keys are sorted into
/// lexicographic byte order first, so both parties compute the same digits
/// regardless of which side they are on.
pub fn safety_number_for(chat_id: &str, key_1: &[u8; 32], key_2: &[u8; 32]) -> String {
    let (low, high) = sorted(key_1, key_2);
    let mut hasher = Sha512::new();
    hasher.update(DOMAIN);
    hasher.update([0u8]);
    hasher.update(chat_id.as_bytes());
    hasher.update([0u8]);
    hasher.update(low);
    hasher.update(high);
    digits_of(&hasher.finalize())
}

/// 12 groups of 5 digits from a 64-byte digest (P§5.1).
fn digits_of(digest: &[u8]) -> String {
    let (chunks, _unused_tail) = digest.as_chunks::<GROUP_BYTES>();
    chunks
        .iter()
        .take(GROUPS)
        .map(|chunk| {
            let value = chunk
                .iter()
                .fold(0u64, |acc, byte| (acc << 8) | u64::from(*byte));
            format!("{:05}", value % GROUP_MODULUS)
        })
        .collect::<Vec<_>>()
        .join(" ")
}

/// The chat's safety number and its version; `UnknownChat` until the peer's
/// identity key is known (an inviter still waiting for the acceptance has
/// nothing to compare). Version 3 once the chat holds `bind` (born protected,
/// or upgraded), version 1 otherwise (PQ_LAYER.md §11.1).
pub fn safety_number(state: &ChatState) -> Result<(u8, String), CoreError> {
    let peer_ed25519 = state.peer_ed25519.ok_or(CoreError::UnknownChat)?;
    Ok(match state.pq()?.bind.as_deref() {
        Some(bind) => (
            SAFETY_NUMBER_VERSION_PQ,
            safety_number_v3_for(&state.chat_id, &state.our_ed25519, &peer_ed25519, bind),
        ),
        None => (
            SAFETY_NUMBER_VERSION,
            safety_number_for(&state.chat_id, &state.our_ed25519, &peer_ed25519),
        ),
    })
}

/// Records whether the user compared the full number (the digits), and which
/// version was on the screen (PQ_LAYER.md §12.1). Refused (`UnknownChat`)
/// while there is no peer key: a flag set before the pairing would otherwise
/// survive `complete_handshake`, which fills the peer key into the same state
/// in place, and vouch for a peer nobody has seen yet.
///
/// `version` must be the chat's current number version (3 with `bind`, else
/// 1), or 1 for a chat that was not created protected (a screen opened on
/// version 1 digits while a pasted message upgraded the chat underneath it);
/// anything else is `Internal` and writes nothing. A chat created protected
/// never shows version 1. `verified` with version 3 also sets the quantum
/// check; with version 1 it leaves it as it was; `false` clears both. Either
/// way the check no longer counts as a pictures check.
pub fn mark_verified(state: &mut ChatState, verified: bool, version: u8) -> Result<(), CoreError> {
    if state.peer_ed25519.is_none() {
        return Err(CoreError::UnknownChat);
    }
    let pq = state.pq()?;
    let current = if pq.bind.is_some() {
        SAFETY_NUMBER_VERSION_PQ
    } else {
        SAFETY_NUMBER_VERSION
    };
    let allowed = version == current || (version == SAFETY_NUMBER_VERSION && !pq.born);
    if !allowed {
        return Err(CoreError::Internal);
    }
    state.verified = verified;
    state.verified_by_pictures = false;
    let pq = state.pq_mut()?;
    if !verified {
        pq.verified_pq = false;
    } else if version == SAFETY_NUMBER_VERSION_PQ {
        pq.verified_pq = true;
    }
    Ok(())
}

/// Which check set the verified flag.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CheckedBy {
    /// Not checked.
    Nobody,
    /// Same pictures (version 2): one guess at 2⁻³² for an attacker.
    Pictures,
    /// The full 60-digit number (version 1), or a check from before the
    /// pictures existed.
    FullNumber,
}

/// Records "Same pictures". Refused (`Internal`, a call the app must not make)
/// unless this phone's pictures are [`PicturesState::Ready`]: waiting for the
/// first message, an old invite or a mismatch can never mark a chat checked
/// this way (PROTOCOL.md §5.2), and `UnknownChat` without a peer key.
pub fn mark_verified_by_pictures(state: &mut ChatState) -> Result<(), CoreError> {
    match safety_pictures(state)? {
        PicturesState::Ready(_) => {
            state.verified = true;
            state.verified_by_pictures = true;
            // Version 4 pictures (a chat born protected) cover `bind`, whose
            // inputs are fixed at pairing; version 2 never do, and leave
            // the quantum check as it was (§11.5, §12.1).
            let pq = state.pq_mut()?;
            if pq.born {
                pq.verified_pq = true;
            }
            Ok(())
        }
        PicturesState::WaitingForFirstMessage
        | PicturesState::OldInvite
        | PicturesState::CommitMismatch => Err(CoreError::Internal),
    }
}

/// Which check, if any, marked this chat checked.
pub fn checked_by(state: &ChatState) -> CheckedBy {
    match (state.verified, state.verified_by_pictures) {
        (false, _) => CheckedBy::Nobody,
        (true, true) => CheckedBy::Pictures,
        (true, false) => CheckedBy::FullNumber,
    }
}

#[cfg(test)]
mod tests {
    mod v3;
    mod v4;

    mod safety_number {
        use crate::safety::{safety_number_for, DOMAIN, SAFETY_NUMBER_VERSION};

        const CHAT_X: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";
        const CHAT_Y: &str = "0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d";

        /// `00 01 … 1f` — sorts first.
        fn key_a() -> [u8; 32] {
            let mut key = [0u8; 32];
            for (index, byte) in key.iter_mut().enumerate() {
                *byte = index as u8;
            }
            key
        }

        /// `ff fe … e0` — sorts last.
        fn key_b() -> [u8; 32] {
            let mut key = [0u8; 32];
            for (index, byte) in key.iter_mut().enumerate() {
                *byte = 0xff - index as u8;
            }
            key
        }

        /// `^\d{5}( \d{5}){11}$` without a regex crate.
        fn is_well_formed(number: &str) -> bool {
            let groups: Vec<&str> = number.split(' ').collect();
            groups.len() == 12
                && groups
                    .iter()
                    .all(|group| group.len() == 5 && group.bytes().all(|b| b.is_ascii_digit()))
        }

        /// Pinned from PROTOCOL.md §5 by an independent implementation (python
        /// `hashlib`, scratchpad `golden_ink.py` — never from this crate) for
        /// `CHAT_X` and the two fixed keys above.
        const GOLDEN: &str =
            "77854 71920 59655 43036 43670 32437 81099 92950 15670 73365 44425 64132";

        /// The hashed label and the shown version cannot drift apart.
        #[test]
        fn domain_carries_the_version() {
            assert_eq!(
                DOMAIN,
                format!("FUZZZYINK_SAFETY_NUMBER_V{SAFETY_NUMBER_VERSION}").as_bytes()
            );
        }

        /// A change to the digits without a version bump fails here: whoever
        /// changes the computation must bump [`SAFETY_NUMBER_VERSION`] and
        /// re-pin this golden from an independent implementation.
        #[test]
        fn golden() {
            assert_eq!(
                SAFETY_NUMBER_VERSION, 1,
                "re-pin GOLDEN for the new version"
            );
            assert_eq!(safety_number_for(CHAT_X, &key_a(), &key_b()), GOLDEN);
            // The sort makes the order of the arguments irrelevant.
            assert_eq!(safety_number_for(CHAT_X, &key_b(), &key_a()), GOLDEN);
        }

        #[test]
        fn format() {
            let number = safety_number_for(CHAT_X, &key_a(), &key_b());
            assert_eq!(number.len(), 60 + 11);
            assert!(is_well_formed(&number), "{number}");
            // Zero-padding is pinned by the `05772` group in `changes_with_either_key`.
        }

        #[test]
        fn changes_with_either_key() {
            let mut a_flipped = key_a();
            a_flipped[0] ^= 0x01;
            let mut b_flipped = key_b();
            b_flipped[31] = 0x00;
            assert_eq!(
                safety_number_for(CHAT_X, &a_flipped, &key_b()),
                "13690 27442 64231 84405 12670 18278 89890 97745 53804 71814 57421 09264"
            );
            assert_eq!(
                safety_number_for(CHAT_X, &key_a(), &b_flipped),
                "60953 62734 80082 05772 31738 09599 75752 10469 95036 61569 13865 34898"
            );
        }

        #[test]
        fn changes_with_chat_id() {
            assert_eq!(
                safety_number_for(CHAT_Y, &key_a(), &key_b()),
                "25991 71854 84013 76256 64546 75321 84213 77751 07033 33610 09869 10002"
            );
        }
    }

    mod safety_pictures {
        use crate::safety::{
            opens_commit, pictures_commit, safety_pictures_for, COMMIT_DOMAIN, PICTURES_DOMAIN,
            SAFETY_PICTURES_VERSION,
        };

        const CHAT_X: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";
        const CHAT_Y: &str = "0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d";
        const SECRET: [u8; 32] = [0x77; 32];

        /// `00 01 … 1f` — the version 1 vector's keys.
        fn key_a() -> [u8; 32] {
            std::array::from_fn(|index| index as u8)
        }

        /// `ff fe … e0`.
        fn key_b() -> [u8; 32] {
            std::array::from_fn(|index| 0xff - index as u8)
        }

        /// Pinned from PROTOCOL.md §5.2 by an independent implementation
        /// (python `hashlib`, scratchpad `golden_pictures_commit.py` — never
        /// from this crate) for `CHAT_X`, the two keys above and `r = 77×32`; the
        /// commitment with `key_a` as the inviter.
        const GOLDEN: [u8; 4] = [234, 131, 133, 2];
        const GOLDEN_COMMIT: &str =
            "2b3860f2e74cd71d6eaf9b9ef8ece6e1ba496940463d3a35c257dfdfc3b149ec";

        fn hex(bytes: &[u8]) -> String {
            bytes.iter().map(|byte| format!("{byte:02x}")).collect()
        }

        #[test]
        fn domain_carries_the_version() {
            assert_eq!(
                PICTURES_DOMAIN,
                format!("FUZZZYINK_SAFETY_PICTURES_V{SAFETY_PICTURES_VERSION}").as_bytes()
            );
            assert_eq!(
                COMMIT_DOMAIN,
                format!("FUZZZYINK_PICTURES_COMMIT_V{SAFETY_PICTURES_VERSION}").as_bytes()
            );
        }

        #[test]
        fn golden() {
            assert_eq!(
                SAFETY_PICTURES_VERSION, 2,
                "re-pin GOLDEN for the new version"
            );
            assert_eq!(
                safety_pictures_for(CHAT_X, &key_a(), &key_b(), &SECRET),
                GOLDEN
            );
            // The sort makes the order of the keys irrelevant.
            assert_eq!(
                safety_pictures_for(CHAT_X, &key_b(), &key_a(), &SECRET),
                GOLDEN
            );
            assert_eq!(
                hex(&pictures_commit(CHAT_X, &key_a(), &SECRET)),
                GOLDEN_COMMIT
            );
        }

        /// Each input moves the pictures (values from the same independent
        /// implementation).
        #[test]
        fn changes_with_each_input() {
            let mut a_flipped = key_a();
            a_flipped[0] ^= 0x01;
            let mut secret_flipped = SECRET;
            secret_flipped[0] ^= 0x01;
            assert_eq!(
                safety_pictures_for(CHAT_X, &a_flipped, &key_b(), &SECRET),
                [212, 179, 149, 63]
            );
            assert_eq!(
                safety_pictures_for(CHAT_X, &key_a(), &key_b(), &secret_flipped),
                [2, 138, 143, 122]
            );
            assert_eq!(
                safety_pictures_for(CHAT_Y, &key_a(), &key_b(), &SECRET),
                [206, 214, 89, 163]
            );
        }

        #[test]
        fn only_the_committed_secret_opens_the_commitment() {
            let commit = pictures_commit(CHAT_X, &key_a(), &SECRET);
            assert!(opens_commit(&commit, CHAT_X, &key_a(), &SECRET));
            let mut wrong = SECRET;
            wrong[31] ^= 0x80;
            assert!(!opens_commit(&commit, CHAT_X, &key_a(), &wrong));
            assert!(!opens_commit(&commit, CHAT_X, &key_a(), &[0; 32]));
            // Bound to the chat and to the inviter: the same r elsewhere does not open it.
            assert!(!opens_commit(&commit, CHAT_Y, &key_a(), &SECRET));
            assert!(!opens_commit(&commit, CHAT_X, &key_b(), &SECRET));
        }
    }

    /// The commitment flow over the pure pairing and message functions (no
    /// store): who has pictures when, what a wrong reveal does, old invites,
    /// and a man in the middle.
    mod commitment {
        use crate::error::CoreError;
        use crate::formats::{decode_text, BlobKind, COMMITTED_INVITATION_TYPE};
        use crate::formats::{ContentType, FileKeyBody};
        use crate::messages::{
            decrypt_classical, decrypt_text, encrypt_payload, encrypt_text, Sealed,
        };
        use crate::pairing::{
            accept_invitation, complete_handshake, create_classical_invitation_with,
            create_plain_invitation, verify_acceptance, verify_invitation,
        };
        use crate::safety::{
            checked_by, mark_verified, mark_verified_by_pictures, safety_number, safety_pictures,
            safety_pictures_for, CheckedBy, PicturesState,
        };
        use crate::state::ChatState;
        use zeroize::Zeroizing;

        const CHAT_X: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";

        /// These tests pin the version 2 pictures of a committed `0x06`
        /// invitation, which classical chats (made before the post-quantum
        /// layer) keep; the version 4 pictures have their own tests (`v4`).
        fn create_invitation(chat_id: &str) -> Result<(ChatState, String), CoreError> {
            create_classical_invitation_with(chat_id, crate::store::random_array()?)
        }

        fn create_invitation_with(
            chat_id: &str,
            secret: [u8; 32],
        ) -> Result<(ChatState, String), CoreError> {
            create_classical_invitation_with(chat_id, secret)
        }

        /// B accepts `invitation_text` and A completes with B's acceptance.
        /// Both sides send as the 1.1.7 build did, so the chat stays on
        /// version 1 / 2 (an in-band upgrade would move the number to 3).
        fn connect(a: &mut ChatState, invitation_text: &str) -> ChatState {
            crate::pq::emulate_1_1_7_sender(true);
            let invitation =
                verify_invitation(CHAT_X, &decode_text(invitation_text).unwrap()).unwrap();
            let (b, acceptance_text) = accept_invitation(CHAT_X, &invitation).unwrap();
            let acceptance =
                verify_acceptance(CHAT_X, &decode_text(&acceptance_text).unwrap()).unwrap();
            complete_handshake(a, &acceptance).unwrap();
            b
        }

        /// `from` locks `text` for `to`, and `to` opens it.
        fn send(from: &mut ChatState, to: &mut ChatState, text: &str) -> Result<String, CoreError> {
            let blob = encrypt_text(from, text).unwrap();
            decrypt_text(to, &decode_text(&blob).unwrap())
        }

        fn ready(state: &ChatState) -> [u8; 4] {
            match safety_pictures(state).unwrap() {
                PicturesState::Ready(indices) => indices,
                other => panic!("pictures not ready: {other:?}"),
            }
        }

        #[test]
        fn inviter_now_accepter_after_first_message_same_pictures() {
            let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
            let blob = decode_text(&invitation_text).unwrap();
            assert_eq!(blob[5], COMMITTED_INVITATION_TYPE);
            assert_eq!(
                crate::formats::decode_envelope(&blob).unwrap().0,
                BlobKind::Invitation
            );
            // Nothing to compare before the acceptance.
            assert_eq!(safety_pictures(&a), Err(CoreError::UnknownChat));

            let mut b = connect(&mut a, &invitation_text);
            let on_a = ready(&a);
            assert_eq!(
                safety_pictures(&b).unwrap(),
                PicturesState::WaitingForFirstMessage,
                "B has no pictures until A's first message reveals r"
            );
            // B's own messages reveal nothing and change nothing.
            assert_eq!(send(&mut b, &mut a, "hi from b").unwrap(), "hi from b");
            assert_eq!(
                safety_pictures(&b).unwrap(),
                PicturesState::WaitingForFirstMessage
            );

            assert_eq!(send(&mut a, &mut b, "hi from a").unwrap(), "hi from a");
            assert_eq!(ready(&b), on_a);
            assert_eq!(
                on_a,
                safety_pictures_for(
                    CHAT_X,
                    &a.our_ed25519,
                    &b.our_ed25519,
                    &a.pictures_secret.unwrap()
                )
            );
            // Later messages keep revealing the same r; nothing changes.
            send(&mut a, &mut b, "again").unwrap();
            assert_eq!(ready(&b), on_a);
            // The full number stays available as the deeper check.
            assert_eq!(safety_number(&a).unwrap(), safety_number(&b).unwrap());
        }

        #[test]
        fn wrong_secret_is_flagged_and_the_mismatch_sticks() {
            let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
            let mut b = connect(&mut a, &invitation_text);

            // A's side reveals a secret that does not open its commitment.
            let real = a.pictures_secret.unwrap();
            let mut wrong = real;
            wrong[0] ^= 0x01;
            a.pictures_secret = Some(wrong);
            // The message itself authenticated under the session, so it opens…
            assert_eq!(send(&mut a, &mut b, "x").unwrap(), "x");
            // …but the pictures are never shown for this chat.
            assert_eq!(safety_pictures(&b).unwrap(), PicturesState::CommitMismatch);
            assert!(b.pictures_secret.is_none() && b.pictures_mismatch);

            // Even the right secret afterwards does not clear it.
            a.pictures_secret = Some(real);
            send(&mut a, &mut b, "y").unwrap();
            assert_eq!(safety_pictures(&b).unwrap(), PicturesState::CommitMismatch);
        }

        #[test]
        fn a_missing_or_unexpected_reveal_is_a_dishonest_header() {
            let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
            let mut b = connect(&mut a, &invitation_text);

            // A committed chat whose A→B message carries no reveal.
            a.pictures_secret = None;
            let blob = encrypt_text(&mut a, "no reveal").unwrap();
            let before = (b.recv_highest, b.recv_seen_bitmap);
            assert_eq!(
                decrypt_text(&mut b, &decode_text(&blob).unwrap()),
                Err(CoreError::Corrupt)
            );
            assert_eq!((b.recv_highest, b.recv_seen_bitmap), before);
            assert_eq!(
                safety_pictures(&b).unwrap(),
                PicturesState::WaitingForFirstMessage
            );
        }

        #[test]
        fn old_invite_still_pairs_without_pictures() {
            let (mut a, invitation_text) = create_plain_invitation(CHAT_X).unwrap();
            assert_eq!(decode_text(&invitation_text).unwrap()[5], 0x01);
            let mut b = connect(&mut a, &invitation_text);

            assert_eq!(safety_pictures(&a).unwrap(), PicturesState::OldInvite);
            assert_eq!(safety_pictures(&b).unwrap(), PicturesState::OldInvite);
            assert_eq!(send(&mut a, &mut b, "old a").unwrap(), "old a");
            assert_eq!(send(&mut b, &mut a, "old b").unwrap(), "old b");
            assert_eq!(safety_pictures(&b).unwrap(), PicturesState::OldInvite);
            // Only the number can be compared, and it still agrees.
            assert_eq!(safety_number(&a).unwrap(), safety_number(&b).unwrap());

            // A reveal in a chat whose invitation committed to nothing is refused.
            a.pictures_secret = Some([0x77; 32]);
            let blob = encrypt_text(&mut a, "stray reveal").unwrap();
            assert_eq!(
                decrypt_text(&mut b, &decode_text(&blob).unwrap()),
                Err(CoreError::Corrupt)
            );
        }

        #[test]
        fn pictures_mark_checked_only_when_ready() {
            // No peer yet.
            let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
            assert_eq!(
                mark_verified_by_pictures(&mut a),
                Err(CoreError::UnknownChat)
            );

            // Waiting for the first message: refused, nothing set.
            let mut b = connect(&mut a, &invitation_text);
            assert_eq!(mark_verified_by_pictures(&mut b), Err(CoreError::Internal));
            assert_eq!(checked_by(&b), CheckedBy::Nobody);

            // Ready on both: allowed, and recorded as a pictures check.
            send(&mut a, &mut b, "first").unwrap();
            mark_verified_by_pictures(&mut a).unwrap();
            mark_verified_by_pictures(&mut b).unwrap();
            assert!(a.verified && b.verified);
            assert_eq!(checked_by(&a), CheckedBy::Pictures);
            // The full number may always check, and then it is a number check.
            mark_verified(&mut a, true, 1).unwrap();
            assert_eq!(checked_by(&a), CheckedBy::FullNumber);
            mark_verified(&mut a, false, 1).unwrap();
            assert_eq!(checked_by(&a), CheckedBy::Nobody);

            // An old invite: never by pictures, always by the number.
            let (mut old_a, old_text) = create_plain_invitation(CHAT_X).unwrap();
            let mut old_b = connect(&mut old_a, &old_text);
            for state in [&mut old_a, &mut old_b] {
                assert_eq!(mark_verified_by_pictures(state), Err(CoreError::Internal));
                assert!(!state.verified);
                mark_verified(state, true, 1).unwrap();
                assert_eq!(checked_by(state), CheckedBy::FullNumber);
            }

            // A mismatch: never by pictures.
            let (mut m_a, m_text) = create_invitation(CHAT_X).unwrap();
            let mut m_b = connect(&mut m_a, &m_text);
            m_a.pictures_secret = Some([0; 32]);
            send(&mut m_a, &mut m_b, "x").unwrap();
            assert_eq!(
                mark_verified_by_pictures(&mut m_b),
                Err(CoreError::Internal)
            );
            assert!(!m_b.verified);
        }

        #[test]
        fn a_late_wrong_secret_withdraws_a_pictures_check_only() {
            for by_number in [false, true] {
                let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
                let mut b = connect(&mut a, &invitation_text);
                send(&mut a, &mut b, "first").unwrap();
                ready(&b);
                if by_number {
                    mark_verified(&mut b, true, 1).unwrap();
                } else {
                    mark_verified_by_pictures(&mut b).unwrap();
                }

                // After the pictures were shown and compared, a wrong r arrives.
                let mut wrong = a.pictures_secret.unwrap();
                wrong[0] ^= 0x01;
                a.pictures_secret = Some(wrong);
                send(&mut a, &mut b, "later").unwrap();

                assert_eq!(safety_pictures(&b).unwrap(), PicturesState::CommitMismatch);
                if by_number {
                    assert_eq!(
                        checked_by(&b),
                        CheckedBy::FullNumber,
                        "a number check stays"
                    );
                } else {
                    assert_eq!(checked_by(&b), CheckedBy::Nobody, "a pictures check goes");
                }
            }
        }

        /// B may open A's messages in any order: a later one first gives the
        /// pictures, and the earlier one still opens afterwards.
        #[test]
        fn a_later_message_first_still_reveals() {
            let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
            let mut b = connect(&mut a, &invitation_text);
            let first = encrypt_text(&mut a, "first").unwrap();
            let second = encrypt_text(&mut a, "second").unwrap();

            assert_eq!(
                decrypt_text(&mut b, &decode_text(&second).unwrap()).unwrap(),
                "second"
            );
            let on_b = ready(&b);
            assert_eq!(on_b, ready(&a));
            assert_eq!(
                decrypt_text(&mut b, &decode_text(&first).unwrap()).unwrap(),
                "first"
            );
            assert_eq!(ready(&b), on_b);
        }

        /// A file key (content type 0x02) carries the reveal like a text does.
        #[test]
        fn a_file_key_reveals_too() {
            let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
            let mut b = connect(&mut a, &invitation_text);
            let body = FileKeyBody {
                file_key: Zeroizing::new([0x42; 32]),
                original_name: "report.pdf".into(),
            }
            .encode()
            .unwrap();
            let Sealed::Classical(message) =
                encrypt_payload(&mut a, ContentType::FileKeyEnvelope, &body).unwrap()
            else {
                panic!("a classical chat sends classical messages");
            };
            let name = decrypt_classical(
                &mut b,
                message.olm_type,
                &message.olm_body,
                ContentType::FileKeyEnvelope,
                |bytes| FileKeyBody::decode(&bytes).map(|key| key.original_name),
            )
            .unwrap();
            assert_eq!(name, "report.pdf");
            assert_eq!(ready(&b), ready(&a));
        }

        /// A man in the middle who withholds r towards B: B stays waiting and
        /// cannot read any of those messages (each is refused, nothing is
        /// written), so the failure looks like "the pictures never came". The
        /// screen treats that as a warning and points to the full number.
        #[test]
        fn a_withheld_secret_keeps_b_waiting_and_unread() {
            let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
            let mut b = connect(&mut a, &invitation_text);
            a.pictures_secret = None;
            for text in ["one", "two", "three"] {
                let blob = encrypt_text(&mut a, text).unwrap();
                let before = (b.recv_highest, b.recv_seen_bitmap);
                assert_eq!(
                    decrypt_text(&mut b, &decode_text(&blob).unwrap()),
                    Err(CoreError::Corrupt)
                );
                assert_eq!((b.recv_highest, b.recv_seen_bitmap), before);
            }
            assert_eq!(
                safety_pictures(&b).unwrap(),
                PicturesState::WaitingForFirstMessage
            );
            assert_eq!(mark_verified_by_pictures(&mut b), Err(CoreError::Internal));
        }

        /// A man in the middle replaces both pairing blobs: towards B it is an
        /// inviter (`m_to_b`), towards A an accepter (`m_to_a`). It must send
        /// its acceptance to A before A reveals r, so A's pictures are fixed by
        /// a secret it does not know yet. With its own commitment towards B, A
        /// and B end up looking at different pictures — they match only by a
        /// 2⁻³² chance per pairing, so this test can fail spuriously with that
        /// probability and no other. Copying A's commitment no longer even
        /// opens for B: the commitment is bound to A's identity key, and B
        /// holds M's, so B shows the mismatch warning instead.
        #[test]
        fn man_in_the_middle_gets_different_pictures() {
            for copy_a_commitment in [false, true] {
                let (mut a, a_invitation_text) = create_invitation(CHAT_X).unwrap();
                let a_invitation =
                    verify_invitation(CHAT_X, &decode_text(&a_invitation_text).unwrap()).unwrap();

                // Leg towards A: M accepts A's invitation with its own key.
                let (mut m_to_a, m_acceptance_text) =
                    accept_invitation(CHAT_X, &a_invitation).unwrap();
                let m_acceptance =
                    verify_acceptance(CHAT_X, &decode_text(&m_acceptance_text).unwrap()).unwrap();
                complete_handshake(&mut a, &m_acceptance).unwrap();
                let on_a = ready(&a); // fixed now, by an r M has not seen

                // Leg towards B: M invites B under its own key, either with its
                // own commitment, or with A's commitment copied (and r learned
                // later from A's first message).
                let m_secret = [0x5a; 32];
                let (mut m_to_b, m_invitation_text) = if copy_a_commitment {
                    copy_commitment_invitation(&a_invitation)
                } else {
                    create_invitation_with(CHAT_X, m_secret).unwrap()
                };
                let mut b = connect(&mut m_to_b, &m_invitation_text);

                // A's first message reaches M, which learns r…
                send(&mut a, &mut m_to_a, "hello").unwrap();
                let learned = m_to_a.pictures_secret.expect("M's A-leg opened r");
                assert_eq!(Some(learned), a.pictures_secret);
                if copy_a_commitment {
                    m_to_b.pictures_secret = Some(learned);
                }
                // …and relays to B, revealing whatever it can.
                send(&mut m_to_b, &mut b, "hello").unwrap();
                if copy_a_commitment {
                    assert_eq!(safety_pictures(&b).unwrap(), PicturesState::CommitMismatch);
                } else {
                    let on_b = ready(&b);
                    assert_ne!(on_a, on_b, "the two legs agree only by a 2^-32 chance");
                }
                assert_ne!(safety_number(&a).unwrap(), safety_number(&b).unwrap());
            }
        }

        /// M's invitation towards B under M's own fresh key but carrying A's
        /// commitment: M does not know the secret yet.
        fn copy_commitment_invitation(
            a_invitation: &crate::formats::Invitation,
        ) -> (ChatState, String) {
            let (mut state, _) = create_invitation(CHAT_X).unwrap();
            let account = state.account().unwrap();
            let own = crate::formats::Invitation::decode(state.last_invitation.as_deref().unwrap())
                .unwrap();
            let one_time_key = vodozemac::Curve25519PublicKey::from_bytes(own.a_one_time_key);
            let blob = crate::pairing::invitation_blob(
                &account,
                CHAT_X,
                one_time_key,
                a_invitation.pictures_commit,
                None,
            )
            .unwrap();
            state.last_invitation = Some(blob.clone());
            state.pictures_secret = None;
            (state, crate::formats::encode_text(&blob))
        }
    }
}
