//! Tests of the post-quantum layer (documents/security/PQ_LAYER.md §18.2).
//!
//! Most run on in-memory [`ChatState`]s through the same pure functions the
//! API layer wraps (`pairing`, `messages`); the ones that must see the state
//! file use a [`support::Device`] with a real store.

pub(crate) mod support {
    /// A rewrite of a message's inner header and slot before its Olm step.
    pub type Tweak = dyn Fn(&mut InnerHeader, Option<&mut PqSlot>);
    use std::fs;
    use std::path::PathBuf;

    use subtle::ConstantTimeEq;
    use vodozemac::olm::{Message as OlmNormalMessage, OlmMessage, PreKeyMessage};
    use zeroize::Zeroizing;

    use crate::api::core::CryptoCore;
    use crate::counters;
    use crate::error::CoreError;
    use crate::formats::{
        decode_text, ContentType, Direction, InnerHeader, Message, OlmType, PqSlot,
        ProtectedMessage, COUNTER_CAP_FLAG,
    };
    use crate::messages::{self, Sealed};
    use crate::pairing;
    use crate::pq::PqState;
    use crate::safety;
    use crate::state::{serialize_exact, ChatState, Role};
    use crate::store::test_support::temp_dir;
    use crate::store::STORE_SUBDIR;

    pub const CHAT_X: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";
    pub const CHAT_Y: &str = "0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d";

    /// B accepts `invitation_text`, A completes; returns B.
    pub fn connect(a: &mut ChatState, invitation_text: &str, chat_id: &str) -> ChatState {
        let invitation =
            pairing::verify_invitation(chat_id, &decode_text(invitation_text).unwrap()).unwrap();
        let (b, acceptance_text) = pairing::accept_invitation(chat_id, &invitation).unwrap();
        let acceptance =
            pairing::verify_acceptance(chat_id, &decode_text(&acceptance_text).unwrap()).unwrap();
        pairing::complete_handshake(a, &acceptance).unwrap();
        b
    }

    /// A chat created protected (`0x08` / `0x09`): `(inviter, accepter)`.
    pub fn born_pair(chat_id: &str) -> (ChatState, ChatState) {
        let (mut a, text) = pairing::create_invitation(chat_id).unwrap();
        let b = connect(&mut a, &text, chat_id);
        (a, b)
    }

    /// A chat paired classically (a `0x06` invitation made before the
    /// update) between two devices that both run the layer.
    pub fn classical_pair(chat_id: &str) -> (ChatState, ChatState) {
        let (mut a, text) = pairing::create_classical_invitation_with(
            chat_id,
            crate::store::random_array().unwrap(),
        )
        .unwrap();
        let b = connect(&mut a, &text, chat_id);
        (a, b)
    }

    pub fn send(from: &mut ChatState, text: &str) -> Vec<u8> {
        decode_text(&messages::encrypt_text(from, text).unwrap()).unwrap()
    }

    pub fn recv(to: &mut ChatState, blob: &[u8]) -> Result<String, CoreError> {
        messages::decrypt_text(to, blob)
    }

    pub fn exchange(from: &mut ChatState, to: &mut ChatState, text: &str) -> Vec<u8> {
        let blob = send(from, text);
        assert_eq!(recv(to, &blob).as_deref(), Ok(text));
        blob
    }

    /// The exact state body (for "nothing was written" checks).
    pub fn body(state: &ChatState) -> Vec<u8> {
        serialize_exact(state).unwrap().to_vec()
    }

    /// A copy of a device's whole state, as someone who copied the file
    /// (and could open it) holds it.
    pub fn copy_state(state: &ChatState) -> ChatState {
        serde_json::from_slice(&body(state)).unwrap()
    }

    pub fn pq(state: &ChatState) -> &PqState {
        state.pq().unwrap()
    }

    pub fn epoch(state: &ChatState) -> u32 {
        pq(state).epoch
    }

    pub fn kind(blob: &[u8]) -> u8 {
        blob[5]
    }

    /// A protected message with the answer's ciphertext in its slot header.
    pub fn has_kem_ct(blob: &[u8]) -> bool {
        kind(blob) == 0x07 && blob[6] & 1 == 1
    }

    /// A protected message carrying an offer: no ciphertext, and longer than
    /// any text message these tests send can be without one.
    pub fn carries_offer(blob: &[u8]) -> bool {
        kind(blob) == 0x07 && !has_kem_ct(blob) && blob.len() > 1200
    }

    pub fn slot_of(blob: &[u8]) -> PqSlot {
        ProtectedMessage::decode(blob).unwrap().0.slot
    }

    /// A message whose inner header (and slot) `tweak` rewrote before the
    /// Olm step: it authenticates under the sender's real session and outer
    /// key. The sender's state advances as for a real send.
    pub fn send_tweaked(
        from: &mut ChatState,
        text: &str,
        tweak: &dyn Fn(&mut InnerHeader, Option<&mut PqSlot>),
    ) -> Vec<u8> {
        match messages::encrypt_payload_tweaked(from, ContentType::Text, text.as_bytes(), tweak)
            .unwrap()
        {
            Sealed::Classical(message) => message.encode().unwrap(),
            Sealed::Protected(out) => {
                let aad = ProtectedMessage::aad_for(&out.slot).unwrap();
                let sealed = out.seal(&aad).unwrap();
                ProtectedMessage {
                    slot: out.slot.clone(),
                    sealed,
                }
                .encode()
                .unwrap()
            }
        }
    }

    /// A classical `0x03` message made on a **copy** of `from`'s session
    /// (nothing of `from` advances), inner version 1 / 2, with `counter` as
    /// given: what a dishonest or rolled-back sender could still produce.
    pub fn forge_classical(from: &ChatState, text: &str, counter: u64) -> Vec<u8> {
        let mut session = from.session().unwrap().unwrap();
        let header = InnerHeader {
            chat_id: from.chat_id.clone(),
            sender_ed25519: from.our_ed25519,
            recipient_ed25519: from.peer_ed25519.unwrap(),
            direction: match from.role {
                Role::Inviter => Direction::AToB,
                Role::Accepter => Direction::BToA,
            },
            counter,
            content_type: ContentType::Text,
            pictures_secret: match from.role {
                Role::Inviter => from.pictures_secret,
                Role::Accepter => None,
            },
            pq: None,
            body: text.as_bytes().to_vec(),
        };
        let (olm_type, olm_body) = match session.encrypt(header.encode().unwrap()).unwrap() {
            OlmMessage::PreKey(message) => (OlmType::PreKey, message.to_bytes()),
            OlmMessage::Normal(message) => (OlmType::Normal, message.to_bytes()),
        };
        Message { olm_type, olm_body }.encode().unwrap()
    }

    /// From a classical pair to an upgraded chat in the three messages of
    /// PQ_LAYER.md §7.2, then one more so both sides know the switch points.
    /// Returns the four blobs.
    pub fn upgrade(a: &mut ChatState, b: &mut ChatState) -> [Vec<u8>; 4] {
        let m1 = exchange(a, b, "m1: shows the flag");
        let m2 = exchange(b, a, "m2: carries the offer");
        let m3 = exchange(a, b, "m3: protected, carries the answer");
        let m4 = exchange(b, a, "m4: protected");
        [m1, m2, m3, m4]
    }

    /// Alternating messages until both sides installed the next epoch;
    /// returns how many messages it took.
    pub fn rekey(a: &mut ChatState, b: &mut ChatState) -> usize {
        let target = epoch(a).max(epoch(b)) + 1;
        let mut sent = 0;
        for _ in 0..200 {
            exchange(a, b, "ping");
            sent += 1;
            if epoch(a) == target && epoch(b) == target {
                return sent;
            }
            exchange(b, a, "pong");
            sent += 1;
            if epoch(a) == target && epoch(b) == target {
                return sent;
            }
        }
        panic!("no re-key within 400 messages");
    }

    /// Runs `f` while this thread sends as the 1.1.7 build did.
    pub fn as_old<T>(f: impl FnOnce() -> T) -> T {
        crate::pq::emulate_1_1_7_sender(true);
        let value = f();
        crate::pq::emulate_1_1_7_sender(false);
        value
    }

    /// The 1.1.7 build's receive path, reproduced from that build's
    /// `messages::decrypt_payload`: inner versions 1 and 2 only (anything else
    /// is `Corrupt`), the counter taken whole by the window. Commits like it.
    pub fn legacy_receive(state: &mut ChatState, blob: &[u8]) -> Result<String, CoreError> {
        let message = Message::decode(blob)?;
        let olm = match message.olm_type {
            OlmType::PreKey => OlmMessage::PreKey(
                PreKeyMessage::from_bytes(&message.olm_body).map_err(|_| CoreError::Corrupt)?,
            ),
            OlmType::Normal => OlmMessage::Normal(
                OlmNormalMessage::from_bytes(&message.olm_body).map_err(|_| CoreError::Corrupt)?,
            ),
        };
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
        if header.pq.is_some() {
            return Err(CoreError::Corrupt);
        }
        let peer = state.peer_ed25519.unwrap();
        let keys =
            header.sender_ed25519.ct_eq(&peer) & header.recipient_ed25519.ct_eq(&state.our_ed25519);
        if header.chat_id != state.chat_id
            || !bool::from(keys)
            || header.content_type != ContentType::Text
        {
            return Err(CoreError::Corrupt);
        }
        let reveal = match (state.role, state.pictures_commit, header.pictures_secret) {
            (Role::Accepter, Some(commit), Some(secret)) => {
                safety::opens_commit(&commit, &state.chat_id, &peer, &secret).then_some(secret)
            }
            (Role::Accepter, Some(_), None) | (_, _, Some(_)) => return Err(CoreError::Corrupt),
            _ => None,
        };
        let (highest, bitmap) =
            counters::accept(state.recv_highest, state.recv_seen_bitmap, header.counter)?;
        state.session = Some(session.pickle());
        state.recv_highest = highest;
        state.recv_seen_bitmap = bitmap;
        if reveal.is_some() && state.pictures_secret.is_none() {
            state.pictures_secret = reveal;
        }
        String::from_utf8(header.body).map_err(|_| CoreError::Corrupt)
    }

    /// Whether a blob's inner header carries the capability flag (read on a
    /// copy of `to`'s session: nothing is spent).
    pub fn flagged_for(to: &ChatState, blob: &[u8]) -> bool {
        let message = Message::decode(blob).unwrap();
        let olm = match message.olm_type {
            OlmType::PreKey => {
                OlmMessage::PreKey(PreKeyMessage::from_bytes(&message.olm_body).unwrap())
            }
            OlmType::Normal => {
                OlmMessage::Normal(OlmNormalMessage::from_bytes(&message.olm_body).unwrap())
            }
        };
        let mut session = to.session().unwrap().unwrap();
        let header = InnerHeader::decode(&session.decrypt(&olm).unwrap()).unwrap();
        header.counter & COUNTER_CAP_FLAG != 0
    }

    /// One device with a real store: state files, reloads.
    pub struct Device {
        pub dir: PathBuf,
        store_key: [u8; 32],
        pub core: CryptoCore,
    }

    impl Device {
        pub fn new() -> Self {
            let dir = temp_dir();
            let store_key = crate::store::random_array().unwrap();
            let core = CryptoCore::open_for_tests(&dir, store_key);
            Self {
                dir,
                store_key,
                core,
            }
        }

        /// A second handle on this device's store, opened while the first
        /// stays open (as the app does when it verifies the password).
        pub fn second_handle(&self) -> CryptoCore {
            CryptoCore::open_for_tests(&self.dir, self.store_key)
        }

        /// Closes and opens the store again: every read comes from disk.
        pub fn reopen(&mut self) {
            self.core.close();
            self.core = CryptoCore::open_for_tests(&self.dir, self.store_key);
        }

        pub fn state_file(&self, chat_id: &str) -> PathBuf {
            self.dir.join(STORE_SUBDIR).join(format!("{chat_id}.state"))
        }

        pub fn state_bytes(&self, chat_id: &str) -> Vec<u8> {
            fs::read(self.state_file(chat_id)).unwrap()
        }

        pub fn state(&self, chat_id: &str) -> ChatState {
            self.core.opened().unwrap().load_state(chat_id).unwrap()
        }

        pub fn send(&mut self, chat_id: &str, text: &str) -> String {
            self.core.encrypt_text(chat_id.into(), text.into()).unwrap()
        }

        pub fn recv(&mut self, chat_id: &str, blob: &str) -> Result<String, CoreError> {
            self.core.decrypt_text(chat_id.into(), blob.into())
        }

        /// Rewrites this device's state for `chat_id` with `edit` and saves.
        pub fn edit(&mut self, chat_id: &str, edit: impl FnOnce(&mut ChatState)) {
            self.core
                .opened_mut()
                .unwrap()
                .with_state_mut(chat_id, |state| {
                    edit(state);
                    Ok(())
                })
                .unwrap();
        }
    }

    impl Drop for Device {
        fn drop(&mut self) {
            let _ = fs::remove_dir_all(&self.dir);
        }
    }

    /// Pairs two devices through the API (a protected pairing).
    pub fn pair_devices(inviter: &mut Device, accepter: &mut Device, chat_id: &str) {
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
}

use support::*;

use crate::error::CoreError;

mod pairing {
    use super::*;
    use crate::formats::decode_text;
    use crate::pairing::{accept_invitation, complete_handshake, create_invitation};
    use crate::pairing::{verify_acceptance, verify_invitation};

    #[test]
    fn new_chat_is_protected_from_the_first_message() {
        let (mut a, invitation) = create_invitation(CHAT_X).unwrap();
        assert_eq!(decode_text(&invitation).unwrap()[5], 0x08);
        assert!(pq(&a).born && pq(&a).pairing_seed.is_some());
        let mut b = connect(&mut a, &invitation, CHAT_X);
        assert!(
            pq(&a).pairing_seed.is_none(),
            "the seed goes with the install"
        );
        for state in [&a, &b] {
            let pq = pq(state);
            assert!(pq.born && pq.peer_capable);
            assert_eq!(pq.epoch, 1);
            assert_eq!((pq.my_since, pq.peer_since), (Some(0), Some(0)));
        }
        assert_eq!(pq(&a).bind, pq(&b).bind, "both hold the same th_1");
        assert_eq!(pq(&a).th, pq(&a).bind);
        assert_eq!(pq(&a).rk, pq(&b).rk);

        // B's first message (an Olm pre-key message) is already protected.
        let b0 = exchange(&mut b, &mut a, "first from b");
        assert_eq!(kind(&b0), 0x07);
        assert_eq!((slot_of(&b0).epoch, slot_of(&b0).n), (1, 0));
        let a0 = exchange(&mut a, &mut b, "first from a");
        assert_eq!(kind(&a0), 0x07);
        assert_eq!(
            crate::api::pq::status_of(pq(&a)).state,
            crate::api::pq::PqChatState::Protected
        );
    }

