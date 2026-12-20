//! Generates `documents/security/vectors/published_1_1_7/` with the crate as it
//! shipped in Fuzzzy Ink 1.1.7 (commit 3752940, vodozemac 0.10.0).
//!
//! Drop this file into `rust/fuzzy_crypto_core/src/` of that commit, add
//! `#[cfg(test)] mod published_fixture_gen;` to `lib.rs`, then run
//! `FUZZY_FIXTURE_OUT=<dir> cargo test --locked published_fixture_gen -- --nocapture`.
//! Olm draws its own randomness, so a second run writes different bytes; the
//! committed set is one such run.

use std::fs;
use std::path::{Path, PathBuf};
use std::sync::atomic::AtomicU8;

use serde_json::json;

use crate::api::core::{create_master_key, CryptoCore};
use crate::api::files::run_ticket;
use crate::files::JOB_RUNNING;
use crate::store::test_support::temp_dir;
use crate::store::STORE_SUBDIR;

const CHAT: &str = "5d1c0b2a-3e4f-4a5b-9c6d-7e8f9a0b1c11";
const CHAT_INVITED: &str = "5d1c0b2a-3e4f-4a5b-9c6d-7e8f9a0b1c22";
const PASSWORD_A: &str = "fixture-password-a";
const PASSWORD_B: &str = "fixture-password-b";
const FILE_A_TO_B: &[u8] = b"Notes saved by Fuzzzy Ink 1.1.7, sent A to B, never opened.\n";
const FILE_B_TO_A: &[u8] = b"A photo stand-in, sent B to A, opened and kept by A.\n";

fn hex_lines(bytes: &[u8]) -> Vec<u8> {
    let mut out = String::new();
    for line in bytes.chunks(32) {
        for byte in line {
            out.push_str(&format!("{byte:02x}"));
        }
        out.push('\n');
    }
    out.into_bytes()
}

fn run(ticket: &mut crate::api::files::FileTicket, output: &Path) {
    let state = AtomicU8::new(JOB_RUNNING);
    run_ticket(ticket, output, &state, &mut |_| {}).expect("file job");
}

fn state_file(dir: &Path, chat: &str) -> Vec<u8> {
    fs::read(dir.join(STORE_SUBDIR).join(format!("{chat}.state"))).expect("state file")
}

