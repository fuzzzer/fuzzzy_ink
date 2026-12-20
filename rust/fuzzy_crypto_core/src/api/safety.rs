use crate::api::core::CryptoCore;
use crate::error::CoreError;
use crate::safety;
use crate::store::validate_chat_id;

/// A safety number as the app shows it: the digits never travel without the
/// version of the computation that produced them, so two builds that compute
/// it differently show different versions rather than silently different
/// digits (PROTOCOL.md §5).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SafetyNumber {
    /// The version of the computation: 1, or 3 for a chat with the
    /// post-quantum layer (PQ_LAYER.md §11.1).
    pub version: u8,
    /// 60 digits, `"12345 67890 …"` (12 groups, single spaces).
    pub digits: String,
}

/// Where a chat's safety pictures stand (PROTOCOL.md §5.2).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SafetyPicturesStatus {
    /// `indices` holds the 4 pictures to say aloud.
    Ready,
    /// This phone accepted the invite; the pictures appear once the first
    /// message from the inviter has been opened.
    WaitingForFirstMessage,
    /// The chat was paired with an older invite that carries no commitment:
    /// no pictures, only the 60-digit number can be checked.
    OldInvite,
    /// The inviter's revealed secret did not match its invite. Someone may be
    /// in the middle: never show pictures for this chat, warn instead.
    CommitMismatch,
}

/// The safety pictures as the app gets them: the version of the computation,
/// the status, and — only when the status is `Ready` — the 4 indices (each
/// 0..=255 into the set of 256 drawings) in the order they are shown and said.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SafetyPictures {
    /// The version of the computation: 2, or 4 for a chat created protected
    /// (PQ_LAYER.md §11.2).
    pub version: u8,
    pub status: SafetyPicturesStatus,
    /// 4 indices when `status` is `Ready`, empty otherwise.
    pub indices: Vec<u8>,
}

/// Which check marked a chat checked.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CheckedBy {
    Nobody,
    /// Same pictures.
    Pictures,
    /// The full 60-digit number (or a check from before the pictures).
    FullNumber,
}

impl CryptoCore {
    /// The chat's 60-digit safety number (`"12345 67890 …"`, 12 groups) with
    /// the version of its computation, derived from both Ed25519 identity keys
    /// and the chat id (plan §B.3) — identical on both sides of a pairing.
    /// `UnknownChat` for a chat the store does not know or that is not paired
    /// yet. Nothing secret is involved; it stays async like every other call on
    /// the handle.
    pub fn safety_number(&self, chat_id: String) -> Result<SafetyNumber, CoreError> {
        let state = self.opened()?.load_state(&chat_id)?;
        let (version, digits) = safety::safety_number(&state)?;
        Ok(SafetyNumber { version, digits })
    }

    /// The chat's safety pictures (safety check version 2) — the same 4
    /// indices on both sides of an honest pairing. The inviter has them as soon
    /// as the acceptance is completed; the accepter once it has opened the
    /// inviter's first message. One SHA-512, no slow step. `UnknownChat` for a
    /// chat the store does not know or that has no peer key yet.
    pub fn safety_pictures(&self, chat_id: String) -> Result<SafetyPictures, CoreError> {
        let state = self.opened()?.load_state(&chat_id)?;
        let (status, indices) = match safety::safety_pictures(&state)? {
            safety::PicturesState::Ready(indices) => {
                (SafetyPicturesStatus::Ready, indices.to_vec())
            }
            safety::PicturesState::WaitingForFirstMessage => {
                (SafetyPicturesStatus::WaitingForFirstMessage, Vec::new())
            }
            safety::PicturesState::OldInvite => (SafetyPicturesStatus::OldInvite, Vec::new()),
            safety::PicturesState::CommitMismatch => {
                (SafetyPicturesStatus::CommitMismatch, Vec::new())
            }
        };
        Ok(SafetyPictures {
            version: safety::safety_pictures_version(&state)?,
            status,
            indices,
        })
    }