    #[test]
    fn accepter_writes_before_the_inviter_completes() {
        let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
        let invitation =
            verify_invitation(CHAT_X, &decode_text(&invitation_text).unwrap()).unwrap();
        let (mut b, acceptance_text) = accept_invitation(CHAT_X, &invitation).unwrap();
        let first = send(&mut b, "one");
        let second = send(&mut b, "two");
        // A cannot open them before it completes (no session yet).
        assert_eq!(recv(&mut a, &first), Err(CoreError::Internal));
        let acceptance =
            verify_acceptance(CHAT_X, &decode_text(&acceptance_text).unwrap()).unwrap();
        complete_handshake(&mut a, &acceptance).unwrap();
        assert_eq!(recv(&mut a, &second).as_deref(), Ok("two"));
        assert_eq!(recv(&mut a, &first).as_deref(), Ok("one"));
        exchange(&mut a, &mut b, "reply");
    }
}

mod upgrade {
    use super::*;
    use crate::api::pq::{status_of, PqChatState};

    #[test]
    fn two_updated_devices_upgrade_in_three_messages() {
        let (mut a, mut b) = classical_pair(CHAT_X);
        assert_eq!(status_of(pq(&a)).state, PqChatState::PartnerNotReady);
        let m1 = exchange(&mut a, &mut b, "m1");
        assert_eq!(kind(&m1), 0x03);
        assert!(pq(&b).peer_capable);
        assert_eq!(status_of(pq(&b)).state, PqChatState::Upgrading);
        let m2 = exchange(&mut b, &mut a, "m2");
        assert_eq!(kind(&m2), 0x03);
        assert!(m2.len() > 1200, "the classical message carries the offer");
        // A answered: epoch 1 on A, its messages protected from now on.
        assert_eq!(epoch(&a), 1);
        assert_eq!(status_of(pq(&a)).state, PqChatState::SendingProtected);
        let m3 = exchange(&mut a, &mut b, "m3");
        assert_eq!(kind(&m3), 0x07);
        assert!(has_kem_ct(&m3));
        // B opened its answer: installed, and knows A's switch point.
        assert_eq!(epoch(&b), 1);
        assert_eq!(status_of(pq(&b)).state, PqChatState::Protected);
        assert!(pq(&b).offer.is_none(), "B's seed is gone");
        let m4 = exchange(&mut b, &mut a, "m4");
        assert_eq!(kind(&m4), 0x07);
        assert!(!has_kem_ct(&m4));
        assert_eq!(status_of(pq(&a)).state, PqChatState::Protected);
        // A dropped the pending answer once B's protected message arrived.
        assert!(pq(&a).answer.is_none());
        let m5 = exchange(&mut a, &mut b, "m5");
        assert!(!has_kem_ct(&m5));
        assert_eq!(pq(&a).bind, pq(&b).bind);
        assert!(!pq(&a).born && !pq(&b).born);
    }

    #[test]
    fn either_side_can_offer() {
        // This time B writes first, so A sees the flag first and offers.
        let (mut a, mut b) = classical_pair(CHAT_X);
        exchange(&mut b, &mut a, "b first");
        assert!(pq(&a).peer_capable);
        let offer = exchange(&mut a, &mut b, "a offers");
        assert!(offer.len() > 1200);
        assert_eq!(epoch(&b), 1, "B answered");
        let answer = exchange(&mut b, &mut a, "b protected");
        assert!(has_kem_ct(&answer));
        assert_eq!(epoch(&a), 1, "A installed from B's answer");
        exchange(&mut a, &mut b, "a protected");
        assert_eq!(pq(&a).bind, pq(&b).bind);
        assert_eq!(pq(&a).th, pq(&b).th);
    }
}

mod rekey {
    use super::*;
    use crate::formats::decode_text;
    use crate::messages::spy_outer;
    use crate::pairing::{accept_invitation, verify_invitation};
    use crate::pairing::{complete_handshake, create_invitation, verify_acceptance};

    #[test]
    fn epoch_changes_after_the_threshold() {
        let (mut a, mut b) = born_pair(CHAT_X);
        let mut offer_at = None;
        for i in 0..120 {
            let (from, to) = if i % 2 == 0 {
                (&mut a, &mut b)
            } else {
                (&mut b, &mut a)
            };
            let since = pq(from).since_epoch;
            let blob = exchange(from, to, "x");
            if carries_offer(&blob) && offer_at.is_none() {
                offer_at = Some((i, since));
            }
            if epoch(&a) == 2 && epoch(&b) == 2 {
                break;
            }
        }
        let (index, since) = offer_at.expect("an offer was made");
        assert_eq!(index % 2, 0, "the inviter offers first (10 < 12)");
        assert_eq!(since, crate::pq::PQ_REKEY_AFTER_INVITER);
        assert_eq!((epoch(&a), epoch(&b)), (2, 2));
        assert_eq!(pq(&a).th, pq(&b).th);
        assert_eq!(pq(&a).rk, pq(&b).rk);
        assert_ne!(pq(&a).th, pq(&a).bind, "bind stays th_1");
        exchange(&mut a, &mut b, "after");
        exchange(&mut b, &mut a, "after");
    }

    #[test]
    fn since_epoch_counts_only_current_epoch_protected_messages() {
        let (mut a, mut b) = born_pair(CHAT_X);
        for _ in 0..3 {
            exchange(&mut a, &mut b, "a");
        }
        assert_eq!((pq(&a).since_epoch, pq(&b).since_epoch), (3, 3));
        let held = send(&mut b, "held epoch 1 message");
        assert_eq!(pq(&b).since_epoch, 4);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        let offer = exchange(&mut a, &mut b, "offer");
        assert!(carries_offer(&offer));
        // The message that caused B's install is not counted in the new epoch.
        assert_eq!((epoch(&b), pq(&b).since_epoch), (2, 0));
        exchange(&mut b, &mut a, "answer");
        assert_eq!((epoch(&a), pq(&a).since_epoch), (2, 0));
        assert_eq!(pq(&b).since_epoch, 1, "a sent protected message counts");
        // A protected message of an older epoch does not count.
        assert_eq!(recv(&mut a, &held).as_deref(), Ok("held epoch 1 message"));
        assert_eq!(pq(&a).since_epoch, 0);
        exchange(&mut a, &mut b, "x");
        assert_eq!((pq(&a).since_epoch, pq(&b).since_epoch), (1, 2));
    }

    #[test]
    fn simultaneous_offers_inviter_wins() {
        // A re-key: both offer epoch 2 at once.
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        b.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_ACCEPTER;
        let from_a = send(&mut a, "a offers");
        let from_b = send(&mut b, "b offers");
        assert!(carries_offer(&from_a) && carries_offer(&from_b));
        recv(&mut a, &from_b).unwrap();
        assert_eq!(epoch(&a), 1, "the inviter ignores the accepter's offer");
        assert!(pq(&a).offer.is_some());
        recv(&mut b, &from_a).unwrap();
        assert_eq!(epoch(&b), 2, "the accepter answers the inviter's offer");
        assert!(pq(&b).offer.is_none(), "and wipes its own seed");
        let answer = exchange(&mut b, &mut a, "answer");
        assert!(has_kem_ct(&answer));
        assert_eq!(epoch(&a), 2);
        assert_eq!(pq(&a).th, pq(&b).th);
        exchange(&mut a, &mut b, "both in epoch 2");

        // The epoch 1 upgrade: both learn the flag, then both offer at once.
        let (mut a, mut b) = classical_pair(CHAT_Y);
        let m1 = send(&mut a, "m1");
        let m2 = send(&mut b, "m2");
        recv(&mut b, &m1).unwrap();
        recv(&mut a, &m2).unwrap();
        let offer_a = send(&mut a, "offer a");
        let offer_b = send(&mut b, "offer b");
        assert!(offer_a.len() > 1200 && offer_b.len() > 1200);
        recv(&mut a, &offer_b).unwrap();
        assert_eq!(epoch(&a), 0);
        assert!(pq(&a).offer.is_some());
        recv(&mut b, &offer_a).unwrap();
        assert_eq!(epoch(&b), 1);
        exchange(&mut b, &mut a, "answer");
        assert_eq!(epoch(&a), 1);
        assert_eq!(pq(&a).bind, pq(&b).bind);
    }

    /// The thresholds are two apart (10 and 12), so the two offers cross
    /// whenever the accepter writes past its own threshold before the
    /// inviter's offer reaches it. Here both sides write `each` messages
    /// before either reads, round after round, at the real thresholds: every
    /// message opens, the epochs move on and the two never drift apart.
    #[test]
    fn crossing_messages_at_the_real_thresholds_converge() {
        for each in [1usize, 2, 3, 5] {
            let (mut a, mut b) = born_pair(CHAT_X);
            exchange(&mut b, &mut a, "first");
            let mut both_offered = 0;
            for round in 0..60 {
                let from_a: Vec<_> = (0..each).map(|_| send(&mut a, "from a")).collect();
                let from_b: Vec<_> = (0..each).map(|_| send(&mut b, "from b")).collect();
                if pq(&a).offer.is_some() && pq(&b).offer.is_some() {
                    both_offered += 1;
                }
                for blob in &from_a {
                    assert_eq!(recv(&mut b, blob).as_deref(), Ok("from a"), "round {round}");
                }
                for blob in &from_b {
                    assert_eq!(recv(&mut a, blob).as_deref(), Ok("from b"), "round {round}");
                }
                assert!(epoch(&a).abs_diff(epoch(&b)) <= 1, "round {round}");
            }
            // Taking turns, the two are on one epoch again within a message
            // each way (a new re-key may be the reason they were apart).
            for _ in 0..2 {
                if epoch(&a) == epoch(&b) {
                    break;
                }
                exchange(&mut a, &mut b, "settle");
                exchange(&mut b, &mut a, "settle");
            }
            assert_eq!(epoch(&a), epoch(&b));
            assert_eq!(pq(&a).th, pq(&b).th);
            assert!(epoch(&a) >= 4, "{each} each: epoch {}", epoch(&a));
            println!(
                "crossing, {each} each for 60 rounds: epoch {}, both had an offer out in {both_offered} rounds",
                epoch(&a)
            );
        }
    }

    #[test]
    fn lost_offer_is_repeated() {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        let lost = send(&mut a, "offer, lost");
        assert!(carries_offer(&lost));
        for i in 0..3 {
            let blob = exchange(&mut a, &mut b, "plain");
            assert!(!carries_offer(&blob), "message {i} after the offer");
        }
        assert_eq!(epoch(&b), 1);
        let again = exchange(&mut a, &mut b, "offer again");
        assert!(carries_offer(&again), "every 4th message carries it");
        assert_eq!(epoch(&b), 2);
        exchange(&mut b, &mut a, "answer");
        assert_eq!(epoch(&a), 2);
    }

    #[test]
    fn lost_answer_is_repeated() {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        exchange(&mut a, &mut b, "offer");
        let lost = send(&mut b, "answer, lost");
        assert!(has_kem_ct(&lost));
        let again = exchange(&mut b, &mut a, "answer again");
        assert!(has_kem_ct(&again), "every message repeats the ciphertext");
        assert_eq!(epoch(&a), 2);
        assert!(pq(&b).answer.is_some(), "until B hears from A in epoch 2");
        exchange(&mut a, &mut b, "a in epoch 2");
        assert!(pq(&b).answer.is_none());
        let plain = exchange(&mut b, &mut a, "no ciphertext any more");
        assert!(!has_kem_ct(&plain));
        // The lost one still opens later (its index is in the window).
        assert_eq!(recv(&mut a, &lost).as_deref(), Ok("answer, lost"));
    }

    #[test]
    fn answer_arrives_out_of_order() {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        exchange(&mut a, &mut b, "offer");
        let answers: Vec<Vec<u8>> = (0..4).map(|i| send(&mut b, &format!("e2 #{i}"))).collect();
        assert_eq!(slot_of(&answers[3]).n, 3);
        assert_eq!(recv(&mut a, &answers[3]).as_deref(), Ok("e2 #3"));
        assert_eq!(epoch(&a), 2, "index 3 installs the epoch");
        for (i, blob) in answers.iter().enumerate().take(3) {
            assert_eq!(recv(&mut a, blob), Ok(format!("e2 #{i}")));
        }
        for blob in &answers {
            assert_eq!(recv(&mut a, blob), Err(CoreError::Replay));
        }
    }

    #[test]
    fn a_copied_state_stops_reading_after_the_next_fresh_rekey() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "before the copy");
        exchange(&mut b, &mut a, "before the copy");
        assert!(pq(&b).offer.is_none() && pq(&a).offer.is_none());
        let mut spy = copy_state(&b); // no offer out on either side
        let (mut read_epoch_1, mut read_epoch_2) = (0, 0);
        let mut epoch_2_seen = 0;
        for _ in 0..80 {
            let blob = exchange(&mut a, &mut b, "a to b");
            let opened = spy_outer(&mut spy, &blob);
            match slot_of(&blob).epoch {
                1 => {
                    assert!(opened, "the copy reads the epoch it holds");
                    read_epoch_1 += 1;
                }
                _ => {
                    epoch_2_seen += 1;
                    if opened {
                        read_epoch_2 += 1;
                    }
                }
            }
            exchange(&mut b, &mut a, "b to a");
            if epoch_2_seen >= 5 {
                break;
            }
        }
        // Four or five of A's messages before the re-key at 10 / 12.
        assert!(read_epoch_1 >= 3, "{read_epoch_1}");
        assert_eq!(epoch_2_seen, 5);
        assert_eq!(read_epoch_2, 0, "healed at the first re-key after the copy");
    }

    #[test]
    fn a_copy_with_an_outstanding_offer_reads_one_more_epoch() {
        // B (the accepter) has an offer out when its state is copied.
        let (mut a, mut b) = born_pair(CHAT_X);
        b.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_ACCEPTER;
        let offer = send(&mut b, "b offers");
        assert!(carries_offer(&offer));
        let mut spy = copy_state(&b);
        assert!(pq(&spy).offer.is_some());
        recv(&mut a, &offer).unwrap();
        let mut by_epoch = std::collections::BTreeMap::<u32, (u32, u32)>::new();
        for _ in 0..120 {
            let blob = exchange(&mut a, &mut b, "a to b");
            let entry = by_epoch.entry(slot_of(&blob).epoch).or_default();
            entry.0 += 1;
            if spy_outer(&mut spy, &blob) {
                entry.1 += 1;
            }
            exchange(&mut b, &mut a, "b to a");
            if by_epoch.get(&3).is_some_and(|counts| counts.0 >= 3) {
                break;
            }
        }
        let (sent_2, read_2) = by_epoch[&2];
        assert_eq!(read_2, sent_2, "the copied seed opens the epoch it creates");
        let (sent_3, read_3) = by_epoch[&3];
        assert!(sent_3 >= 3);
        assert_eq!(read_3, 0, "and nothing after the next fresh re-key");

        // The same for a copy of an inviter whose invitation is pending.
        let (mut a, invitation_text) = create_invitation(CHAT_Y).unwrap();
        let mut spy = copy_state(&a);
        let invitation =
            verify_invitation(CHAT_Y, &decode_text(&invitation_text).unwrap()).unwrap();
        let (mut b, acceptance_text) = accept_invitation(CHAT_Y, &invitation).unwrap();
        let acceptance =
            verify_acceptance(CHAT_Y, &decode_text(&acceptance_text).unwrap()).unwrap();
        complete_handshake(&mut a, &acceptance).unwrap();
        // The copier sees the acceptance on the channel and completes too.
        complete_handshake(&mut spy, &acceptance).unwrap();
        let mut by_epoch = std::collections::BTreeMap::<u32, (u32, u32)>::new();
        for _ in 0..120 {
            let blob = exchange(&mut b, &mut a, "b to a");
            let entry = by_epoch.entry(slot_of(&blob).epoch).or_default();
            entry.0 += 1;
            if spy_outer(&mut spy, &blob) {
                entry.1 += 1;
            }
            exchange(&mut a, &mut b, "a to b");
            if by_epoch.get(&2).is_some_and(|counts| counts.0 >= 3) {
                break;
            }
        }
        assert_eq!(
            by_epoch[&1].1, by_epoch[&1].0,
            "the pairing seed opens epoch 1"
        );
        assert_eq!(by_epoch[&2].1, 0);
    }
}