#[test]
fn published_fixture_gen() {
    let Some(out) = std::env::var_os("FUZZY_FIXTURE_OUT").map(PathBuf::from) else {
        return;
    };
    fs::create_dir_all(&out).unwrap();
    let dir_a = temp_dir();
    let dir_b = temp_dir();
    let setup_a = create_master_key(dir_a.to_string_lossy().into(), PASSWORD_A.into()).unwrap();
    let setup_b = create_master_key(dir_b.to_string_lossy().into(), PASSWORD_B.into()).unwrap();
    let mut a: CryptoCore = setup_a.core;
    let mut b: CryptoCore = setup_b.core;

    // Pairing, as the app does it: A invites, B accepts, A completes.
    let invitation = a.create_invitation(CHAT.into()).unwrap();
    let acceptance = b.accept_invitation(CHAT.into(), invitation).unwrap();
    a.complete_handshake(CHAT.into(), acceptance).unwrap();

    // A few messages each way, both sides ratcheting.
    let a1 = a.encrypt_text(CHAT.into(), "a1: hello from A".into()).unwrap();
    assert_eq!(b.decrypt_text(CHAT.into(), a1.clone()).unwrap(), "a1: hello from A");
    let b1 = b.encrypt_text(CHAT.into(), "b1: hello from B".into()).unwrap();
    assert_eq!(a.decrypt_text(CHAT.into(), b1).unwrap(), "b1: hello from B");
    // a2 is skipped: B opens a3 first, so a2's key waits in B's skipped-key store.
    let a2 = a.encrypt_text(CHAT.into(), "a2: opened late, out of order".into()).unwrap();
    let a3 = a.encrypt_text(CHAT.into(), "a3: overtook a2".into()).unwrap();
    assert_eq!(b.decrypt_text(CHAT.into(), a3).unwrap(), "a3: overtook a2");
    let b2 = b.encrypt_text(CHAT.into(), "b2: second from B".into()).unwrap();
    assert_eq!(a.decrypt_text(CHAT.into(), b2).unwrap(), "b2: second from B");
    let a4 = a.encrypt_text(CHAT.into(), "a4: third from A".into()).unwrap();
    assert_eq!(b.decrypt_text(CHAT.into(), a4).unwrap(), "a4: third from A");

    // B sends a file; A opens it and keeps the container (the app's path).
    let b_input = dir_b.join("photo.txt");
    fs::write(&b_input, FILE_B_TO_A).unwrap();
    let b_sealed = dir_b.join("photo.txt.fuzz");
    let mut ticket = b
        .prepare_file_send(CHAT.into(), b_input.to_string_lossy().into())
        .unwrap();
    run(&mut ticket, &b_sealed);
    let mut ticket = a
        .prepare_file_receive(CHAT.into(), b_sealed.to_string_lossy().into())
        .unwrap();
    let kept_key = a.keep_received_file(CHAT.into(), &ticket).unwrap();
    let a_output = dir_a.join("photo.txt");
    run(&mut ticket, &a_output);
    assert_eq!(fs::read(&a_output).unwrap(), FILE_B_TO_A);

    // Still waiting when the app is updated: one text each way, one file A→B.
    let a5 = a.encrypt_text(CHAT.into(), "a5: waiting for B".into()).unwrap();
    let b3 = b.encrypt_text(CHAT.into(), "b3: waiting for A".into()).unwrap();
    let a_input = dir_a.join("notes.txt");
    fs::write(&a_input, FILE_A_TO_B).unwrap();
    let a_sealed = dir_a.join("notes.txt.fuzz");
    let mut ticket = a
        .prepare_file_send(CHAT.into(), a_input.to_string_lossy().into())
        .unwrap();
    run(&mut ticket, &a_sealed);

    // One history row on A, sealed under the chat's history key.
    let mut row = vec![0x01u8];
    row.extend_from_slice(a1.as_bytes());
    let history = a
        .seal_local(CHAT.into(), row.clone(), b"a1: hello from A".to_vec())
        .unwrap();

    // A second chat A invited and nobody answered yet.
    let unanswered = a.create_invitation(CHAT_INVITED.into()).unwrap();

    let files: Vec<(&str, Vec<u8>)> = vec![
        ("a.password_wrap.hex", hex_lines(&setup_a.password_wrap)),
        ("a.store_wrap.hex", hex_lines(&setup_a.store_wrap)),
        ("b.password_wrap.hex", hex_lines(&setup_b.password_wrap)),
        ("b.store_wrap.hex", hex_lines(&setup_b.store_wrap)),
        ("a.chat.state.hex", hex_lines(&state_file(&dir_a, CHAT))),
        ("b.chat.state.hex", hex_lines(&state_file(&dir_b, CHAT))),
        ("a.invited.state.hex", hex_lines(&state_file(&dir_a, CHAT_INVITED))),
        ("pending_a2_skipped.txt", format!("{a2}\n").into_bytes()),
        ("pending_a5.txt", format!("{a5}\n").into_bytes()),
        ("pending_b3.txt", format!("{b3}\n").into_bytes()),
        ("pending_file_a_to_b.hex", hex_lines(&fs::read(&a_sealed).unwrap())),
        ("kept_file_b_to_a.hex", hex_lines(&fs::read(&b_sealed).unwrap())),
        ("kept_file_b_to_a.key.hex", hex_lines(&kept_key)),
        ("history_row_a1.hex", hex_lines(&history)),
        ("invitation_unanswered.txt", format!("{unanswered}\n").into_bytes()),
    ];
    for (name, content) in &files {
        fs::write(out.join(name), content).unwrap();
    }
    let inputs = json!({
        "generated_by": "Fuzzzy Ink 1.1.7 crypto core (commit 3752940, vodozemac 0.10.0), published_fixture_gen.rs",
        "chat_id": CHAT,
        "invited_chat_id": CHAT_INVITED,
        "a": { "password": PASSWORD_A, "role": "inviter", "chats": [CHAT, CHAT_INVITED] },
        "b": { "password": PASSWORD_B, "role": "accepter", "chats": [CHAT] },
        "pending_a2_skipped": "a2: opened late, out of order",
        "pending_a5": "a5: waiting for B",
        "pending_b3": "b3: waiting for A",
        "pending_file_a_to_b": { "name": "notes.txt", "content": String::from_utf8_lossy(FILE_A_TO_B) },
        "kept_file_b_to_a": { "name": "photo.txt", "content": String::from_utf8_lossy(FILE_B_TO_A) },
        "history_row_a1": { "row": format!("01 ‖ {a1}"), "content": "a1: hello from A" },
    });
    let mut text = serde_json::to_string_pretty(&inputs).unwrap();
    text.push('\n');
    fs::write(out.join("fixture.json"), text).unwrap();
    println!("wrote {} files to {}", files.len() + 1, out.display());
    let _ = fs::remove_dir_all(&dir_a);
    let _ = fs::remove_dir_all(&dir_b);
}