    /// Persists whether the user compared the safety number with the peer.
    /// `version` is the `SafetyNumber.version` the screen showed when the user
    /// tapped (never a freshly fetched one): a check on version 3 digits also
    /// records the quantum check, one on version 1 digits never does
    /// (PQ_LAYER.md §12.1). A version the chat does not have is `Internal`
    /// (version 1 is refused for a chat created protected). The flag is on
    /// disk before this returns; a chat that is not paired yet is
    /// `UnknownChat`.
    pub fn mark_verified(
        &mut self,
        chat_id: String,
        verified: bool,
        version: u8,
    ) -> Result<(), CoreError> {
        validate_chat_id(&chat_id)?;
        self.opened_mut()?.with_state_mut(&chat_id, |state| {
            safety::mark_verified(state, verified, version)
        })
    }

    /// "Same pictures": marks the chat checked by the pictures, which only
    /// works while this phone's pictures are `Ready` (`Internal` otherwise —
    /// the app offers Same pictures only then); `UnknownChat` without a peer.
    /// On disk before this returns.
    pub fn mark_verified_by_pictures(&mut self, chat_id: String) -> Result<(), CoreError> {
        validate_chat_id(&chat_id)?;
        self.opened_mut()?
            .with_state_mut(&chat_id, safety::mark_verified_by_pictures)
    }

    /// Which check marked the chat checked: nobody, the pictures or the full
    /// number.
    pub fn checked_by(&self, chat_id: String) -> Result<CheckedBy, CoreError> {
        let state = self.opened()?.load_state(&chat_id)?;
        Ok(match safety::checked_by(&state) {
            safety::CheckedBy::Nobody => CheckedBy::Nobody,
            safety::CheckedBy::Pictures => CheckedBy::Pictures,
            safety::CheckedBy::FullNumber => CheckedBy::FullNumber,
        })
    }

    /// The persisted flag; `false` for every chat until [`CryptoCore::mark_verified`].
    pub fn is_verified(&self, chat_id: String) -> Result<bool, CoreError> {
        let state = self.opened()?.load_state(&chat_id)?;
        Ok(state.verified)
    }
}

#[cfg(test)]
mod tests {
    mod safety_number {
        use std::fs;
        use std::path::PathBuf;

        use crate::api::core::CryptoCore;
        use crate::api::safety::{CheckedBy, SafetyPicturesStatus};
        use crate::error::CoreError;
        use crate::safety::{
            safety_number_v3_for, SAFETY_NUMBER_VERSION_PQ, SAFETY_PICTURES_VERSION_PQ,
        };
        use crate::store::test_support::temp_dir;
        use crate::store::STORE_SUBDIR;

        const CHAT_X: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";

        /// One device: its own store directory and store key.
        struct Device {
            dir: PathBuf,
            store_key: [u8; 32],
            core: CryptoCore,
        }

        impl Device {
            fn new() -> Self {
                let dir = temp_dir();
                let store_key = crate::store::random_array().unwrap();
                let core = CryptoCore::open_for_tests(&dir, store_key);
                Self {
                    dir,
                    store_key,
                    core,
                }
            }

            /// Drops the handle and opens the same store again (every later
            /// read comes from disk, as after a restart).
            fn reopen(&mut self) {
                self.core.close();
                self.core = CryptoCore::open_for_tests(&self.dir, self.store_key);
            }

            fn state_bytes(&self, chat_id: &str) -> Vec<u8> {
                fs::read(self.dir.join(STORE_SUBDIR).join(format!("{chat_id}.state"))).unwrap()
            }
        }

        impl Drop for Device {
            fn drop(&mut self) {
                let _ = fs::remove_dir_all(&self.dir);
            }
        }

        /// Pairs `inviter` and `accepter` on `chat_id` (create → accept → complete).
        fn pair(inviter: &mut Device, accepter: &mut Device, chat_id: &str) {
            let invitation = inviter.core.create_invitation(chat_id.into()).unwrap();
            let acceptance = accepter
                .core
                .accept_invitation(chat_id.into(), invitation)
                .unwrap();
            inviter
                .core
                .complete_handshake(chat_id.into(), acceptance)
                .unwrap();
        }