mod status {
    use super::*;
    use crate::api::pq::{status_of, PqChatState};

    #[test]
    fn answerer_reports_sending_protected_until_the_partner_switches() {
        let (mut a, mut b) = classical_pair(CHAT_X);
        exchange(&mut a, &mut b, "m1");
        exchange(&mut b, &mut a, "m2 with the offer");
        let on_a = status_of(pq(&a));
        assert_eq!(on_a.state, PqChatState::SendingProtected);
        assert!(!on_a.refuses_classical && !on_a.from_start);
        assert_eq!(on_a.epoch, 1);
        // The partner has not switched: its classical messages still open.
        let classical = exchange(&mut b, &mut a, "m3, still classical");
        assert_eq!(kind(&classical), 0x03);
        assert_eq!(status_of(pq(&a)).state, PqChatState::SendingProtected);
        exchange(&mut a, &mut b, "m4 protected");
        exchange(&mut b, &mut a, "m5 protected");
        let on_a = status_of(pq(&a));
        assert_eq!(on_a.state, PqChatState::Protected);
        assert!(on_a.refuses_classical);
        // A chat created protected is Protected from the start, invitation
        // pending included.
        let (pending, _) = crate::pairing::create_invitation(CHAT_Y).unwrap();
        let status = status_of(pq(&pending));
        assert_eq!(status.state, PqChatState::Protected);
        assert!(status.from_start && status.refuses_classical);
        assert_eq!(status.epoch, 0);
    }
}

mod tamper {
    use super::*;
    use crate::formats::{decode_text, encode_text, Invitation, KEM_EK_LEN};
    use crate::pq::{kem_ek, kem_encaps};

    #[test]
    fn every_byte_of_a_protected_message() {
        let mut a = Device::new();
        let mut b = Device::new();
        pair_devices(&mut a, &mut b, CHAT_X);
        // One ordinary message and one that carries a re-key answer (with its
        // ciphertext, not installed yet on the receiving side).
        let plain = a.send(CHAT_X, "plain");
        a.edit(CHAT_X, |state| {
            state.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        });
        let offer = a.send(CHAT_X, "offer");
        b.recv(CHAT_X, &offer).unwrap();
        let answer = b.send(CHAT_X, "answer");
        for (receiver, blob) in [(&mut b, plain), (&mut a, answer)] {
            let before = receiver.state_bytes(CHAT_X);
            let bytes = decode_text(&blob).unwrap();
            for offset in 0..bytes.len() {
                let mut tampered = bytes.clone();
                tampered[offset] ^= 0x01;
                assert!(
                    receiver.recv(CHAT_X, &encode_text(&tampered)).is_err(),
                    "offset {offset} accepted"
                );
                assert_eq!(receiver.state_bytes(CHAT_X), before, "offset {offset}");
            }
            let mut extended = bytes.clone();
            extended.push(0);
            assert!(receiver.recv(CHAT_X, &encode_text(&extended)).is_err());
            assert!(receiver
                .recv(CHAT_X, &encode_text(&bytes[..bytes.len() - 1]))
                .is_err());
            assert_eq!(receiver.state_bytes(CHAT_X), before);
            receiver.recv(CHAT_X, &blob).unwrap();
        }
    }

    #[test]
    fn slot_header_epoch_index_flags() {
        let (mut a, mut b) = born_pair(CHAT_X);
        let blob = send(&mut a, "x");
        let before = body(&b);
        let with = |edit: &dyn Fn(&mut Vec<u8>)| {
            let mut copy = blob.clone();
            edit(&mut copy);
            copy
        };
        let cases: Vec<(&str, Vec<u8>, CoreError)> = vec![
            (
                "epoch 0",
                with(&|v| v[7..11].copy_from_slice(&0u32.to_be_bytes())),
                CoreError::Corrupt,
            ),
            (
                "epoch 2",
                with(&|v| v[7..11].copy_from_slice(&2u32.to_be_bytes())),
                CoreError::Corrupt,
            ),
            (
                "epoch max",
                with(&|v| v[7..11].copy_from_slice(&u32::MAX.to_be_bytes())),
                CoreError::Corrupt,
            ),
            ("index + 1", with(&|v| v[14] ^= 1), CoreError::Corrupt),
            (
                "index within the sub-chain jump",
                with(&|v| v[11..15].copy_from_slice(&5000u32.to_be_bytes())),
                CoreError::Corrupt,
            ),
            (
                "index beyond the sub-chain jump",
                with(&|v| v[11..15].copy_from_slice(&u32::MAX.to_be_bytes())),
                CoreError::TooOld,
            ),
            ("reserved flag", with(&|v| v[6] |= 0x02), CoreError::Corrupt),
            (
                "kem flag, no ciphertext",
                with(&|v| v[6] |= 0x01),
                CoreError::Corrupt,
            ),
            ("nonce", with(&|v| v[20] ^= 0x80), CoreError::Corrupt),
        ];
        for (case, tampered, expected) in cases {
            assert_eq!(recv(&mut b, &tampered), Err(expected), "{case}");
            assert_eq!(body(&b), before, "{case}");
        }
        assert_eq!(recv(&mut b, &blob).as_deref(), Ok("x"));
    }

    #[test]
    fn kem_ct_swapped() {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        exchange(&mut a, &mut b, "offer");
        let answer = send(&mut b, "answer");
        assert!(has_kem_ct(&answer));
        // Another valid ciphertext against A's own offer key.
        let ek = kem_ek(&pq(&a).offer.as_ref().unwrap().seed).unwrap();
        let (other_ct, _) = kem_encaps(&ek).unwrap();
        let mut swapped = answer.clone();
        swapped[39..39 + other_ct.len()].copy_from_slice(&other_ct);
        let before = body(&a);
        assert_eq!(recv(&mut a, &swapped), Err(CoreError::Corrupt));
        assert_eq!(body(&a), before, "the offer seed is still there");
        assert_eq!(recv(&mut a, &answer).as_deref(), Ok("answer"));
        assert_eq!(epoch(&a), 2);
    }

    #[test]
    fn answer_hash_mismatch() {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        exchange(&mut a, &mut b, "offer");
        let forged = send_tweaked(&mut b, "forged", &|header, _| {
            header.pq.as_mut().unwrap().answer_ct_hash = Some([0; 32]);
        });
        let before = body(&a);
        assert_eq!(recv(&mut a, &forged), Err(CoreError::Corrupt));
        assert_eq!(body(&a), before);
        // A ciphertext with no ANSWER flag inside, and ANSWER with no
        // ciphertext outside.
        let no_answer = send_tweaked(&mut b, "no answer flag", &|header, _| {
            header.pq.as_mut().unwrap().answer_ct_hash = None;
        });
        assert_eq!(recv(&mut a, &no_answer), Err(CoreError::Corrupt));
        exchange(&mut b, &mut a, "honest answer");
        exchange(&mut a, &mut b, "epoch 2");
        let stray = send_tweaked(&mut b, "stray answer flag", &|header, _| {
            header.pq.as_mut().unwrap().answer_ct_hash = Some([7; 32]);
        });
        let before = body(&a);
        assert_eq!(recv(&mut a, &stray), Err(CoreError::Corrupt));
        assert_eq!(body(&a), before);
    }

    #[test]
    fn inner_slot_differs_from_outer() {
        let (mut a, mut b) = born_pair(CHAT_X);
        let before = body(&b);
        let tweaks: [&Tweak; 4] = [
            &|header, _| header.pq.as_mut().unwrap().slot.as_mut().unwrap().n += 1,
            &|header, _| header.pq.as_mut().unwrap().slot.as_mut().unwrap().epoch += 1,
            &|header, _| header.pq.as_mut().unwrap().slot = None,
            &|header, _| header.pq = None,
        ];
        for (i, tweak) in tweaks.iter().enumerate() {
            let mut sender = copy_state(&a);
            let forged = send_tweaked(&mut sender, "forged", *tweak);
            assert_eq!(recv(&mut b, &forged), Err(CoreError::Corrupt), "tweak {i}");
            assert_eq!(body(&b), before, "tweak {i}");
        }
        // Re-wrapped under another outer index: the outer key does not fit.
        let mut sender = copy_state(&a);
        let rewrapped = send_tweaked(&mut sender, "rewrapped", &|_, slot| {
            slot.unwrap().n += 1;
        });
        assert_eq!(recv(&mut b, &rewrapped), Err(CoreError::Corrupt));
        exchange(&mut a, &mut b, "honest");
    }

    #[test]
    fn invalid_encapsulation_key_is_corrupt() {
        // In an invitation, correctly signed.
        let (a, text) = crate::pairing::create_invitation(CHAT_X).unwrap();
        let mut invitation = Invitation::decode(&decode_text(&text).unwrap()).unwrap();
        invitation.kem_ek = Some(vec![0xff; KEM_EK_LEN]);
        invitation.signature = a
            .account()
            .unwrap()
            .sign(invitation.to_be_signed().unwrap())
            .to_bytes();
        let bad = invitation.encode().unwrap();
        let verified = crate::pairing::verify_invitation(CHAT_X, &bad).unwrap();
        assert_eq!(
            crate::pairing::accept_invitation(CHAT_X, &verified).map(|_| ()),
            Err(CoreError::Corrupt)
        );
        // In an offer.
        let (mut a, mut b) = born_pair(CHAT_Y);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        let forged = send_tweaked(&mut a, "bad offer", &|header, _| {
            header.pq.as_mut().unwrap().offer.as_mut().unwrap().ek = vec![0xff; KEM_EK_LEN];
        });
        let before = body(&b);
        assert_eq!(recv(&mut b, &forged), Err(CoreError::Corrupt));
        assert_eq!(body(&b), before);
        // And an offer two epochs ahead.
        let ahead = send_tweaked(&mut a, "ahead", &|header, _| {
            let pq = header.pq.as_mut().unwrap();
            if let Some(offer) = pq.offer.as_mut() {
                offer.epoch = 3;
            } else {
                pq.offer = Some(crate::formats::InnerOffer {
                    epoch: 3,
                    ek: kem_ek(&[9; 64]).unwrap(),
                });
            }
        });
        assert_eq!(recv(&mut b, &ahead), Err(CoreError::Corrupt));
        assert_eq!(body(&b), before);
    }

    #[test]
    fn classical_inner_v3_rules() {
        // Inside a classical blob, version 3 only carries the epoch 1 offer:
        // no slot, no answer, an offer, for epoch 1 (PQ_LAYER.md §5.5).
        let (mut a, mut b) = classical_pair(CHAT_X);
        exchange(&mut b, &mut a, "b shows the flag");
        let tweaks: [&Tweak; 3] = [
            &|header, _| {
                header.pq.as_mut().unwrap().slot = Some(crate::formats::InnerSlot {
                    epoch: 1,
                    n: 0,
                    since: 0,
                })
            },
            &|header, _| header.pq.as_mut().unwrap().offer.as_mut().unwrap().epoch = 2,
            &|header, _| header.pq.as_mut().unwrap().offer = None,
        ];
        let before = body(&b);
        for (i, tweak) in tweaks.iter().enumerate() {
            let mut sender = copy_state(&a);
            let forged = send_tweaked(&mut sender, "forged", *tweak);
            assert_eq!(kind(&forged), 0x03);
            assert_eq!(recv(&mut b, &forged), Err(CoreError::Corrupt), "tweak {i}");
            assert_eq!(body(&b), before, "tweak {i}");
        }
        exchange(&mut a, &mut b, "the honest offer");
        assert_eq!(epoch(&b), 1);
    }

    #[test]
    fn relabelled_types() {
        let (mut a, invitation_text) = crate::pairing::create_invitation(CHAT_X).unwrap();
        let invitation = decode_text(&invitation_text).unwrap();
        let mut as_06 = invitation.clone();
        as_06[5] = 0x06;
        assert!(crate::pairing::verify_invitation(CHAT_X, &as_06).is_err());
        let verified = crate::pairing::verify_invitation(CHAT_X, &invitation).unwrap();
        let (mut b, acceptance_text) =
            crate::pairing::accept_invitation(CHAT_X, &verified).unwrap();
        let acceptance = decode_text(&acceptance_text).unwrap();
        let mut as_02 = acceptance.clone();
        as_02[5] = 0x02;
        assert!(crate::pairing::verify_acceptance(CHAT_X, &as_02).is_err());
        let accepted = crate::pairing::verify_acceptance(CHAT_X, &acceptance).unwrap();
        crate::pairing::complete_handshake(&mut a, &accepted).unwrap();

        let message = send(&mut a, "x");
        let mut as_03 = message.clone();
        as_03[5] = 0x03;
        let before = body(&b);
        assert_eq!(recv(&mut b, &as_03), Err(CoreError::Unprotected));
        assert_eq!(body(&b), before);
        // A 0x0A header relabelled 0x04 no longer parses as a container.
        let setup = crate::files::ChatFileSetup::random().unwrap();
        let (_, header) = crate::files::wrap_file_key(&mut a, "f.bin", &setup).unwrap();
        let mut bytes = header.encode().unwrap();
        assert_eq!(bytes[5], 0x0A);
        bytes[5] = 0x04;
        let relabelled = crate::formats::FileHeader::decode(&bytes);
        if let Ok((header, _)) = relabelled {
            assert!(crate::files::unwrap_file_key(&mut b, &header).is_err());
        }
        assert_eq!(body(&b), before);
        assert_eq!(recv(&mut b, &message).as_deref(), Ok("x"));
    }
}

