//! The state body version 2 and the migration of version 1 (PQ_LAYER.md §12).

use std::fs;
use std::path::Path;

use super::super::*;
use crate::api::core::{open_store, CryptoCore};
use crate::api::pq::PqChatState;
use crate::formats::{COUNTER_CAP_FLAG, COUNTER_SEQ_MASK};
use crate::pq::tests::support::*;
use crate::state::{ChatState, LEGACY_STATE_FORMAT_VERSION, STATE_FORMAT_VERSION};

const KEY: [u8; 32] = [0x33; 32];
const NONCE: [u8; 24] = [0x44; 24];

fn seal_file(state: &ChatState) -> Vec<u8> {
    seal_state_with(&KEY, state, NONCE).unwrap()
}

/// The decrypted JSON body of a sealed state file.
fn body_of(file: &[u8], chat_id: &str) -> String {
    let sealed = LocalSeal::decode(file).unwrap();
    let body = open(
        &KEY,
        &sealed.nonce,
        &chat_aad(STATE_AAD_PREFIX, chat_id),
        &sealed.ciphertext,
    )
    .unwrap();
    String::from_utf8(body).unwrap()
}

/// The file the 1.1.7 build wrote for this state: version 1, no `pq`.
fn as_written_by_1_1_7(state: &ChatState) -> Vec<u8> {
    let mut old = copy_state(state);
    old.format_version = LEGACY_STATE_FORMAT_VERSION;
    old.pq = None;
    seal_file(&old)
}

/// A JSON body with one top-level field changed, sealed again.
fn with_field(state: &ChatState, field: &str, value: serde_json::Value) -> Vec<u8> {
    let mut json: serde_json::Value = serde_json::from_slice(&body(state)).unwrap();
    json[field] = value;
    let body = serde_json::to_vec(&json).unwrap();
    let ciphertext = seal(
        &KEY,
        &NONCE,
        &chat_aad(STATE_AAD_PREFIX, &state.chat_id),
        &body,
    )
    .unwrap();
    LocalSeal {
        nonce: NONCE,
        ciphertext,
    }
    .encode()
}

#[test]
fn an_old_build_cannot_load_a_version_2_state() {
    let (a, _) = born_pair(CHAT_X);
    let file = seal_file(&a);
    let text = body_of(&file, CHAT_X);
    let json: serde_json::Value = serde_json::from_str(&text).unwrap();
    assert_eq!(json["format_version"], 2);
    assert!(json["pq"].is_object());
    assert!(
        text.rfind("\"pq\":").unwrap() > text.rfind("\"history_key\":").unwrap(),
        "pq is written last"
    );
    // The 1.1.7 build's whole check (store::open_state at 3752940):
    // `if state.format_version != STATE_FORMAT_VERSION /* 1 */ { UnsupportedFormat }`.
    let old_check = |version: u64| {
        if version != 1 {
            Err(CoreError::UnsupportedFormat)
        } else {
            Ok(())
        }
    };
    assert_eq!(
        old_check(json["format_version"].as_u64().unwrap()),
        Err(CoreError::UnsupportedFormat)
    );
    // This build: version 2 opens; version 2 without `pq` is Corrupt; any
    // other version UnsupportedFormat.
    assert!(open_state(&KEY, CHAT_X, &file).is_ok());
    let mut no_pq = copy_state(&a);
    no_pq.pq = None;
    assert_eq!(
        open_state(&KEY, CHAT_X, &seal_file(&no_pq)).map(|_| ()),
        Err(CoreError::Corrupt)
    );
    for version in [0, 3, 255] {
        assert_eq!(
            open_state(
                &KEY,
                CHAT_X,
                &with_field(&a, "format_version", version.into())
            )
            .map(|_| ()),
            Err(CoreError::UnsupportedFormat),
            "version {version}"
        );
    }
}