        #[test]
        fn symmetric() {
            let mut a = Device::new();
            let mut b = Device::new();
            pair(&mut a, &mut b, CHAT_X);

            let on_a = a.core.safety_number(CHAT_X.into()).unwrap();
            let on_b = b.core.safety_number(CHAT_X.into()).unwrap();
            // A chat created protected shows version 3 on both phones.
            assert_eq!(on_a.version, SAFETY_NUMBER_VERSION_PQ);
            assert_eq!(on_b.version, SAFETY_NUMBER_VERSION_PQ);
            let (on_a, on_b) = (on_a.digits, on_b.digits);
            assert_eq!(on_a, on_b);
            assert_eq!(on_a.len(), 60 + 11);

            // It is the pure function over the two identity keys the states
            // hold and the pairing transcript they share.
            let a_state = a.core.opened().unwrap().load_state(CHAT_X).unwrap();
            let b_state = b.core.opened().unwrap().load_state(CHAT_X).unwrap();
            let bind = a_state.pq().unwrap().bind.clone().unwrap();
            assert_eq!(b_state.pq().unwrap().bind.as_deref(), Some(&bind[..]));
            assert_eq!(
                on_a,
                safety_number_v3_for(CHAT_X, &a_state.our_ed25519, &b_state.our_ed25519, &bind)
            );

            // The pictures: A has them at once, B after A's first message,
            // and then they are the same 4 indices, surviving a reload.
            let pictures_a = a.core.safety_pictures(CHAT_X.into()).unwrap();
            assert_eq!(pictures_a.version, SAFETY_PICTURES_VERSION_PQ);
            assert_eq!(pictures_a.status, SafetyPicturesStatus::Ready);
            assert_eq!(pictures_a.indices.len(), 4);
            let waiting = b.core.safety_pictures(CHAT_X.into()).unwrap();
            assert_eq!(waiting.status, SafetyPicturesStatus::WaitingForFirstMessage);
            assert!(waiting.indices.is_empty());
            // Waiting can never mark the chat checked by pictures.
            assert_eq!(
                b.core.mark_verified_by_pictures(CHAT_X.into()).unwrap_err(),
                CoreError::Internal
            );
            assert_eq!(b.core.checked_by(CHAT_X.into()).unwrap(), CheckedBy::Nobody);
            let blob = a.core.encrypt_text(CHAT_X.into(), "hi".into()).unwrap();
            assert_eq!(b.core.decrypt_text(CHAT_X.into(), blob).unwrap(), "hi");
            b.reopen();
            assert_eq!(b.core.safety_pictures(CHAT_X.into()).unwrap(), pictures_a);
            // Ready: Same pictures sticks, as a pictures check, across a reload.
            b.core.mark_verified_by_pictures(CHAT_X.into()).unwrap();
            b.reopen();
            assert!(b.core.is_verified(CHAT_X.into()).unwrap());
            assert_eq!(
                b.core.checked_by(CHAT_X.into()).unwrap(),
                CheckedBy::Pictures
            );
            b.core.mark_verified(CHAT_X.into(), true, 3).unwrap();
            assert_eq!(
                b.core.checked_by(CHAT_X.into()).unwrap(),
                CheckedBy::FullNumber
            );

            // Another pairing of the same chat id has other keys, so other digits.
            let mut a2 = Device::new();
            let mut b2 = Device::new();
            pair(&mut a2, &mut b2, CHAT_X);
            assert_ne!(a2.core.safety_number(CHAT_X.into()).unwrap().digits, on_a);
        }

        #[test]
        fn unpaired_chat_is_unknown() {
            let mut a = Device::new();
            let mut b = Device::new();
            assert_eq!(
                a.core.safety_number(CHAT_X.into()).unwrap_err(),
                CoreError::UnknownChat
            );
            assert_eq!(
                a.core.is_verified(CHAT_X.into()).unwrap_err(),
                CoreError::UnknownChat
            );
            assert_eq!(
                a.core.mark_verified(CHAT_X.into(), true, 3).unwrap_err(),
                CoreError::UnknownChat
            );

            // An inviter waiting for the acceptance has no peer key yet: the
            // number does not exist and the flag cannot be set ahead of it.
            let invitation = a.core.create_invitation(CHAT_X.into()).unwrap();
            let before = a.state_bytes(CHAT_X);
            assert_eq!(
                a.core.safety_number(CHAT_X.into()).unwrap_err(),
                CoreError::UnknownChat
            );
            assert_eq!(
                a.core.mark_verified(CHAT_X.into(), true, 3).unwrap_err(),
                CoreError::UnknownChat
            );
            assert_eq!(
                a.core.safety_pictures(CHAT_X.into()).unwrap_err(),
                CoreError::UnknownChat
            );
            assert_eq!(
                a.state_bytes(CHAT_X),
                before,
                "a refused mark never rewrites"
            );
            assert!(!a.core.is_verified(CHAT_X.into()).unwrap());

            // The accepter holds A's key from the invitation, so it can compare
            // right away — and A can once the handshake completes.
            let acceptance = b.core.accept_invitation(CHAT_X.into(), invitation).unwrap();
            let on_b = b.core.safety_number(CHAT_X.into()).unwrap().digits;
            a.core
                .complete_handshake(CHAT_X.into(), acceptance)
                .unwrap();
            assert_eq!(a.core.safety_number(CHAT_X.into()).unwrap().digits, on_b);
            assert!(!a.core.is_verified(CHAT_X.into()).unwrap());
        }