mod cross_chat {
    use super::*;

    #[test]
    fn a_protected_blob_of_another_chat_is_corrupt() {
        // A has two chats; B's message for X is pasted into Y.
        let (mut a_x, mut b) = born_pair(CHAT_X);
        let (mut a_y, mut c) = born_pair(CHAT_Y);
        let from_b = send(&mut b, "for x");
        let from_c = send(&mut c, "for y");
        let before = body(&a_y);
        assert_eq!(recv(&mut a_y, &from_b), Err(CoreError::Corrupt));
        assert_eq!(body(&a_y), before);
        assert_eq!(recv(&mut a_x, &from_c), Err(CoreError::Corrupt));
        assert_eq!(recv(&mut a_x, &from_b).as_deref(), Ok("for x"));
        assert_eq!(recv(&mut a_y, &from_c).as_deref(), Ok("for y"));
    }
}

mod downgrade {
    use super::*;
    use crate::formats::{decode_text, COUNTER_CAP_FLAG};
    use crate::pairing::{accept_invitation, complete_handshake, create_invitation};
    use crate::pairing::{verify_acceptance, verify_invitation};

    #[test]
    fn classical_message_in_a_born_chat_is_unprotected() {
        let (a, mut b) = born_pair(CHAT_X);
        let forged = forge_classical(&a, "classical", a.send_counter | COUNTER_CAP_FLAG);
        let before = body(&b);
        assert_eq!(recv(&mut b, &forged), Err(CoreError::Unprotected));
        assert_eq!(body(&b), before);
        // Without the flag, or an inner version 3 offer: the same.
        let unflagged = forge_classical(&a, "classical", a.send_counter);
        assert_eq!(recv(&mut b, &unflagged), Err(CoreError::Unprotected));
        assert_eq!(body(&b), before);
    }

    #[test]
    fn classical_message_after_the_switch_point_is_unprotected() {
        let (mut a, mut b) = classical_pair(CHAT_X);
        upgrade(&mut a, &mut b);
        let since = pq(&b).peer_since.unwrap();
        let forged = forge_classical(&a, "classical again", a.send_counter | COUNTER_CAP_FLAG);
        assert!(a.send_counter >= since);
        let before = body(&b);
        assert_eq!(recv(&mut b, &forged), Err(CoreError::Unprotected));
        assert_eq!(body(&b), before, "nothing written, the Olm key not spent");
        // A's real next message uses the same Olm message key and opens.
        exchange(&mut a, &mut b, "the real one");
    }

    #[test]
    fn stale_classical_message_before_the_switch_point_opens() {
        let (mut a, mut b) = classical_pair(CHAT_X);
        exchange(&mut a, &mut b, "m1");
        let stale = send(&mut a, "made before A switched");
        assert_eq!(kind(&stale), 0x03);
        exchange(&mut b, &mut a, "m2 with the offer");
        exchange(&mut a, &mut b, "m3 protected");
        let since = pq(&b).peer_since.unwrap();
        assert_eq!(since, 2);
        assert_eq!(
            recv(&mut b, &stale).as_deref(),
            Ok("made before A switched")
        );
        assert_eq!(recv(&mut b, &stale), Err(CoreError::Replay));
    }

    #[test]
    fn classical_acceptance_for_a_pq_invitation_is_unprotected() {
        let (mut a, invitation_text) = create_invitation(CHAT_X).unwrap();
        let invitation =
            verify_invitation(CHAT_X, &decode_text(&invitation_text).unwrap()).unwrap();
        // Someone answers the 0x08 invitation with a classical 0x02.
        let mut stripped = invitation.clone();
        stripped.kem_ek = None;
        let (_, classical_text) = accept_invitation(CHAT_X, &stripped).unwrap();
        let classical = verify_acceptance(CHAT_X, &decode_text(&classical_text).unwrap()).unwrap();
        assert_eq!(decode_text(&classical_text).unwrap()[5], 0x02);
        let before = body(&a);
        assert_eq!(
            complete_handshake(&mut a, &classical),
            Err(CoreError::Unprotected)
        );
        assert_eq!(
            crate::pairing::answers_invitation(&a, &classical),
            Err(CoreError::Unprotected)
        );
        assert_eq!(body(&a), before);
        // The other way round: a 0x09 for a classical invitation.
        let (mut old, old_text) =
            crate::pairing::create_classical_invitation_with(CHAT_Y, [1; 32]).unwrap();
        let old_invitation = verify_invitation(CHAT_Y, &decode_text(&old_text).unwrap()).unwrap();
        let mut upgraded = old_invitation.clone();
        upgraded.kem_ek = invitation.kem_ek.clone();
        let (_, pq_text) = accept_invitation(CHAT_Y, &upgraded).unwrap();
        let pq_acceptance = verify_acceptance(CHAT_Y, &decode_text(&pq_text).unwrap()).unwrap();
        assert_eq!(
            complete_handshake(&mut old, &pq_acceptance),
            Err(CoreError::Corrupt)
        );
        // The genuine answer still completes.
        let (_, genuine_text) = accept_invitation(CHAT_X, &invitation).unwrap();
        let genuine = verify_acceptance(CHAT_X, &decode_text(&genuine_text).unwrap()).unwrap();
        complete_handshake(&mut a, &genuine).unwrap();
    }

    #[test]
    fn a_protected_device_never_emits_a_classical_blob() {
        let setup = crate::files::ChatFileSetup::random().unwrap();
        let (mut born_a, mut born_b) = born_pair(CHAT_X);
        let (mut up_a, mut up_b) = classical_pair(CHAT_Y);
        upgrade(&mut up_a, &mut up_b);
        for (a, b) in [(&mut born_a, &mut born_b), (&mut up_a, &mut up_b)] {
            for i in 0..130 {
                let (from, to) = if i % 3 == 0 {
                    (&mut *b, &mut *a)
                } else {
                    (&mut *a, &mut *b)
                };
                if i % 7 == 0 {
                    let (_, header) = crate::files::wrap_file_key(from, "f.bin", &setup).unwrap();
                    assert_eq!(header.encode().unwrap()[5], 0x0A, "file {i}");
                    crate::files::unwrap_file_key(to, &header).unwrap();
                } else {
                    let blob = exchange(from, to, "text");
                    assert_eq!(kind(&blob), 0x07, "message {i}");
                }
            }
            assert!(epoch(a) >= 2, "re-keys ran meanwhile");
        }
    }

    #[test]
    fn changed_pq_since_is_corrupt() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "x");
        let before = body(&b);
        for since in [1u64, 5, u64::MAX >> 2] {
            let mut sender = copy_state(&a);
            let forged = send_tweaked(&mut sender, "forged", &move |header, _| {
                header.pq.as_mut().unwrap().slot.as_mut().unwrap().since = since;
            });
            assert_eq!(
                recv(&mut b, &forged),
                Err(CoreError::Corrupt),
                "since {since}"
            );
            assert_eq!(body(&b), before);
        }
        exchange(&mut a, &mut b, "honest");
    }
}

mod replay {
    use super::*;

    #[test]
    fn same_blob_twice_is_replay() {
        let (mut a, mut b) = born_pair(CHAT_X);
        let blob = exchange(&mut a, &mut b, "once");
        let before = body(&b);
        assert_eq!(recv(&mut b, &blob), Err(CoreError::Replay));
        assert_eq!(body(&b), before);
    }

    #[test]
    fn after_the_window_is_too_old() {
        let (mut a, mut b) = born_pair(CHAT_X);
        let first = exchange(&mut a, &mut b, "first");
        for _ in 0..64 {
            exchange(&mut a, &mut b, "more");
        }
        assert_eq!(recv(&mut b, &first), Err(CoreError::TooOld));
    }
}

mod order {
    use super::*;
    use crate::pq::{
        recv_slot, PqRecvChain, PqSendChain, PQ_MAX_SUBCHAIN_JUMP, PQ_SUBCHAIN_LEN, PQ_WINDOW,
    };

    #[test]
    fn sixty_three_behind_opens_sixty_four_does_not() {
        // Olm keeps 40 skipped keys per chain, so the two held messages sit on
        // an older Olm chain (B replies in between): the outer window and the
        // counter window are what decide here.
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "p, index 0");
        let x = send(&mut a, "x, index 1");
        let y = send(&mut a, "y, index 2");
        exchange(&mut b, &mut a, "reply");
        let mut newest = Vec::new();
        for _ in 3..=65 {
            newest = send(&mut a, "newer");
        }
        assert_eq!(slot_of(&newest).n, 65);
        assert_eq!(recv(&mut b, &newest).as_deref(), Ok("newer"));
        assert_eq!(recv(&mut b, &y).as_deref(), Ok("y, index 2"), "63 behind");
        let before = body(&b);
        assert_eq!(recv(&mut b, &x), Err(CoreError::TooOld), "64 behind");
        assert_eq!(body(&b), before);
    }

    #[test]
    fn a_jump_over_more_sub_chains_than_the_limit_is_too_old() {
        let chain = || PqRecvChain::new(1, &[7; 32], &[9; 32]);
        let len = PQ_SUBCHAIN_LEN;
        let limit = (PQ_MAX_SUBCHAIN_JUMP + 1) * len + PQ_WINDOW - 1;
        let mut far = chain();
        assert_eq!(
            recv_slot(&mut far, limit).map(|_| ()),
            Err(CoreError::TooOld)
        );
        assert_eq!(far.next, 0, "nothing advanced");
        let mut edge = chain();
        recv_slot(&mut edge, limit - 1).unwrap();
        assert_eq!(edge.next, limit);
        assert_eq!(
            edge.skipped.len(),
            63,
            "only the last 63 skipped keys are kept"
        );
        assert!(edge.skipped.iter().all(|(i, _)| limit - 1 - i < 64));
        // The same key comes out of the window whichever path derived it.
        let mut direct = chain();
        let mut stepwise = chain();
        let key_5 = recv_slot(&mut direct, 5).unwrap();
        for i in 0..5 {
            recv_slot(&mut stepwise, i).unwrap();
        }
        assert_eq!(*recv_slot(&mut stepwise, 5).unwrap(), *key_5);
        assert_eq!(
            recv_slot(&mut direct, 5).map(|_| ()),
            Err(CoreError::Replay)
        );
        assert!(recv_slot(&mut direct, 2).is_ok(), "skipped key used once");
        assert_eq!(
            recv_slot(&mut direct, 2).map(|_| ()),
            Err(CoreError::Replay)
        );
    }

    /// Across sub-chain boundaries the sender's keys, a receiver stepping
    /// through every index and a receiver jumping far ahead all agree.
    #[test]
    fn sub_chains_agree_between_sender_stepper_and_jumper() {
        let (ck, seed) = ([7u8; 32], [9u8; 32]);
        let mut sender = PqSendChain::new(1, &ck, &seed);
        let sent: Vec<[u8; 32]> = (0..3 * PQ_SUBCHAIN_LEN + 20)
            .map(|i| {
                let (n, mk) = sender.next_key().unwrap();
                assert_eq!(n, i);
                *mk
            })
            .collect();
        let mut stepper = PqRecvChain::new(1, &ck, &seed);
        for (i, key) in sent.iter().enumerate() {
            assert_eq!(*recv_slot(&mut stepper, i as u32).unwrap(), *key, "{i}");
        }
        for target in [
            PQ_SUBCHAIN_LEN - 1,
            PQ_SUBCHAIN_LEN,
            PQ_SUBCHAIN_LEN + 30,
            2 * PQ_SUBCHAIN_LEN + 5,
            3 * PQ_SUBCHAIN_LEN + 9,
        ] {
            let mut jumper = PqRecvChain::new(1, &ck, &seed);
            assert_eq!(
                *recv_slot(&mut jumper, target).unwrap(),
                sent[target as usize]
            );
            // The window behind it holds the right keys, across a boundary too.
            for back in 1..PQ_WINDOW.min(target + 1) {
                let i = target - back;
                assert_eq!(
                    *recv_slot(&mut jumper, i).unwrap(),
                    sent[i as usize],
                    "{target} {i}"
                );
            }
            // The chain goes on from there.
            let next = target + 1;
            assert_eq!(*recv_slot(&mut jumper, next).unwrap(), sent[next as usize]);
        }
    }

    #[test]
    fn a_rejected_message_spends_no_outer_key_and_no_olm_key() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "warm up");
        let before = body(&b);
        // Damaged sealed part: refused at the outer AEAD.
        let mut sender = copy_state(&a);
        let mut damaged = send(&mut sender, "damaged");
        let last = damaged.len() - 1;
        damaged[last] ^= 1;
        assert_eq!(recv(&mut b, &damaged), Err(CoreError::Corrupt));
        // A dishonest inner header: refused after the Olm step.
        let mut sender = copy_state(&a);
        let dishonest = send_tweaked(&mut sender, "dishonest", &|header, _| {
            header.content_type = crate::formats::ContentType::FileKeyEnvelope;
        });
        assert_eq!(recv(&mut b, &dishonest), Err(CoreError::Corrupt));
        assert_eq!(body(&b), before);
        // The real message at the same outer index and Olm key opens.
        let real = send(&mut a, "real");
        assert_eq!(slot_of(&real).n, slot_of(&damaged).n);
        assert_eq!(recv(&mut b, &real).as_deref(), Ok("real"));
    }
}

mod overlap {
    use super::*;
    use crate::pq::{PqRecvChain, PqState, PQ_MAX_RECV_EPOCHS};

    /// A and B in epoch 2, with two A→B messages of epoch 1 held back.
    fn epoch_2_with_held() -> (
        crate::state::ChatState,
        crate::state::ChatState,
        [Vec<u8>; 2],
    ) {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        exchange(&mut a, &mut b, "offer");
        let held = [send(&mut a, "held 1"), send(&mut a, "held 2")];
        exchange(&mut b, &mut a, "answer");
        assert_eq!((epoch(&a), epoch(&b)), (2, 2));
        (a, b, held)
    }

    #[test]
    fn old_epoch_message_opens_until_64_newer() {
        let (mut a, mut b, held) = epoch_2_with_held();
        for _ in 0..62 {
            exchange(&mut a, &mut b, "epoch 2");
        }
        assert_eq!(pq(&b).recv.iter().find(|c| c.epoch == 2).unwrap().next, 62);
        assert_eq!(recv(&mut b, &held[0]).as_deref(), Ok("held 1"), "63 behind");
        assert!(pq(&b).recv.iter().any(|c| c.epoch == 1));
    }