#[test]
fn load_invariants_refuse_an_inconsistent_state() {
    let (a, b) = born_pair(CHAT_X);
    type Edit = Box<dyn Fn(&mut ChatState)>;
    let cases: Vec<(&str, Edit)> = vec![
        (
            "epoch without keys",
            Box::new(|s| s.pq_mut().unwrap().rk = None),
        ),
        (
            "keys without epoch",
            Box::new(|s| s.pq_mut().unwrap().epoch = 0),
        ),
        (
            "send epoch",
            Box::new(|s| s.pq_mut().unwrap().send.as_mut().unwrap().epoch = 7),
        ),
        (
            "th length",
            Box::new(|s| s.pq_mut().unwrap().th = Some(vec![0; 63])),
        ),
        (
            "six chains",
            Box::new(|s| {
                let pq = s.pq_mut().unwrap();
                pq.epoch = 6;
                pq.send.as_mut().unwrap().epoch = 6;
                pq.recv = (1..=6)
                    .map(|epoch| crate::pq::PqRecvChain::new(epoch, &[0; 32], &[0; 32]))
                    .collect();
            }),
        ),
        (
            "offer epoch",
            Box::new(|s| {
                s.pq_mut().unwrap().offer = Some(crate::pq::PqOffer {
                    epoch: 5,
                    seed: vec![0; 64],
                    skip: 0,
                })
            }),
        ),
        (
            "seed with a session",
            Box::new(|s| s.pq_mut().unwrap().pairing_seed = Some(vec![0; 64])),
        ),
        (
            "answer record of another epoch",
            Box::new(|s| {
                s.pq_mut().unwrap().answered = Some(crate::pq::PqAnswered {
                    epoch: 2,
                    ek_hash: [0; 32],
                    rk_prev: Some([0; 32]),
                    th_prev: Some(vec![0; 64]),
                    aside: Vec::new(),
                })
            }),
        ),
        (
            "commit_ctx on the inviter",
            Box::new(|s| s.pq_mut().unwrap().commit_ctx = Some([0; 32])),
        ),
    ];
    for (case, edit) in cases {
        let mut broken = copy_state(&a);
        edit(&mut broken);
        assert_eq!(
            open_state(&KEY, CHAT_X, &seal_file(&broken)).map(|_| ()),
            Err(CoreError::Corrupt),
            "{case}"
        );
    }
    assert!(open_state(&KEY, CHAT_X, &seal_file(&b)).is_ok());
}

#[test]
fn migration_strips_a_flag_an_old_build_stored() {
    let (_, mut b) = classical_pair(CHAT_X);
    b.recv_highest = COUNTER_CAP_FLAG | 5;
    b.recv_seen_bitmap = 0b1011;
    let migrated = open_state(&KEY, CHAT_X, &as_written_by_1_1_7(&b)).unwrap();
    assert_eq!(migrated.format_version, STATE_FORMAT_VERSION);
    assert_eq!(migrated.recv_highest, 5);
    assert_eq!(
        migrated.recv_seen_bitmap, 0b1011,
        "the bitmap is kept as it is"
    );
    let pq = migrated.pq().unwrap();
    assert!(pq.peer_capable && !pq.born);
    assert_eq!(pq.epoch, 0);
    // Without the flag nothing changes but the version and the empty state.
    b.recv_highest = 5;
    let plain = open_state(&KEY, CHAT_X, &as_written_by_1_1_7(&b)).unwrap();
    assert!(!plain.pq().unwrap().peer_capable);
    b.send_counter = 3;
    let mut with_pq = copy_state(&b);
    with_pq.recv_highest = 5;
    with_pq.format_version = LEGACY_STATE_FORMAT_VERSION;
    assert_eq!(
        open_state(&KEY, CHAT_X, &seal_file(&with_pq)).map(|_| ()),
        Err(CoreError::Corrupt),
        "a version 1 body never carried the post-quantum state"
    );
    // A pure function of the bytes: the same file migrates the same way.
    let file = as_written_by_1_1_7(&{
        let mut copy = copy_state(&b);
        copy.recv_highest = COUNTER_CAP_FLAG | 9;
        copy
    });
    let once = body(&open_state(&KEY, CHAT_X, &file).unwrap());
    let twice = body(&open_state(&KEY, CHAT_X, &file).unwrap());
    assert_eq!(once, twice);
}