        #[test]
        fn verified_flag_survives_reload() {
            let mut a = Device::new();
            let mut b = Device::new();
            pair(&mut a, &mut b, CHAT_X);
            assert!(!a.core.is_verified(CHAT_X.into()).unwrap());
            assert!(!b.core.is_verified(CHAT_X.into()).unwrap());

            let before = a.state_bytes(CHAT_X);
            a.core.mark_verified(CHAT_X.into(), true, 3).unwrap();
            assert_ne!(
                a.state_bytes(CHAT_X),
                before,
                "the flag is on disk before the call returns"
            );
            assert!(a.core.is_verified(CHAT_X.into()).unwrap());

            a.reopen();
            assert!(a.core.is_verified(CHAT_X.into()).unwrap());
            assert!(
                !b.core.is_verified(CHAT_X.into()).unwrap(),
                "the flag is per device"
            );

            // Unmark round-trips too, and the number itself never changes.
            let number = a.core.safety_number(CHAT_X.into()).unwrap().digits;
            a.core.mark_verified(CHAT_X.into(), false, 3).unwrap();
            a.reopen();
            assert!(!a.core.is_verified(CHAT_X.into()).unwrap());
            assert_eq!(a.core.safety_number(CHAT_X.into()).unwrap().digits, number);

            // The flag never outlives the pairing: a deleted and re-paired chat
            // starts unverified with new keys.
            a.core.mark_verified(CHAT_X.into(), true, 3).unwrap();
            a.core.delete_chat(CHAT_X.into()).unwrap();
            b.core.delete_chat(CHAT_X.into()).unwrap();
            pair(&mut a, &mut b, CHAT_X);
            assert!(!a.core.is_verified(CHAT_X.into()).unwrap());
            assert_ne!(a.core.safety_number(CHAT_X.into()).unwrap().digits, number);
        }

        #[test]
        fn locked_store_and_bad_chat_id_fail_cleanly() {
            let mut a = Device::new();
            let mut b = Device::new();
            pair(&mut a, &mut b, CHAT_X);

            for bad in ["", "../../x", "6F1E9B2C-3D4A-4F5B-8C6D-7E8F9A0B1C2D"] {
                assert_eq!(
                    a.core.safety_number(bad.into()).unwrap_err(),
                    CoreError::Corrupt
                );
                assert_eq!(
                    a.core.mark_verified(bad.into(), true, 3).unwrap_err(),
                    CoreError::Corrupt
                );
                assert_eq!(
                    a.core.is_verified(bad.into()).unwrap_err(),
                    CoreError::Corrupt
                );
            }

            assert_eq!(
                a.core.safety_pictures("../../x".into()).unwrap_err(),
                CoreError::Corrupt
            );

            a.core.close();
            assert_eq!(
                a.core.safety_number(CHAT_X.into()).unwrap_err(),
                CoreError::StoreLocked
            );
            assert_eq!(
                a.core.safety_pictures(CHAT_X.into()).unwrap_err(),
                CoreError::StoreLocked
            );
            assert_eq!(
                a.core.mark_verified(CHAT_X.into(), true, 3).unwrap_err(),
                CoreError::StoreLocked
            );
            assert_eq!(
                a.core.is_verified(CHAT_X.into()).unwrap_err(),
                CoreError::StoreLocked
            );
        }
    }
}