    #[test]
    fn dropped_epoch_is_too_old() {
        let (mut a, mut b, held) = epoch_2_with_held();
        for _ in 0..64 {
            exchange(&mut a, &mut b, "epoch 2");
        }
        assert!(
            pq(&b).recv.iter().all(|c| c.epoch != 1),
            "64 newer indexes drop the epoch"
        );
        for blob in &held {
            assert_eq!(recv(&mut b, blob), Err(CoreError::TooOld));
        }
    }

    #[test]
    fn at_most_five_receiving_epochs() {
        let chain = |epoch, next| {
            let mut chain = PqRecvChain::new(epoch, &[epoch as u8; 32], &[0; 32]);
            chain.next = next;
            chain
        };
        let mut pq = PqState::default();
        pq.epoch = 7;
        pq.recv = (1..=7).map(|e| chain(e, 1)).collect();
        pq.prune();
        assert_eq!(pq.recv.len(), PQ_MAX_RECV_EPOCHS);
        assert_eq!(
            pq.recv.iter().map(|c| c.epoch).collect::<Vec<_>>(),
            [3, 4, 5, 6, 7]
        );
        // Rule 1: newer chains that together advanced 64 drop an older one.
        let mut pq = PqState::default();
        pq.epoch = 3;
        pq.recv = vec![chain(1, 10), chain(2, 40), chain(3, 24)];
        pq.prune();
        assert_eq!(pq.recv.iter().map(|c| c.epoch).collect::<Vec<_>>(), [2, 3]);
    }

    #[test]
    fn lopsided_chat_never_writes_more_than_five_chains() {
        // A writes a whole epoch, B writes once per epoch (its answer). A's
        // receiving chains each advance by one, so only the count rule keeps
        // them to five; every state is reloaded from disk after every step.
        let mut a = Device::new();
        let mut b = Device::new();
        pair_devices(&mut a, &mut b, CHAT_X);
        for round in 1..=8u32 {
            loop {
                let blob = a.send(CHAT_X, "a");
                b.recv(CHAT_X, &blob).unwrap();
                a.reopen();
                b.reopen();
                assert!(a.state(CHAT_X).pq().unwrap().recv.len() <= PQ_MAX_RECV_EPOCHS);
                if b.state(CHAT_X).pq().unwrap().epoch == round + 1 {
                    break;
                }
            }
            let answer = b.send(CHAT_X, "b");
            a.recv(CHAT_X, &answer).unwrap();
            a.reopen();
            b.reopen();
            let on_a = a.state(CHAT_X);
            assert_eq!(on_a.pq().unwrap().epoch, round + 1);
            assert!(on_a.pq().unwrap().recv.len() <= PQ_MAX_RECV_EPOCHS);
            assert!(b.state(CHAT_X).pq().unwrap().recv.len() <= PQ_MAX_RECV_EPOCHS);
        }
        assert_eq!(a.state(CHAT_X).pq().unwrap().recv.len(), PQ_MAX_RECV_EPOCHS);
    }

    /// With a re-key every 10 to 12 messages five epochs can pass inside the
    /// 64-counter window, so the five-epoch rule (§8.5 rule 2) could in
    /// principle refuse a late message the window would still take. It never
    /// is the first limit: every epoch change needs a message each way, each
    /// of which moves Olm to a new chain, and Olm keeps five. A message held
    /// back while the two talk (1, 2, 3 or 6 in a row each, at the real
    /// thresholds) opens until Olm itself has dropped its chain, and at that
    /// moment the layer still holds the epoch.
    #[test]
    fn a_late_message_is_lost_to_olms_five_chains_before_the_five_epoch_rule() {
        for burst in [1usize, 2, 3, 6] {
            let mut lost_at = None;
            for later in 1..=140usize {
                let (mut a, mut b) = born_pair(CHAT_X);
                for _ in 0..7 {
                    exchange(&mut b, &mut a, "before");
                    exchange(&mut a, &mut b, "before");
                }
                let held_epoch = epoch(&a);
                let held = send(&mut a, "held");
                for i in 0..later {
                    let (from, to) = if (i / burst).is_multiple_of(2) {
                        (&mut b, &mut a)
                    } else {
                        (&mut a, &mut b)
                    };
                    exchange(from, to, "later");
                }
                let epoch_kept = pq(&b).recv.iter().any(|c| c.epoch == held_epoch);
                if recv(&mut b, &held).is_err() {
                    assert!(
                        epoch_kept,
                        "{burst} in a row, {later} later: the layer dropped the epoch first"
                    );
                    lost_at = Some((later, epoch(&b) - held_epoch));
                    break;
                }
            }
            let (later, epochs) = lost_at.expect("Olm drops the chain within 140 messages");
            assert!(epochs < PQ_MAX_RECV_EPOCHS as u32, "{burst} in a row");
            println!("late message, {burst} in a row each: lost after {later} later messages, {epochs} re-keys on");
        }
    }
}

mod restore {
    use super::*;
    use crate::formats::decode_text;
    use std::fs;

    #[test]
    fn a_rolled_back_sender_never_repeats_a_key_and_nonce_pair() {
        let mut a = Device::new();
        let mut b = Device::new();
        pair_devices(&mut a, &mut b, CHAT_X);
        let saved = a.state_bytes(CHAT_X);
        let first = decode_text(&a.send(CHAT_X, "same text")).unwrap();
        fs::write(a.state_file(CHAT_X), &saved).unwrap();
        a.reopen();
        let second = decode_text(&a.send(CHAT_X, "same text")).unwrap();
        let (one, two) = (slot_of(&first), slot_of(&second));
        assert_eq!((one.epoch, one.n), (two.epoch, two.n), "the same outer key");
        assert_ne!(one.nonce, two.nonce, "never the same nonce");
        assert_ne!(first[39..], second[39..]);
        // The receiver opens one and refuses the other at the outer window.
        let encode = crate::formats::encode_text;
        assert!(b.recv(CHAT_X, &encode(&first)).is_ok());
        assert_eq!(b.recv(CHAT_X, &encode(&second)), Err(CoreError::Replay));
    }

    #[test]
    fn every_message_draws_a_fresh_nonce() {
        let (mut a, mut b) = born_pair(CHAT_X);
        let mut nonces = std::collections::BTreeSet::new();
        for _ in 0..100 {
            let blob = exchange(&mut a, &mut b, "x");
            assert!(nonces.insert(slot_of(&blob).nonce));
        }
    }
}

mod copy {
    use super::*;
    use crate::state::serialize_exact;

    #[test]
    fn working_copy_is_field_by_field_and_leaves_state_untouched_on_error() {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        exchange(&mut a, &mut b, "offer");
        send(&mut b, "skipped");
        exchange(&mut b, &mut a, "answer, skipping one");
        for state in [&a, &b] {
            let original = state.pq().unwrap();
            let copy = original.try_clone_zeroizing().unwrap();
            assert_eq!(
                serialize_exact(&copy).unwrap().to_vec(),
                serialize_exact(original).unwrap().to_vec(),
                "the copy equals the original"
            );
            for bytes in [&copy.th, &copy.bind, &copy.pairing_seed]
                .into_iter()
                .flatten()
            {
                assert_eq!(bytes.capacity(), bytes.len(), "exactly sized");
            }
            if let Some(answer) = &copy.answer {
                assert_eq!(answer.ct.capacity(), answer.ct.len());
            }
            // Key lists are reserved at their largest size, so they never
            // grow (and free a buffer holding keys) later.
            assert_eq!(copy.recv.capacity(), crate::pq::PQ_MAX_RECV_EPOCHS + 1);
            for chain in &copy.recv {
                assert_eq!(chain.skipped.capacity(), crate::pq::PQ_WINDOW as usize);
            }
        }
        assert!(!pq(&a).recv.last().unwrap().skipped.is_empty());
        // A receive that fails late (after the outer layer and Olm) leaves the
        // state exactly as it was.
        let before = body(&a);
        let mut sender = copy_state(&b);
        let forged = send_tweaked(&mut sender, "late failure", &|header, _| {
            header.chat_id = CHAT_Y.into();
        });
        assert_eq!(recv(&mut a, &forged), Err(CoreError::WrongChat));
        assert_eq!(body(&a), before);
    }
}

mod compat {
    use super::*;
    use crate::api::pq::{status_of, PqChatState};
    use crate::formats::decode_text;

    #[test]
    fn new_accepter_with_an_old_invitation_pairs_classically() {
        let (mut old_a, text) =
            as_old(|| crate::pairing::create_classical_invitation_with(CHAT_X, [3; 32]).unwrap());
        let invitation =
            crate::pairing::verify_invitation(CHAT_X, &decode_text(&text).unwrap()).unwrap();
        let (mut b, acceptance_text) =
            crate::pairing::accept_invitation(CHAT_X, &invitation).unwrap();
        assert_eq!(decode_text(&acceptance_text).unwrap()[5], 0x02);
        let acceptance =
            crate::pairing::verify_acceptance(CHAT_X, &decode_text(&acceptance_text).unwrap())
                .unwrap();
        crate::pairing::complete_handshake(&mut old_a, &acceptance).unwrap();
        assert!(!pq(&b).born);
        assert_eq!(status_of(pq(&b)).state, PqChatState::PartnerNotReady);
        // The new accepter flags its counters; the old inviter's window takes
        // them as larger counters and reads the message.
        let from_b = send(&mut b, "from the new app");
        assert!(flagged_for(&old_a, &from_b));
        assert_eq!(
            legacy_receive(&mut old_a, &from_b).as_deref(),
            Ok("from the new app")
        );
        let from_a = as_old(|| send(&mut old_a, "from the old app"));
        assert_eq!(recv(&mut b, &from_a).as_deref(), Ok("from the old app"));
        assert_eq!(status_of(pq(&b)).state, PqChatState::PartnerNotReady);
    }

    #[test]
    fn classical_chat_with_an_old_partner_keeps_working() {
        // A runs the layer, B is the 1.1.7 build (sends without the flag,
        // reads with the 1.1.7 receive path, which refuses inner version 3).
        let (mut a, mut old_b) = classical_pair(CHAT_X);
        let mut held = Vec::new();
        for i in 0..40 {
            let from_a = send(&mut a, &format!("a{i}"));
            assert_eq!(kind(&from_a), 0x03);
            if i % 5 == 0 {
                held.push((from_a, format!("a{i}")));
            } else {
                assert_eq!(legacy_receive(&mut old_b, &from_a), Ok(format!("a{i}")));
            }
            let from_b = as_old(|| send(&mut old_b, &format!("b{i}")));
            assert_eq!(recv(&mut a, &from_b), Ok(format!("b{i}")));
            assert!(!pq(&a).peer_capable);
            assert_eq!(status_of(pq(&a)).state, PqChatState::PartnerNotReady);
        }
        // Out of order, still inside the windows (Olm keeps the newest five
        // receiving chains, so the last held message is the one to try).
        let (blob, text) = held.last().unwrap();
        assert_eq!(
            legacy_receive(&mut old_b, blob).as_deref(),
            Ok(text.as_str())
        );
        assert!(
            pq(&a).offer.is_none(),
            "no offer is ever made to an old app"
        );
    }
}

/// Measurements for the receipt: run with
/// `cargo test --release --locked pq::tests::measure -- --ignored --nocapture`.
mod measure {
    use std::time::Instant;

    use super::*;
    use crate::formats::{decode_text, encode_text};
    use crate::pq::{kem_decaps, kem_ek, kem_encaps};

    fn median_micros(runs: usize, mut f: impl FnMut()) -> f64 {
        let mut times: Vec<f64> = (0..runs)
            .map(|_| {
                let start = Instant::now();
                f();
                start.elapsed().as_secs_f64() * 1e6
            })
            .collect();
        times.sort_by(f64::total_cmp);
        times[runs / 2]
    }

    fn size(label: &str, blob: &[u8]) {
        let text = encode_text(blob);
        println!(
            "size {label}: {} bytes, {} characters as Fuzz/ text",
            blob.len(),
            text.len()
        );
    }

    #[test]
    #[ignore = "measurement, run on --release"]
    fn sizes_and_timings() {
        let seed = crate::pq::new_seed().unwrap();
        let ek = kem_ek(&seed).unwrap();
        let (ct, _) = kem_encaps(&ek).unwrap();
        println!(
            "keygen (seed -> ek): {:.1} us",
            median_micros(200, || {
                kem_ek(&seed).unwrap();
            })
        );
        println!(
            "encaps (validate + encapsulate): {:.1} us",
            median_micros(200, || {
                kem_encaps(&ek).unwrap();
            })
        );
        println!(
            "decaps (keygen from seed + decapsulate): {:.1} us",
            median_micros(200, || {
                kem_decaps(&seed, &ct).unwrap();
            })
        );

        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut b, &mut a, "warm up");
        let protected_send = median_micros(200, || {
            let blob = send(&mut a, "hello");
            recv(&mut b, &blob).unwrap();
        });
        println!("protected message, encrypt + decrypt (in memory): {protected_send:.1} us");
        let (mut c, mut d) = as_old(|| classical_pair(CHAT_Y));
        let classical = median_micros(200, || {
            let blob = as_old(|| send(&mut c, "hello"));
            recv(&mut d, &blob).unwrap();
        });
        println!("classical message, encrypt + decrypt (in memory): {classical:.1} us");