/// Every counter a 1.1.x build could have stored migrates (security analysis
/// round 1: bit 63 of `recv_highest` refused the whole state, or was masked
/// away together with the flag). 1.1.7 took any larger counter whole, so a
/// dishonest partner could make it store bit 63; an honest one never did.
#[test]
fn migration_is_total_over_every_counter_an_old_build_could_store() {
    let (_, b) = classical_pair(CHAT_X);
    let mask = COUNTER_SEQ_MASK;
    // (stored recv_highest, bitmap) -> (recv_highest, bitmap, peer_capable)
    let cases: [(u64, u64, u64, u64, bool); 8] = [
        (0, 0, 0, 0, false),
        (5, 0b1011, 5, 0b1011, false),
        (mask, 0b11, mask, 0b11, false),
        (COUNTER_CAP_FLAG | 5, 0b1011, 5, 0b1011, true),
        (COUNTER_CAP_FLAG | mask, 1, mask, 1, true),
        // Bit 63: the window stays shut as 1.1.7 left it; no capability.
        (1 << 63 | 5, 0b1011, mask, 1, false),
        (1 << 63 | COUNTER_CAP_FLAG | 5, 0b1011, mask, 1, false),
        (u64::MAX, u64::MAX, mask, 1, false),
    ];
    for (stored, bitmap, highest, migrated_bitmap, capable) in cases {
        let mut old = copy_state(&b);
        old.recv_highest = stored;
        old.recv_seen_bitmap = bitmap;
        let migrated = open_state(&KEY, CHAT_X, &as_written_by_1_1_7(&old))
            .unwrap_or_else(|error| panic!("{stored:#x}: {error:?}"));
        assert_eq!(migrated.recv_highest, highest, "{stored:#x}");
        assert_eq!(migrated.recv_seen_bitmap, migrated_bitmap, "{stored:#x}");
        assert_eq!(migrated.pq().unwrap().peer_capable, capable, "{stored:#x}");
        assert_eq!(migrated.format_version, STATE_FORMAT_VERSION);
    }
    // A send counter no old build could reach still loads; sending refuses.
    let mut old = copy_state(&b);
    old.send_counter = COUNTER_CAP_FLAG | 3;
    let mut migrated = open_state(&KEY, CHAT_X, &as_written_by_1_1_7(&old)).unwrap();
    assert_eq!(migrated.send_counter, COUNTER_CAP_FLAG | 3);
    assert_eq!(
        crate::messages::encrypt_text(&mut migrated, "x").map(|_| ()),
        Err(CoreError::Internal)
    );
}

/// The chat a dishonest 1.1.7 partner pushed to bit 63 keeps its history,
/// kept-file seals and sending after the update; honest later messages are
/// too old, exactly as in 1.1.7.
#[test]
fn a_state_with_bit_63_keeps_history_and_sending_after_the_update() {
    let mut a = Device::new();
    let mut b = Device::new();
    let (state_a, state_b) = classical_pair(CHAT_X);
    let file_of = |device: &Device, state: &ChatState| {
        let mut old = copy_state(state);
        old.format_version = LEGACY_STATE_FORMAT_VERSION;
        old.pq = None;
        device.core.opened().unwrap().save_state(&old).unwrap();
    };
    file_of(&a, &state_a);
    file_of(&b, &state_b);
    a.reopen();
    b.reopen();
    let row = b"\x01row".to_vec();
    let history = a
        .core
        .seal_local(CHAT_X.into(), row.clone(), b"kept before".to_vec())
        .unwrap();
    // 1.1.7 on A accepted a counter of 2^63 | 7 from a dishonest B.
    let mut hostile = copy_state(&state_a);
    hostile.recv_highest = 1 << 63 | 7;
    hostile.format_version = LEGACY_STATE_FORMAT_VERSION;
    hostile.pq = None;
    a.core.opened().unwrap().save_state(&hostile).unwrap();
    a.reopen();
    assert_eq!(
        a.core.open_local(CHAT_X.into(), row, history).unwrap(),
        b"kept before"
    );
    let from_b = b.send(CHAT_X, "honest, after the update");
    assert_eq!(a.recv(CHAT_X, &from_b), Err(CoreError::TooOld));
    let from_a = a.send(CHAT_X, "A still sends");
    assert_eq!(b.recv(CHAT_X, &from_a).as_deref(), Ok("A still sends"));
    assert_eq!(a.state(CHAT_X).recv_highest, COUNTER_SEQ_MASK);
}

/// History and kept-file seals read only the history key, so a state whose
/// other parts no longer load (an invariant broken on disk) keeps them.
#[test]
fn history_opens_even_when_the_rest_of_the_state_does_not_load() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair_devices(&mut a, &mut b, CHAT_X);
    let row = b"\x01row".to_vec();
    let history = a
        .core
        .seal_local(CHAT_X.into(), row.clone(), b"kept".to_vec())
        .unwrap();
    let mut broken = a.state(CHAT_X);
    broken.pq_mut().unwrap().rk = None;
    a.core.opened().unwrap().save_state(&broken).unwrap();
    a.reopen();
    assert_eq!(
        a.core.opened().unwrap().load_state(CHAT_X).map(|_| ()),
        Err(CoreError::Corrupt)
    );
    assert_eq!(
        a.core.open_local(CHAT_X.into(), row, history).unwrap(),
        b"kept"
    );
}