        // Sizes, the 5-byte text "hello" B->A unless named.
        let (mut a, invitation) = crate::pairing::create_invitation(CHAT_X).unwrap();
        size("invitation 0x08", &decode_text(&invitation).unwrap());
        let mut b = connect(&mut a, &invitation, CHAT_X);
        size(
            "acceptance 0x09 (real pre-key message)",
            b.last_acceptance.as_ref().unwrap(),
        );
        size(
            "protected message, B->A first (pre-key)",
            &exchange(&mut b, &mut a, "hello"),
        );
        size(
            "protected message, A->B (reveal)",
            &exchange(&mut a, &mut b, "hello"),
        );
        size(
            "protected message, B->A",
            &exchange(&mut b, &mut a, "hello"),
        );
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        size(
            "protected message carrying a re-key offer (A->B)",
            &exchange(&mut a, &mut b, "hello"),
        );
        size(
            "protected message carrying an answer (B->A)",
            &exchange(&mut b, &mut a, "hello"),
        );
        let setup = crate::files::ChatFileSetup::random().unwrap();
        let (_, header) = crate::files::wrap_file_key(&mut b, "report.pdf", &setup).unwrap();
        size(
            "protected file header 0x0A, B->A (answer pending: ciphertext attached)",
            &header.encode().unwrap(),
        );
        exchange(&mut a, &mut b, "a in the new epoch");
        let (_, header) = crate::files::wrap_file_key(&mut b, "report.pdf", &setup).unwrap();
        size(
            "protected file header 0x0A, B->A (no ciphertext)",
            &header.encode().unwrap(),
        );
        let (mut c, mut d) = classical_pair(CHAT_Y);
        size(
            "classical message, flagged, inner version 2 (A->B)",
            &exchange(&mut c, &mut d, "hello"),
        );
        size(
            "classical message carrying the upgrade offer (B->A)",
            &exchange(&mut d, &mut c, "hello"),
        );
        size(
            "protected message carrying the upgrade answer (A->B)",
            &exchange(&mut c, &mut d, "hello"),
        );
        let state_len = body(&a).len();
        println!("state body, A after one re-key: {state_len} bytes");
    }

    /// Bytes and `Fuzz/` characters of `total` 5-byte messages, each side
    /// writing `burst` in a row; `rekey = false` holds both counters at zero
    /// so no re-key ever runs. Returns `(bytes, characters, epochs, messages
    /// carrying an offer, messages carrying an answer's ciphertext)`.
    fn conversation(total: usize, burst: usize, rekey: bool) -> (usize, usize, u32, usize, usize) {
        let (mut a, mut b) = born_pair(CHAT_X);
        // Past the pre-key and reveal messages, which are longer by themselves.
        exchange(&mut b, &mut a, "hello");
        exchange(&mut a, &mut b, "hello");
        exchange(&mut b, &mut a, "hello");
        a.pq_mut().unwrap().since_epoch = 0;
        b.pq_mut().unwrap().since_epoch = 0;
        let first_epoch = epoch(&a);
        let (mut bytes, mut characters, mut offers, mut answers) = (0, 0, 0, 0);
        for i in 0..total {
            let (from, to) = if (i / burst).is_multiple_of(2) {
                (&mut a, &mut b)
            } else {
                (&mut b, &mut a)
            };
            if !rekey {
                from.pq_mut().unwrap().since_epoch = 0;
            }
            let blob = exchange(from, to, "hello");
            bytes += blob.len();
            characters += encode_text(&blob).len();
            offers += usize::from(carries_offer(&blob));
            answers += usize::from(has_kem_ct(&blob));
        }
        (bytes, characters, epoch(&a) - first_epoch, offers, answers)
    }

    /// The price of the re-key thresholds (§8.1), per 100 messages, for
    /// three ways of talking. Sizes are exact: nothing here is random in
    /// length.
    #[test]
    fn rekey_cost_per_100_messages() {
        for burst in [1usize, 3, 8] {
            let (plain_bytes, plain_characters, none, _, _) = conversation(100, burst, false);
            assert_eq!(none, 0);
            let (bytes, characters, epochs, offers, answers) = conversation(100, burst, true);
            println!(
                "re-key cost, {burst} in a row each: {epochs} re-keys in 100 messages, \
                 {offers} carry an offer, {answers} an answer; {} bytes more ({} per \
                 message on average), {} characters more as Fuzz/ text; without re-keys \
                 {plain_bytes} bytes, {plain_characters} characters",
                bytes - plain_bytes,
                (bytes - plain_bytes) / 100,
                characters - plain_characters,
            );
            // Every re-key costs one key (1184 bytes) and at least one
            // ciphertext (1088 bytes), and no more than the resend rules allow.
            assert!(epochs >= 1);
            let extra = bytes - plain_bytes;
            assert!(extra >= epochs as usize * (1184 + 1088));
            assert!(extra <= (offers * 1184 + answers * 1088) + 100 * 64);
        }
    }
}

/// Security analysis round 1: keys left in freed heap memory. Every block
/// freed during the step is copied before the allocator gets it back
/// ([`crate::alloc_spy`]) and searched for the secrets.
mod memory {
    use super::*;
    use crate::alloc_spy::{found_in, freed_during};
    use crate::state::ChatState;
    use crate::store::test_support::temp_dir;
    use crate::store::OpenStore;
    use zeroize::Zeroizing;

    #[test]
    fn loading_a_state_leaves_no_seed_or_chain_key_in_freed_memory() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "warm up");
        // A pending invitation (its pairing seed) and an outstanding offer.
        let (pending, _) = crate::pairing::create_invitation(CHAT_Y).unwrap();
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        let _ = send(&mut a, "offer");
        for _ in 0..40 {
            let _ = send(&mut b, "skipped by a");
        }
        let last = send(&mut b, "opened");
        recv(&mut a, &last).unwrap();
        let mut secrets: Vec<Vec<u8>> = Vec::new();
        secrets.push(pq(&pending).pairing_seed.clone().unwrap());
        secrets.push(pq(&a).offer.as_ref().unwrap().seed.clone());
        for chain in &pq(&a).recv {
            secrets.push(chain.ck.to_vec());
            secrets.extend(chain.skipped.iter().map(|(_, mk)| mk.to_vec()));
        }
        assert!(secrets.len() > 30);
        let bodies = [body(&pending), body(&a)];
        let (_, freed) = freed_during(|| {
            for json in &bodies {
                let state: ChatState = serde_json::from_slice(json).unwrap();
                drop(state);
            }
        });
        let secrets: Vec<&[u8]> = secrets.iter().map(Vec::as_slice).collect();
        assert_eq!(found_in(&freed, &secrets), 0, "of {}", secrets.len());
    }

    #[test]
    fn receiving_leaves_no_used_outer_key_in_freed_memory() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "warm up");
        exchange(&mut b, &mut a, "warm up");
        let mut kept: Vec<Vec<u8>> = Vec::new();
        let mut freed = Vec::new();
        // Gaps, out-of-order opens and two re-keys, recording every receive.
        for round in 0..6 {
            let held: Vec<Vec<u8>> = (0..40).map(|_| send(&mut b, "held")).collect();
            let newest = send(&mut b, "newest");
            let (result, bytes) = freed_during(|| recv(&mut a, &newest));
            result.unwrap();
            freed.extend(bytes);
            for chain in &pq(&a).recv {
                kept.push(chain.ck.to_vec());
                kept.extend(chain.skipped.iter().map(|(_, mk)| mk.to_vec()));
            }
            for blob in held.iter().step_by(3) {
                let (_, bytes) = freed_during(|| recv(&mut a, blob));
                freed.extend(bytes);
            }
            if round % 2 == 1 {
                rekey(&mut a, &mut b);
            }
        }
        let secrets: Vec<&[u8]> = kept.iter().map(Vec::as_slice).collect();
        assert_eq!(found_in(&freed, &secrets), 0, "of {}", secrets.len());
    }

    #[test]
    fn a_growing_and_closing_cache_leaves_no_history_key_in_freed_memory() {
        let dir = temp_dir();
        let key = [0x31; 32];
        let ids: Vec<String> = (0..40)
            .map(|i| format!("00000000-0000-4000-8000-{i:012x}"))
            .collect();
        let mut history_keys = Vec::new();
        {
            let mut store = OpenStore::open(&dir, Zeroizing::new(key)).unwrap();
            for id in &ids {
                let state = crate::store::test_support::fresh_state(id);
                history_keys.push(state.history_key.to_vec());
                store.put_state(state).unwrap();
            }
        }
        let (_, freed) = freed_during(|| {
            let mut store = OpenStore::open(&dir, Zeroizing::new(key)).unwrap();
            for id in &ids {
                store.with_state(id, |_| ()).unwrap();
            }
            drop(store);
        });
        let secrets: Vec<&[u8]> = history_keys.iter().map(Vec::as_slice).collect();
        assert_eq!(found_in(&freed, &secrets), 0);
        let _ = std::fs::remove_dir_all(dir);
    }
}

/// Security analysis round 1: a device whose state file is put back to
/// before its own re-key offer draws a new seed for the same epoch; the
/// partner, which answered the first offer, used to ignore the new one, so
/// the partner's messages never opened again and re-keying stopped.
mod rollback {
    use super::*;
    use crate::state::ChatState;

    /// `rounds` of A→B then B→A; returns how many of each direction opened.
    fn talk(a: &mut ChatState, b: &mut ChatState, rounds: usize) -> (usize, usize) {
        let (mut to_b, mut to_a) = (0, 0);
        for _ in 0..rounds {
            let blob = send(a, "a");
            to_b += usize::from(recv(b, &blob).is_ok());
            let blob = send(b, "b");
            to_a += usize::from(recv(a, &blob).is_ok());
        }
        (to_b, to_a)
    }

    #[test]
    fn an_offerer_put_back_before_its_offer_is_answered_again() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "a1");
        exchange(&mut b, &mut a, "b1");
        exchange(&mut a, &mut b, "a2");
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        let snapshot = copy_state(&a);
        let offer = send(&mut a, "offer, then A's file is put back");
        assert!(carries_offer(&offer));
        recv(&mut b, &offer).unwrap();
        assert_eq!(epoch(&b), 2);
        let mut a = snapshot;
        let (to_b, to_a) = talk(&mut a, &mut b, 40);
        assert!(to_b >= 38, "A to B: {to_b} of 40");
        assert!(to_a >= 30, "B to A recovers: {to_a} of 40");
        assert!(epoch(&a) >= 2 && epoch(&a) == epoch(&b));
        assert_eq!(pq(&a).th, pq(&b).th);
        // Re-keying goes on.
        let before = epoch(&a);
        rekey(&mut a, &mut b);
        assert_eq!(epoch(&a), before + 1);
    }

    #[test]
    fn an_upgrade_offerer_put_back_is_answered_again_with_a_new_number() {
        // A's Olm sending chain exists before the copy (Olm itself cannot
        // survive a rollback across a new ratchet key of its own).
        let (mut a, mut b) = classical_pair(CHAT_X);
        exchange(&mut a, &mut b, "m0");
        a.pq_mut().unwrap().peer_capable = true; // as if B's flag arrived
        let snapshot = copy_state(&a);
        let offer = send(&mut a, "m2: A's upgrade offer");
        recv(&mut b, &offer).unwrap();
        assert_eq!(epoch(&b), 1);
        let first_bind = pq(&b).bind.clone();
        b.pq_mut().unwrap().verified_pq = true;
        let mut a = snapshot;
        let (_, to_a) = talk(&mut a, &mut b, 20);
        assert!(to_a >= 15, "B to A recovers: {to_a} of 20");
        // Twenty rounds run past the re-key thresholds; the number both
        // show stays the one of epoch 1.
        assert!(epoch(&a) >= 1 && epoch(&a) == epoch(&b));
        assert_eq!(pq(&a).bind, pq(&b).bind, "both show the same number");
        assert_ne!(pq(&b).bind, first_bind);
        assert!(
            !pq(&b).verified_pq,
            "a check of the old number is withdrawn"
        );
    }

    #[test]
    fn a_repeated_offer_with_the_same_key_changes_nothing() {
        let (mut a, mut b) = born_pair(CHAT_X);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        let offer = exchange(&mut a, &mut b, "offer");
        let th = pq(&b).th.clone();
        for _ in 0..8 {
            let again = exchange(&mut a, &mut b, "maybe the offer again");
            assert!(!carries_offer(&again) || pq(&b).th == th);
        }
        assert!(carries_offer(&offer));
        assert_eq!(pq(&b).th, th);
        exchange(&mut b, &mut a, "answer");
        assert_eq!(pq(&a).th, th);
    }
}

/// Security analysis round 1: more than 2000 of one side's messages lost in
/// an epoch while an offer or an answer was out stopped that direction for
/// good (the outer index could not jump that far, so the stuck side never
/// read the offer or answer that would have moved both on). Olm alone heals
/// after one reply; the outer layer now does too.
mod gap {
    use super::*;
    use crate::state::ChatState;

    /// `rounds` of `from`→`to`, each followed by a reply; how many opened.
    fn opened(from: &mut ChatState, to: &mut ChatState, rounds: usize) -> usize {
        let mut count = 0;
        for _ in 0..rounds {
            let blob = send(from, "after the gap");
            count += usize::from(recv(to, &blob).is_ok());
            let reply = send(to, "reply");
            let _ = recv(from, &reply);
        }
        count
    }

    #[test]
    fn an_inviter_with_its_offer_out_recovers_from_a_long_gap() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "hi");
        exchange(&mut b, &mut a, "hi");
        exchange(&mut a, &mut b, "x");
        for _ in 0..2100 {
            let _ = send(&mut a, "lost");
        }
        assert!(pq(&a).offer.is_some(), "A's offer is out");
        let count = opened(&mut a, &mut b, 40);
        assert!(count >= 38, "{count} of 40 opened");
        assert!(epoch(&a) >= 2 && epoch(&a) == epoch(&b));
    }

    /// Olm itself only gets past more than 2000 lost messages of one of its
    /// chains once the sender has a new Olm chain, which needs the partner to
    /// have read something newer from it first: here a delayed epoch 1
    /// message. The outer index of epoch 2 runs on across Olm chains, and was
    /// then the only thing still refusing.
    #[test]
    fn an_answerer_with_its_answer_pending_recovers_from_a_long_gap() {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "warm up");
        exchange(&mut b, &mut a, "warm up");
        exchange(&mut a, &mut b, "warm up");
        let held = send(&mut b, "epoch 1, delayed");
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        exchange(&mut a, &mut b, "offer");
        assert_eq!((epoch(&a), epoch(&b)), (1, 2));
        for _ in 0..2100 {
            let _ = send(&mut b, "lost");
        }
        assert!(pq(&b).answer.is_some(), "B's answer is pending");
        assert_eq!(recv(&mut a, &held).as_deref(), Ok("epoch 1, delayed"));
        exchange(&mut a, &mut b, "A's new Olm chain");
        let count = opened(&mut b, &mut a, 40);
        assert!(count >= 38, "{count} of 40 opened");
        assert!(epoch(&a) >= 2 && epoch(&a) == epoch(&b));
    }
}

/// Security analysis round 2: the repair for an offerer whose state was put
/// back (an offer for the answered epoch with another key is answered again)
/// let a late message with an earlier key undo a later answer, and stayed
/// open for the whole epoch, so a copy of the offerer's old state could take
/// the epoch over at any time. Now every derivation the answerer made waits
/// until the offerer's first message on the epoch shows which key it holds;
/// from then on no offer for that epoch is honoured.
mod reanswer {
    use super::*;
    use crate::messages;
    use crate::state::ChatState;

    /// `rounds` of A→B then B→A; returns how many of each direction opened.
    fn talk(a: &mut ChatState, b: &mut ChatState, rounds: usize) -> (usize, usize) {
        let (mut to_b, mut to_a) = (0, 0);
        for _ in 0..rounds {
            let blob = send(a, "a");
            to_b += usize::from(recv(b, &blob).is_ok());
            let blob = send(b, "b");
            to_a += usize::from(recv(a, &blob).is_ok());
        }
        (to_b, to_a)
    }

    /// Every message of `rounds` round trips opened, but for at most one
    /// each way: a sender whose file was put back (or a copy of it) used
    /// one counter the other one meets again, which is a replay (§4.6), and
    /// the answer to it is written before the next message settles the key.
    fn assert_talks(a: &mut ChatState, b: &mut ChatState, rounds: usize) {
        let (to_b, to_a) = talk(a, b, rounds);
        assert!(
            to_b + 1 >= rounds && to_a + 1 >= rounds,
            "A to B {to_b}, B to A {to_a} of {rounds}"
        );
        let (to_b, to_a) = talk(a, b, 10);
        assert_eq!((to_b, to_a), (10, 10));
    }

    /// A warmed-up protected pair whose inviter offers on its next message.
    fn about_to_offer() -> (ChatState, ChatState) {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "a1");
        exchange(&mut b, &mut a, "b1");
        exchange(&mut a, &mut b, "a2");
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        (a, b)
    }

    fn sends(from: &mut ChatState, label: &str, count: usize) -> Vec<Vec<u8>> {
        (0..count)
            .map(|i| send(from, &format!("{label} {i}")))
            .collect()
    }

    #[test]
    fn a_late_message_with_the_lost_key_does_not_undo_the_second_answer() {
        let (mut a, mut b) = about_to_offer();
        let snapshot = copy_state(&a);
        // Before the restore A writes nine messages; 0, 4 and 8 carry key 1.
        let old = sends(&mut a, "old", 9);
        assert!(carries_offer(&old[0]) && carries_offer(&old[4]) && carries_offer(&old[8]));
        recv(&mut b, &old[0]).unwrap();
        assert_eq!(epoch(&b), 2);
        // A's file is put back; its fifth new message carries key 2.
        let mut a = snapshot;
        let new = sends(&mut a, "new", 5);
        assert_eq!(recv(&mut b, &new[0]), Err(CoreError::Replay));
        recv(&mut b, &new[4]).unwrap(); // B answers again, for key 2
        let reply = send(&mut b, "answer 2");
        recv(&mut a, &reply).unwrap(); // A installs epoch 2 from answer 2
        assert_eq!(pq(&a).th, pq(&b).th);
        // The ninth message from before the restore arrives late (or is
        // replayed by someone on the channel): authentic and unopened.
        assert_eq!(recv(&mut b, &old[8]).as_deref(), Ok("old 8"));
        // B's state survives a restart in between.
        let mut b = copy_state(&b);
        assert_talks(&mut a, &mut b, 150);
        assert_eq!(pq(&a).th, pq(&b).th);
        assert!(epoch(&a) > 2, "re-keying goes on");
    }

    #[test]
    fn a_late_lost_key_the_answerer_never_saw_does_not_undo_the_answer() {
        let (mut a, mut b) = about_to_offer();
        let snapshot = copy_state(&a);
        let old = sends(&mut a, "old", 9);
        // B opens nothing before the restore.
        let mut a = snapshot;
        let new = sends(&mut a, "new", 1);
        recv(&mut b, &new[0]).unwrap(); // B's first answer is for key 2
        let reply = send(&mut b, "answer 2");
        recv(&mut a, &reply).unwrap();
        assert_eq!(pq(&a).th, pq(&b).th);
        assert_eq!(recv(&mut b, &old[8]).as_deref(), Ok("old 8"));
        assert_talks(&mut a, &mut b, 150);
        assert_eq!(pq(&a).th, pq(&b).th);
    }

    /// The live key answered and the answer sent, then the lost key: an
    /// offer naming the live key again brings its derivation back as it
    /// stood, with no new encapsulation.
    #[test]
    fn a_sent_answer_comes_back_unchanged_when_its_key_is_offered_again() {
        let (mut a, mut b) = about_to_offer();
        let snapshot = copy_state(&a);
        let old = sends(&mut a, "old", 9);
        let mut a = snapshot;
        let new = sends(&mut a, "new", 9);
        recv(&mut b, &new[0]).unwrap();
        let th_live = pq(&b).th.clone();
        let answer = send(&mut b, "the answer for key 2, still on its way");
        recv(&mut b, &old[4]).unwrap();
        assert_ne!(pq(&b).th, th_live);
        recv(&mut b, &new[8]).unwrap();
        assert_eq!(pq(&b).th, th_live);
        recv(&mut a, &answer).unwrap();
        assert_talks(&mut a, &mut b, 100);
        assert_eq!(pq(&a).th, pq(&b).th);
    }

    #[test]
    fn a_late_lost_key_while_the_restored_offerer_still_offers_converges() {
        let (mut a, mut b) = about_to_offer();
        let snapshot = copy_state(&a);
        let old = sends(&mut a, "old", 9);
        let mut a = snapshot;
        let new = sends(&mut a, "new", 9);
        recv(&mut b, &new[0]).unwrap(); // the live key 2 is answered first
        let th_live = pq(&b).th.clone();
        // Before B wrote anything a late message with the lost key 1
        // arrives: B follows it for now. The answer for key 2 never left B,
        // so nobody holds its derivation and it is not kept.
        recv(&mut b, &old[4]).unwrap();
        assert_ne!(pq(&b).th, th_live);
        let th_lost = pq(&b).th.clone();
        let lost = send(&mut b, "under the key nobody holds");
        assert!(recv(&mut a, &lost).is_err());
        // A's offer repeated: answered anew, and the derivation whose
        // answer did go out waits aside.
        recv(&mut b, &new[8]).unwrap();
        assert_ne!(pq(&b).th, th_lost);
        assert_eq!(pq(&b).answered.as_ref().unwrap().aside.len(), 1);
        assert_talks(&mut a, &mut b, 100);
        assert_eq!(pq(&a).th, pq(&b).th);
    }

    /// Someone holds a copy of A's state from before A's offer. Once A has
    /// been heard on the new epoch, an offer from that copy is not answered:
    /// the copy stays locked out (PQ_LAYER.md §8.4).
    #[test]
    fn an_old_copy_of_the_offerer_cannot_take_a_confirmed_epoch_over() {
        let (mut a, mut b) = about_to_offer();
        let mut thief = copy_state(&a);
        let offer = exchange(&mut a, &mut b, "offer");
        assert!(carries_offer(&offer));
        let answer = exchange(&mut b, &mut a, "answer");
        assert!(has_kem_ct(&answer));
        // A confirms; a few more round trips.
        for _ in 0..3 {
            exchange(&mut a, &mut b, "epoch 2, from A");
            exchange(&mut b, &mut a, "epoch 2, from B");
        }
        assert!(pq(&b).answer.is_none());
        let th = pq(&b).th.clone();
        // The copy writes until one message carries its own offer for epoch 2
        // on an index A never used.
        let mut injected = None;
        for _ in 0..12 {
            let blob = send(&mut thief, "from the copy");
            if carries_offer(&blob) {
                injected = Some(blob);
            }
        }
        // Authentic under the old chains, so the text opens; the offer in it
        // changes nothing.
        assert_eq!(
            recv(&mut b, &injected.unwrap()).as_deref(),
            Ok("from the copy")
        );
        assert_eq!(pq(&b).th, th);
        let mut followed = 0;
        for i in 0..20 {
            let blob = send(&mut b, &format!("secret {i}"));
            assert!(!has_kem_ct(&blob));
            followed += usize::from(messages::spy_outer(&mut thief, &blob));
            assert!(recv(&mut a, &blob).is_ok());
        }
        assert_eq!(followed, 0, "the copy opens no outer layer");
        assert_talks(&mut a, &mut b, 50);
    }

    /// The same copy, injecting before A was heard on the new epoch: B
    /// follows it only until A's first message on the epoch arrives, which
    /// opens with the derivation B kept for A's key.
    #[test]
    fn an_old_copy_that_injects_before_the_confirmation_is_out_once_the_offerer_is_heard() {
        let (mut a, mut b) = about_to_offer();
        let mut thief = copy_state(&a);
        exchange(&mut a, &mut b, "offer");
        exchange(&mut b, &mut a, "answer"); // A installed; B has not heard it yet
        let th_honest = pq(&a).th.clone();
        let mut injected = None;
        for _ in 0..5 {
            let blob = send(&mut thief, "from the copy");
            if carries_offer(&blob) {
                injected = Some(blob);
            }
        }
        recv(&mut b, &injected.unwrap()).unwrap();
        assert_ne!(pq(&b).th, th_honest, "B follows the newest key for now");
        let leaked = send(&mut b, "while B follows the copy");
        assert!(messages::spy_outer(&mut thief, &leaked));
        assert!(recv(&mut a, &leaked).is_err());
        // A's first message on epoch 2 settles it.
        exchange(&mut a, &mut b, "A, on epoch 2");
        assert_eq!(pq(&b).th, th_honest);
        assert!(pq(&b).answered.is_none() && pq(&b).answer.is_none());
        let mut followed = 0;
        for i in 0..20 {
            let blob = send(&mut b, &format!("secret {i}"));
            followed += usize::from(messages::spy_outer(&mut thief, &blob));
            assert!(recv(&mut a, &blob).is_ok());
        }
        assert_eq!(followed, 0);
        assert_talks(&mut a, &mut b, 50);
    }

    /// The honest offerer that never got an answer it can open asks again
    /// with its own key, and B comes back to the derivation kept for it.
    #[test]
    fn an_old_copy_that_injects_before_the_offerer_installed_is_out_after_the_next_offer() {
        let (mut a, mut b) = about_to_offer();
        let mut thief = copy_state(&a);
        exchange(&mut a, &mut b, "offer");
        let mut injected = None;
        for _ in 0..5 {
            let blob = send(&mut thief, "from the copy");
            if carries_offer(&blob) {
                injected = Some(blob);
            }
        }
        recv(&mut b, &injected.unwrap()).unwrap();
        let th_copy = pq(&b).th.clone();
        let unreadable = send(&mut b, "answer for the copy's key");
        assert!(recv(&mut a, &unreadable).is_err());
        let mut again = None;
        for _ in 0..8 {
            let blob = send(&mut a, "A goes on");
            if carries_offer(&blob) {
                again = Some(blob);
            }
        }
        recv(&mut b, &again.unwrap()).unwrap();
        assert_ne!(pq(&b).th, th_copy);
        assert_talks(&mut a, &mut b, 50);
        assert_eq!(pq(&a).th, pq(&b).th);
        let after = send(&mut b, "after");
        assert!(!messages::spy_outer(&mut thief, &after));
    }

    /// Four keys whose answers B sent are kept; a fifth is not answered
    /// (PQ_LAYER.md §8.2, §19 limit 16).
    #[test]
    fn no_more_than_four_sent_answers_are_kept_for_one_epoch() {
        let (a, mut b) = about_to_offer();
        // Five lives of A from the same file; life i offers on message 4·i.
        let mut lives: Vec<ChatState> = (0..5).map(|_| copy_state(&a)).collect();
        let mut seen = Vec::new();
        for (i, life) in lives.iter_mut().enumerate() {
            let blobs = sends(life, "life", 4 * i + 1);
            let offer = blobs.last().unwrap();
            assert!(carries_offer(offer));
            recv(&mut b, offer).unwrap();
            let th = pq(&b).th.clone();
            if i < 4 {
                assert!(!seen.contains(&th), "key {i} is answered");
                // The answer goes out: this derivation may now be held.
                assert!(has_kem_ct(&send(&mut b, "answer")));
            } else {
                assert_eq!(Some(&th), seen.last(), "a fifth key is not answered");
            }
            seen.push(th);
        }
        assert_eq!(pq(&b).answered.as_ref().unwrap().aside.len(), 3);
        // The fourth life is the one in use, and goes on.
        let mut a = lives.remove(3);
        assert_talks(&mut a, &mut b, 40);
    }

    /// Security analysis round 3. Someone holds a copy of A's state from
    /// before A's offer and gets any number of own offers opened by B. An
    /// answer B never sent is not kept, so offers alone fill nothing: A's
    /// own offer is still answered and the chat goes on both ways.
    #[test]
    fn injected_offers_do_not_lock_the_real_offerer_out() {
        for injected in [1usize, 4, 9] {
            let (mut a, mut b) = about_to_offer();
            let thief = copy_state(&a);
            for i in 0..injected {
                // Each a new life of the copy: a new key for epoch 2.
                let mut life = copy_state(&thief);
                let blobs = sends(&mut life, "from the copy", 4 * i + 1);
                let offer = blobs.last().unwrap();
                assert!(carries_offer(offer));
                recv(&mut b, offer).unwrap();
            }
            assert_eq!(epoch(&b), 2);
            assert!(pq(&b).answered.as_ref().unwrap().aside.is_empty());
            // A, who knows nothing of it, offers and is answered.
            let (to_b, to_a) = talk(&mut a, &mut b, 60);
            // A meets the counters the copy used (replays; its offer goes
            // out on every fourth message, as the copy's did), and B's
            // messages stay unread until an offer of A's is answered.
            assert!(
                to_b + injected + 2 >= 60 && to_a + 4 * injected + 4 >= 60,
                "{injected} injected: A to B {to_b}, B to A {to_a} of 60"
            );
            assert_eq!(talk(&mut a, &mut b, 10), (10, 10));
            assert_eq!(pq(&a).th, pq(&b).th);
            assert!(pq(&b).answered.is_none());
        }
    }

    /// A's offer answered first and the answer sent, then six injected
    /// keys: the derivation A may hold is never the one that goes.
    #[test]
    fn injected_offers_after_the_real_answer_do_not_cost_the_real_derivation() {
        let (mut a, mut b) = about_to_offer();
        let thief = copy_state(&a);
        exchange(&mut a, &mut b, "offer");
        exchange(&mut b, &mut a, "answer"); // A installed epoch 2
        let th_honest = pq(&a).th.clone();
        for i in 0..6 {
            let mut life = copy_state(&thief);
            let blobs = sends(&mut life, "from the copy", 4 * i + 5);
            let offer = blobs.last().unwrap();
            assert!(carries_offer(offer));
            recv(&mut b, offer).unwrap();
            if i % 2 == 0 {
                send(&mut b, "an answer for the copy's key");
            }
        }
        exchange(&mut a, &mut b, "A, on epoch 2");
        assert_eq!(pq(&b).th, th_honest);
        assert!(pq(&b).answered.is_none());
        // A meets the six counters the copy used: replays, nothing else.
        let (to_b, to_a) = talk(&mut a, &mut b, 40);
        assert!(to_b >= 33 && to_a == 40, "A to B {to_b}, B to A {to_a}");
        assert_eq!(talk(&mut a, &mut b, 10), (10, 10));
    }

    /// The documented limit (PQ_LAYER.md §19 limit 16): whoever holds a copy
    /// of A's state of the same epoch, gets four own offers opened and has
    /// B send after each, before B has written a message under its answer
    /// to A's own key, fills the four places. A's offer is then not
    /// answered and B's direction stops; A's still opens. Such a copy can
    /// take the epoch over with one offer and one message of its own anyway.
    #[test]
    fn four_sent_answers_to_a_same_epoch_copy_are_the_documented_limit() {
        let (mut a, mut b) = about_to_offer();
        let thief = copy_state(&a);
        for i in 0..4 {
            let mut life = copy_state(&thief);
            let blobs = sends(&mut life, "from the copy", 4 * i + 1);
            recv(&mut b, blobs.last().unwrap()).unwrap();
            send(&mut b, "an answer for the copy's key");
        }
        let (to_b, to_a) = talk(&mut a, &mut b, 40);
        assert_eq!(to_a, 0, "B's direction is dead");
        assert!(to_b >= 20, "A's still opens: {to_b}");
        assert_eq!((epoch(&a), epoch(&b)), (1, 2));
    }

    /// A's own offer opened by B after `keys` offers of a same-epoch copy,
    /// B writing one message after each of the copy's when `b_writes`, and
    /// one under its answer to A's key first when `written_to`. Returns the
    /// derivations B holds and what then opens each way in 80 round trips.
    fn real_offer_first(keys: usize, b_writes: bool, written_to: bool) -> (usize, usize, usize) {
        let (mut a, mut b) = about_to_offer();
        let thief = copy_state(&a);
        let real = send(&mut a, "real offer");
        assert!(carries_offer(&real));
        recv(&mut b, &real).unwrap();
        assert_eq!(epoch(&b), 2);
        if written_to {
            send(
                &mut b,
                "written under the answer to A's key, lost on the way",
            );
        }
        for i in 0..keys {
            let mut life = copy_state(&thief);
            // The copy's first message repeats the counter of A's offer.
            let blobs = sends(&mut life, "from the copy", 4 * (i + 1) + 1);
            let offer = blobs.last().unwrap();
            assert!(carries_offer(offer));
            recv(&mut b, offer).unwrap();
            if b_writes {
                send(&mut b, "written under the copy's key");
            }
        }
        let held = pq(&b).answered.as_ref().map_or(0, |x| x.aside.len() + 1);
        let (to_b, to_a) = talk(&mut a, &mut b, 80);
        (held, to_b, to_a)
    }

    /// The true condition of that limit (final check): an offer of A's that
    /// B opened and answered, but has not written a message under, does not
    /// protect. The first offer of the copy wipes that answer (it reached
    /// nobody), and four of the copy's offers, each written to, then take
    /// the four places: A's next offer is not answered and B's direction is
    /// dead. An answer B has written to is kept and A's offer brings it back.
    #[test]
    fn a_real_offer_answered_but_not_written_to_does_not_protect() {
        let (held, to_b, to_a) = real_offer_first(4, true, false);
        assert_eq!(held, 4);
        assert_eq!(to_a, 0, "B's direction is dead");
        assert!(to_b >= 60, "A's still opens: {to_b}");
        // Three written-to answers, or four offers with nothing written
        // between them, leave a place for A's key.
        let (held, to_b, to_a) = real_offer_first(3, true, false);
        assert!(
            held <= 4 && to_b >= 60 && to_a >= 60,
            "{held} {to_b} {to_a}"
        );
        let (held, to_b, to_a) = real_offer_first(4, false, false);
        assert!(
            held == 1 && to_b >= 60 && to_a >= 60,
            "{held} {to_b} {to_a}"
        );
        // Written to before the copy's first offer: A's key keeps its place.
        let (held, to_b, to_a) = real_offer_first(4, true, true);
        assert!(
            held <= 4 && to_b >= 60 && to_a >= 60,
            "{held} {to_b} {to_a}"
        );
    }

    /// Security analysis round 3: an offer names the epoch after the one its
    /// message is written on, nothing else. A copy of the partner's state
    /// from an earlier epoch can therefore not offer at all.
    #[test]
    fn an_offer_for_an_epoch_its_message_is_not_written_on_is_refused() {
        use crate::formats::InnerOffer;

        let (mut a, mut b) = about_to_offer();
        let mut thief = copy_state(&a); // epoch 1
        exchange(&mut a, &mut b, "offer");
        exchange(&mut b, &mut a, "answer");
        exchange(&mut a, &mut b, "A on epoch 2");
        exchange(&mut b, &mut a, "B on epoch 2");
        assert_eq!((epoch(&a), epoch(&b)), (2, 2));
        for _ in 0..8 {
            send(&mut thief, "skip the indexes A used");
        }
        let seed = crate::pq::new_seed().unwrap();
        let ek = crate::pq::kem_ek(&seed).unwrap();
        // On an epoch 1 message, an offer for epoch 3 (the next one for B).
        let before = body(&b);
        let blob = send_tweaked(&mut thief, "from the copy", &|header, _| {
            header.pq.as_mut().unwrap().offer = Some(InnerOffer {
                epoch: 3,
                ek: ek.clone(),
            });
        });
        assert_eq!(recv(&mut b, &blob), Err(CoreError::Corrupt));
        assert_eq!(body(&b), before, "nothing is spent");
        // Its honest form (an offer for epoch 2) opens and changes nothing.
        let mut plain = None;
        for _ in 0..8 {
            let blob = send(&mut thief, "from the copy");
            if carries_offer(&blob) {
                plain = Some(blob);
            }
        }
        let th = pq(&b).th.clone();
        assert_eq!(
            recv(&mut b, &plain.unwrap()).as_deref(),
            Ok("from the copy")
        );
        assert_eq!((epoch(&b), &pq(&b).th), (2, &th));
        assert_talks(&mut a, &mut b, 20);
    }

    #[test]
    fn an_upgraded_chat_shows_the_number_of_the_key_the_offerer_holds() {
        let (mut a, mut b) = classical_pair(CHAT_X);
        exchange(&mut a, &mut b, "m0");
        a.pq_mut().unwrap().peer_capable = true; // as if B's flag arrived
        let snapshot = copy_state(&a);
        let old = sends(&mut a, "old", 3); // each carries key 1
        recv(&mut b, &old[0]).unwrap();
        assert_eq!(epoch(&b), 1);
        let mut a = snapshot;
        let new = sends(&mut a, "new", 2); // each carries key 2
        recv(&mut b, &new[1]).unwrap();
        let reply = send(&mut b, "answer 2");
        recv(&mut a, &reply).unwrap();
        assert_eq!(pq(&a).bind, pq(&b).bind);
        b.pq_mut().unwrap().verified_pq = true;
        // A late classical message from before the restore, with key 1.
        assert_eq!(recv(&mut b, &old[2]).as_deref(), Ok("old 2"));
        assert_ne!(pq(&a).bind, pq(&b).bind);
        assert!(
            !pq(&b).verified_pq,
            "a check of another number is withdrawn"
        );
        assert_talks(&mut a, &mut b, 30);
        assert_eq!(pq(&a).bind, pq(&b).bind, "both show the same number");
        assert!(!pq(&b).verified_pq);
    }

    /// Dropping the record at the confirmation loses no repair: an offerer
    /// put back to before its offer after its partner heard it on the new
    /// epoch has also lost an Olm ratchet key its partner already uses, so
    /// that direction is gone with or without the outer layer (§19).
    #[test]
    fn a_restore_across_the_confirmation_is_beyond_repair_in_olm_too() {
        let (mut a, mut b) = about_to_offer();
        let snapshot = copy_state(&a);
        exchange(&mut a, &mut b, "offer");
        exchange(&mut b, &mut a, "answer");
        exchange(&mut a, &mut b, "A, on epoch 2");
        assert!(pq(&b).answered.is_none());
        let mut a = snapshot;
        let (_, to_a) = talk(&mut a, &mut b, 30);
        assert_eq!(to_a, 0);

        // The same restore in a classical chat, on Olm alone.
        let (mut a, mut b) = classical_pair(CHAT_Y);
        as_old(|| {
            exchange_old(&mut a, &mut b, "m0");
            exchange_old(&mut b, &mut a, "m1");
            let snapshot = copy_state(&a);
            exchange_old(&mut a, &mut b, "A's message");
            exchange_old(&mut b, &mut a, "B's reply");
            exchange_old(&mut a, &mut b, "A, on a new Olm key");
            let mut a = snapshot;
            let mut opened = 0;
            for _ in 0..30 {
                let blob = send(&mut b, "b");
                opened += usize::from(legacy_receive(&mut a, &blob).is_ok());
            }
            assert_eq!(opened, 0);
        });
    }

    fn exchange_old(from: &mut ChatState, to: &mut ChatState, text: &str) {
        let blob = send(from, text);
        assert_eq!(legacy_receive(to, &blob).as_deref(), Ok(text));
    }

    /// The limit of PQ_LAYER.md §19 (limit 14 (a), first case): the repair
    /// covers the device that offered. A device put back to before it
    /// answered cannot be brought back in step (the offerer dropped its seed
    /// when it installed) and the chat has to be paired again. Returns what
    /// opens each way afterwards and the errors A's messages meet.
    /// `sent_last`: the last step of the restored state was a send, so its
    /// answer did not start a new step of the classical ratchet.
    fn answerer_restored(sent_last: bool) -> (usize, usize, Vec<CoreError>) {
        let (mut a, mut b) = about_to_offer();
        if sent_last {
            exchange(&mut b, &mut a, "b2");
        }
        let offer = send(&mut a, "offer");
        assert!(carries_offer(&offer));
        let snapshot = copy_state(&b);
        recv(&mut b, &offer).unwrap();
        exchange(&mut b, &mut a, "answer");
        assert_eq!(epoch(&a), 2);
        let mut b = snapshot;
        let (mut to_b, mut to_a, mut errors) = (0, 0, Vec::new());
        for _ in 0..20 {
            let blob = send(&mut a, "a");
            match recv(&mut b, &blob) {
                Ok(_) => to_b += 1,
                Err(error) if errors.contains(&error) => {}
                Err(error) => errors.push(error),
            }
            let blob = send(&mut b, "b");
            to_a += usize::from(recv(&mut a, &blob).is_ok());
        }
        (to_b, to_a, errors)
    }

    #[test]
    fn restoring_the_answerer_across_its_answer_stops_the_offerers_direction() {
        // The usual order: the answer was a reply, so it started a new step
        // of the classical ratchet, which the restore breaks as well.
        // Neither direction opens (a classical chat is as dead).
        assert_eq!(answerer_restored(false), (0, 0, vec![CoreError::Corrupt]));
        // The restored state had sent last: its own direction still opens on
        // the offerer's old chain, but for the one counter it repeats.
        assert_eq!(answerer_restored(true), (0, 19, vec![CoreError::Corrupt]));
    }

    /// The second case of the same limit: put back to before it answered
    /// and then shown the offer again, the device answers a second time.
    /// The offerer installed from the first answer and offers no more, so
    /// the two hold different keys for the epoch.
    #[test]
    fn an_answerer_restored_and_shown_the_offer_again_answers_a_key_nobody_else_holds() {
        let (mut a, mut b) = about_to_offer();
        let offer = send(&mut a, "offer");
        let snapshot = copy_state(&b);
        recv(&mut b, &offer).unwrap();
        exchange(&mut b, &mut a, "answer");
        assert_eq!(epoch(&a), 2);
        let mut b = snapshot;
        recv(&mut b, &offer).unwrap();
        assert_eq!(epoch(&b), 2);
        assert_ne!(pq(&a).th, pq(&b).th);
        // Neither direction opens: each writes on its own epoch 2.
        assert_eq!(talk(&mut a, &mut b, 20), (0, 0));
    }

    #[test]
    fn setting_a_derivation_aside_leaves_no_key_in_freed_memory() {
        use crate::alloc_spy::{found_in, freed_during};

        fn keys(state: &ChatState, into: &mut Vec<Vec<u8>>) {
            let pq = pq(state);
            into.push(pq.rk.unwrap().to_vec());
            let send = pq.send.as_ref().unwrap();
            into.push(send.ck.to_vec());
            into.push(send.seed.to_vec());
            for chain in &pq.recv {
                into.push(chain.ck.to_vec());
                into.push(chain.seed.to_vec());
            }
        }

        let (mut a, mut b) = about_to_offer();
        let snapshot = copy_state(&a);
        let old = sends(&mut a, "old", 9);
        recv(&mut b, &old[0]).unwrap();
        let mut a = snapshot;
        let new = sends(&mut a, "new", 5);
        let mut secrets = Vec::new();
        let mut freed = Vec::new();
        keys(&b, &mut secrets);
        // A second answer (the first set aside), a reload, the first brought
        // back, and the settlement that drops what is left.
        let (result, bytes) = freed_during(|| recv(&mut b, &new[4]));
        result.unwrap();
        freed.extend(bytes);
        keys(&b, &mut secrets);
        let json = body(&b);
        let (_, bytes) = freed_during(|| {
            let state: ChatState = serde_json::from_slice(&json).unwrap();
            drop(state);
        });
        freed.extend(bytes);
        let (result, bytes) = freed_during(|| recv(&mut b, &old[8]));
        result.unwrap();
        freed.extend(bytes);
        keys(&b, &mut secrets);
        let reply = send(&mut b, "answer 1, which A cannot open");
        assert!(recv(&mut a, &reply).is_err());
        let again = sends(&mut a, "A asks again", 8);
        recv(&mut b, &again[7]).unwrap();
        let reply = send(&mut b, "answer 2");
        recv(&mut a, &reply).unwrap();
        let confirm = send(&mut a, "A, on epoch 2");
        let (result, bytes) = freed_during(|| recv(&mut b, &confirm));
        result.unwrap();
        freed.extend(bytes);
        assert!(pq(&b).answered.is_none());
        let secrets: Vec<&[u8]> = secrets.iter().map(Vec::as_slice).collect();
        assert_eq!(found_in(&freed, &secrets), 0, "of {}", secrets.len());
    }
}