#[test]
fn a_pre_update_message_refused_by_the_old_app_opens_after_it_updates() {
    // A updates first; B is still on 1.1.7.
    let (mut a, mut b) = classical_pair(CHAT_X);
    let m0 = as_old(|| send(&mut a, "m0, before A updated"));
    assert_eq!(
        legacy_receive(&mut b, &m0).as_deref(),
        Ok("m0, before A updated")
    );
    let pre = as_old(|| send(&mut a, "made before A updated"));
    let post = send(&mut a, "made after A updated");
    assert!(!flagged_for(&b, &pre));
    assert!(flagged_for(&b, &post));
    // The old app opens the newer one first; its window jumps above 2^62 ...
    assert_eq!(
        legacy_receive(&mut b, &post).as_deref(),
        Ok("made after A updated")
    );
    assert_eq!(b.recv_highest, COUNTER_CAP_FLAG | 2);
    // ... and the older one is "too old" there, with nothing written.
    let before = body(&b);
    assert_eq!(legacy_receive(&mut b, &pre), Err(CoreError::TooOld));
    assert_eq!(body(&b), before);
    // B updates: this build loads what 1.1.7 saved and the message opens.
    let mut b = open_state(&KEY, CHAT_X, &as_written_by_1_1_7(&b)).unwrap();
    assert_eq!(b.recv_highest, 2);
    assert!(b.pq().unwrap().peer_capable);
    assert_eq!(recv(&mut b, &pre).as_deref(), Ok("made before A updated"));
    assert_eq!(recv(&mut b, &pre), Err(CoreError::Replay));
    // And the chat upgrades from there.
    exchange(&mut b, &mut a, "b, updated");
    exchange(&mut a, &mut b, "a");
    exchange(&mut b, &mut a, "b");
    assert_eq!((epoch(&a), epoch(&b)), (1, 1));
}

#[test]
fn state_file_vector_loads_and_migrates() {
    // `state_file.hex`: a version 1 body (a pending inviter), as every build
    // before the post-quantum layer wrote it.
    let file = hex_file(Path::new(VECTORS).join("state_file.hex").as_path());
    let state = open_state(&KEY, VECTOR_CHAT, &file).unwrap();
    assert_eq!(state.format_version, STATE_FORMAT_VERSION);
    let pq = state.pq().unwrap();
    assert!(!pq.born && !pq.peer_capable && pq.epoch == 0);
    assert!(state.last_invitation.is_some() && state.session.is_none());
}

const VECTORS: &str = concat!(
    env!("CARGO_MANIFEST_DIR"),
    "/../../documents/security/vectors"
);
const VECTOR_CHAT: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";

fn hex_file(path: &Path) -> Vec<u8> {
    let text = fs::read_to_string(path).unwrap();
    let digits: Vec<u8> = text.bytes().filter(|b| !b.is_ascii_whitespace()).collect();
    digits
        .chunks(2)
        .map(|pair| u8::from_str_radix(std::str::from_utf8(pair).unwrap(), 16).unwrap())
        .collect()
}

#[test]
fn published_1_1_7_states_load_and_migrate() {
    let fixture = Path::new(VECTORS).join("published_1_1_7");
    let chat = "5d1c0b2a-3e4f-4a5b-9c6d-7e8f9a0b1c11";
    let invited = "5d1c0b2a-3e4f-4a5b-9c6d-7e8f9a0b1c22";
    type Chats<'a> = &'a [(&'a str, &'a str)];
    let devices: [(&str, &str, Chats); 2] = [
        (
            "a",
            "fixture-password-a",
            &[(chat, "a.chat.state.hex"), (invited, "a.invited.state.hex")],
        ),
        ("b", "fixture-password-b", &[(chat, "b.chat.state.hex")]),
    ];
    for (name, password, chats) in devices {
        let dir = crate::store::test_support::temp_dir();
        let store = dir.join(STORE_SUBDIR);
        fs::create_dir_all(&store).unwrap();
        for (chat_id, file) in chats {
            fs::write(
                store.join(format!("{chat_id}.state")),
                hex_file(&fixture.join(file)),
            )
            .unwrap();
        }
        let core: CryptoCore = open_store(
            dir.to_string_lossy().into_owned(),
            hex_file(&fixture.join(format!("{name}.password_wrap.hex"))),
            hex_file(&fixture.join(format!("{name}.store_wrap.hex"))),
            password.into(),
        )
        .unwrap();
        for (chat_id, _) in chats {
            let path = store.join(format!("{chat_id}.state"));
            let on_disk = fs::read(&path).unwrap();
            let state = core.opened().unwrap().load_state(chat_id).unwrap();
            assert_eq!(
                state.format_version, STATE_FORMAT_VERSION,
                "{name} {chat_id}"
            );
            let pq = state.pq().unwrap();
            assert!(
                !pq.born && !pq.peer_capable && pq.epoch == 0,
                "{name} {chat_id}"
            );
            assert!(state.recv_highest & COUNTER_CAP_FLAG == 0);
            assert_eq!(
                core.pq_status((*chat_id).into()).unwrap().state,
                PqChatState::PartnerNotReady
            );
            if state.peer_ed25519.is_some() {
                assert_eq!(core.safety_number((*chat_id).into()).unwrap().version, 1);
            }
            assert_eq!(
                fs::read(&path).unwrap(),
                on_disk,
                "read-only calls write nothing"
            );
        }
        drop(core);
        let _ = fs::remove_dir_all(&dir);
    }
}