/// The text limit leaves room for everything a message can carry.
mod size {
    use super::*;
    use crate::messages::{MAX_MESSAGE_BLOB_LEN, MAX_TEXT_LEN};

    #[test]
    fn the_largest_text_opens_with_an_offer_and_with_an_answer_attached() {
        let largest = "x".repeat(MAX_TEXT_LEN);
        // The first message of a chat (an Olm pre-key message).
        let (mut a, mut b) = born_pair(CHAT_X);
        let first = exchange(&mut a, &mut b, &largest);
        exchange(&mut b, &mut a, &largest);
        a.pq_mut().unwrap().since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
        let offer = exchange(&mut a, &mut b, &largest);
        assert!(offer.len() > first.len());
        let answer = exchange(&mut b, &mut a, &largest);
        assert!(has_kem_ct(&answer));
        // A classical message with the upgrade offer.
        let (mut c, mut d) = classical_pair(CHAT_Y);
        exchange(&mut c, &mut d, "m0");
        c.pq_mut().unwrap().peer_capable = true;
        let upgrade = exchange(&mut c, &mut d, &largest);
        for blob in [&first, &offer, &answer, &upgrade] {
            let room = MAX_MESSAGE_BLOB_LEN - blob.len();
            assert!(room >= 8 << 10, "{room} bytes to spare");
        }
    }
}