/// Stands in for a `state_file_pq` vector of a freshly accepted chat (an
/// accepter's Olm session is drawn by vodozemac and cannot be pinned): a chat
/// created protected, saved right after B accepted, reloaded on both sides,
/// keeps working both ways and through a re-key.
#[test]
fn a_freshly_accepted_protected_chat_saves_reloads_and_keeps_working() {
    let mut a = Device::new();
    let mut b = Device::new();
    let invitation = a.core.create_invitation(CHAT_X.into()).unwrap();
    let acceptance = b.core.accept_invitation(CHAT_X.into(), invitation).unwrap();
    b.reopen();
    let on_b = b.state(CHAT_X);
    assert_eq!(on_b.format_version, STATE_FORMAT_VERSION);
    let pq = on_b.pq().unwrap();
    assert!(pq.born && pq.epoch == 1 && pq.commit_ctx.is_some() && pq.pairing_seed.is_none());
    a.core
        .complete_handshake(CHAT_X.into(), acceptance)
        .unwrap();
    a.reopen();
    for round in 0..60 {
        let from_b = b.send(CHAT_X, "b");
        b.reopen();
        assert_eq!(a.recv(CHAT_X, &from_b).as_deref(), Ok("b"), "round {round}");
        a.reopen();
        let from_a = a.send(CHAT_X, "a");
        a.reopen();
        assert_eq!(b.recv(CHAT_X, &from_a).as_deref(), Ok("a"), "round {round}");
        b.reopen();
    }
    // The last message may have carried an offer B answered at once: one
    // more from B brings A to the same epoch.
    let from_b = b.send(CHAT_X, "b");
    b.reopen();
    assert_eq!(a.recv(CHAT_X, &from_b).as_deref(), Ok("b"));
    a.reopen();
    let (on_a, on_b) = (
        a.state(CHAT_X).pq().unwrap().epoch,
        b.state(CHAT_X).pq().unwrap().epoch,
    );
    assert!(on_a >= 2, "re-keys ran across reloads");
    assert_eq!(on_a, on_b);
}

/// Security analysis round 1: two handles on one store directory each kept
/// their own cache, so a handle with a stale copy would send with a counter
/// and an outer index the other had already used. The handles now share one
/// cache, whatever order they are used in.
#[test]
fn two_handles_on_one_store_share_one_copy_of_each_chat() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair_devices(&mut a, &mut b, CHAT_X);
    let first = a.send(CHAT_X, "first handle");
    let mut second = a.second_handle();
    let from_second = second
        .encrypt_text(CHAT_X.into(), "second handle".into())
        .unwrap();
    let again = a.send(CHAT_X, "first handle again");
    assert_eq!(b.recv(CHAT_X, &first).as_deref(), Ok("first handle"));
    assert_eq!(b.recv(CHAT_X, &from_second).as_deref(), Ok("second handle"));
    assert_eq!(b.recv(CHAT_X, &again).as_deref(), Ok("first handle again"));
    let reply = b.send(CHAT_X, "reply");
    assert_eq!(
        second.decrypt_text(CHAT_X.into(), reply.clone()).as_deref(),
        Ok("reply")
    );
    assert_eq!(
        a.recv(CHAT_X, &reply),
        Err(CoreError::Replay),
        "opened once"
    );
    // A chat deleted through one handle is gone for the other too.
    second.delete_chat(CHAT_X.into()).unwrap();
    assert_eq!(
        a.core.encrypt_text(CHAT_X.into(), "x".into()).map(|_| ()),
        Err(CoreError::UnknownChat)
    );
    assert!(!a.state_file(CHAT_X).exists());
}
