//! Spend and keep in one write (PROTOCOL.md §10.3a): a kill or a failure at
//! each step loses nothing.
//!
//! The steps of every spending call: (1) the core's state write, (2) the
//! app's own record, (3) the acknowledgement. A kill before (1) leaves the
//! key unspent; between (1) and (3) the result is kept in the state; after
//! (3) it is gone. A "kill" here drops the handle and opens the store again,
//! so only what is on disk is left.

use std::fs;
use std::path::PathBuf;

use super::*;
use crate::api::pairing::ChatStatus;
use crate::formats::encode_text;
use crate::messages::MAX_TEXT_LEN;
use crate::state::{MAX_PENDING_BYTES, MAX_PENDING_ITEMS, MAX_PENDING_ITEM_BYTES};
use crate::store::test_support::temp_dir;
use crate::store::{random_array, STORE_SUBDIR};

const CHAT_X: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";
const CHAT_Y: &str = "0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d";

struct Device {
    dir: PathBuf,
    store_key: [u8; 32],
    core: CryptoCore,
}

impl Device {
    fn new() -> Self {
        let dir = temp_dir();
        let store_key = random_array().unwrap();
        let core = CryptoCore::open_for_tests(&dir, store_key);
        Self {
            dir,
            store_key,
            core,
        }
    }

    fn kill(&mut self) {
        self.core.close();
        self.core = CryptoCore::open_for_tests(&self.dir, self.store_key);
    }

    fn root(&self) -> PathBuf {
        self.dir.join(STORE_SUBDIR)
    }

    fn state_bytes(&self, chat_id: &str) -> Vec<u8> {
        fs::read(self.root().join(format!("{chat_id}.state"))).unwrap()
    }

    fn pending(&mut self, chat_id: &str) -> Vec<PendingEntry> {
        self.core.pending_items(chat_id.into()).unwrap()
    }

    /// The history row of a received message (PROTOCOL.md §10.4).
    fn received_row(blob: &str) -> Vec<u8> {
        let mut row = vec![0x00];
        row.extend_from_slice(blob.strip_prefix(TEXT_PREFIX).unwrap().as_bytes());
        row
    }

    fn open_seal(&self, chat_id: &str, row: &[u8], seal: &[u8]) -> String {
        String::from_utf8(
            self.core
                .open_local(chat_id.into(), row.to_vec(), seal.to_vec())
                .unwrap(),
        )
        .unwrap()
    }
}

impl Drop for Device {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.dir);
    }
}

/// Pairs the way the app does now: the inviter completes with the kept call
/// and acknowledges.
fn pair(a: &mut Device, b: &mut Device, chat_id: &str) {
    let invitation = a.core.create_invitation(chat_id.into()).unwrap();
    let acceptance = b
        .core
        .accept_invitation(chat_id.into(), invitation)
        .unwrap();
    let receipt = a
        .core
        .complete_handshake_kept(chat_id.into(), acceptance)
        .unwrap();
    a.core.acknowledge(chat_id.into(), receipt).unwrap();
}

#[test]
fn an_opened_message_survives_a_kill_before_the_app_saved_it() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let blob = a
        .core
        .encrypt_text(CHAT_X.into(), "hello b".into())
        .unwrap();
    let row = Device::received_row(&blob);

    let opened = b
        .core
        .decrypt_text_kept(CHAT_X.into(), blob.clone())
        .unwrap();
    assert_eq!(opened.text, "hello b");
    assert_eq!(opened.row, row, "the core forms the row itself");
    assert_eq!(b.open_seal(CHAT_X, &row, &opened.seal), "hello b");

    // Killed before the history row was written.
    b.kill();
    // The key is spent: pasting again cannot open it…
    assert_eq!(
        b.core
            .decrypt_text_kept(CHAT_X.into(), blob.clone())
            .err()
            .map(|e| e == CoreError::Replay),
        Some(true)
    );
    // …but the text is kept, sealed for exactly that row.
    let pending = b.pending(CHAT_X);
    assert_eq!(pending.len(), 1);
    assert_eq!(pending[0].kind, PendingKind::ReceivedText);
    assert_eq!(pending[0].receipt, opened.receipt);
    assert_eq!(pending[0].row, row);
    assert_eq!(
        b.open_seal(CHAT_X, &pending[0].row, &pending[0].seal),
        "hello b"
    );

    // The app writes the row, then acknowledges; a second kill keeps that.
    b.core
        .acknowledge(CHAT_X.into(), opened.receipt.clone())
        .unwrap();
    b.kill();
    assert!(b.pending(CHAT_X).is_empty());
    assert_eq!(
        b.core.stored_chats().unwrap()[0].pending,
        0,
        "nothing waits any more"
    );
}

#[test]
fn a_failed_state_write_spends_nothing_and_keeps_nothing() {
    use std::os::unix::fs::PermissionsExt;

    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let blob = a.core.encrypt_text(CHAT_X.into(), "later".into()).unwrap();
    let before = b.state_bytes(CHAT_X);

    // Killed (or the disk failed) before the core's write: the directory
    // takes no new file.
    let root = b.root();
    fs::set_permissions(&root, fs::Permissions::from_mode(0o500)).unwrap();
    let refused = b.core.decrypt_text_kept(CHAT_X.into(), blob.clone()).err();
    fs::set_permissions(&root, fs::Permissions::from_mode(0o700)).unwrap();
    assert_eq!(refused, Some(CoreError::Io));
    assert_eq!(b.state_bytes(CHAT_X), before, "the file is untouched");

    b.kill();
    assert!(b.pending(CHAT_X).is_empty());
    // The key was never spent: the same blob opens now.
    let opened = b.core.decrypt_text_kept(CHAT_X.into(), blob).unwrap();
    assert_eq!(opened.text, "later");
}

#[test]
fn a_sent_message_keeps_its_blob_and_text_until_acknowledged() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);

    let sent = a
        .core
        .encrypt_text_kept(CHAT_X.into(), "to b".into())
        .unwrap();
    // The history write failed and the app was killed: the blob is not lost.
    a.kill();
    let pending = a.pending(CHAT_X);
    assert_eq!(pending.len(), 1);
    assert_eq!(pending[0].kind, PendingKind::SentText);
    let mut row = vec![0x01];
    row.extend_from_slice(sent.blob.strip_prefix(TEXT_PREFIX).unwrap().as_bytes());
    assert_eq!(pending[0].row, row, "the sent row binds direction and blob");
    assert_eq!(a.open_seal(CHAT_X, &row, &pending[0].seal), "to b");
    assert_eq!(a.open_seal(CHAT_X, &row, &sent.seal), "to b");

    // The partner opens the blob rebuilt from the kept row.
    let blob = format!(
        "{TEXT_PREFIX}{}",
        std::str::from_utf8(&pending[0].row[1..]).unwrap()
    );
    let opened = b
        .core
        .decrypt_text_kept(CHAT_X.into(), blob.clone())
        .unwrap();
    assert_eq!(opened.text, "to b");

    a.core.acknowledge(CHAT_X.into(), sent.receipt).unwrap();
    assert!(a.pending(CHAT_X).is_empty());
}

#[test]
fn a_handshake_killed_before_the_app_marked_it_can_be_finished() {
    let mut a = Device::new();
    let mut b = Device::new();
    let invitation = a.core.create_invitation(CHAT_X.into()).unwrap();
    let acceptance = b.core.accept_invitation(CHAT_X.into(), invitation).unwrap();
    let receipt = a
        .core
        .complete_handshake_kept(CHAT_X.into(), acceptance.clone())
        .unwrap();
    a.kill();

    let chats = a.core.stored_chats().unwrap();
    assert_eq!(chats.len(), 1);
    assert_eq!(chats[0].status, ChatStatus::Connected);
    assert_eq!(chats[0].pending, 1);
    let pending = a.pending(CHAT_X);
    assert_eq!(pending[0].kind, PendingKind::Paired);
    assert_eq!(pending[0].row, acceptance.as_bytes());
    assert!(pending[0].seal.is_empty());
    // The same reply again is "already used" — the app then finishes from
    // the kept item instead of failing.
    assert_eq!(
        a.core
            .complete_handshake_kept(CHAT_X.into(), acceptance)
            .err(),
        Some(CoreError::InvitationAlreadyUsed)
    );
    a.core.acknowledge(CHAT_X.into(), receipt).unwrap();
    assert_eq!(a.core.stored_chats().unwrap()[0].pending, 0);
}

#[test]
fn stored_chats_lists_every_state_and_skips_other_files() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    a.core.create_invitation(CHAT_Y.into()).unwrap();
    fs::write(a.root().join(format!("{CHAT_Y}.state.tmp")), b"x").unwrap();
    fs::write(a.root().join("notes.state"), b"x").unwrap();
    // A state that does not open is left out, not an error.
    fs::write(
        a.root().join("11111111-2222-4333-8444-555555555555.state"),
        b"garbage",
    )
    .unwrap();

    let chats = a.core.stored_chats().unwrap();
    let ids: Vec<_> = chats.iter().map(|chat| chat.chat_id.as_str()).collect();
    assert_eq!(ids, [CHAT_Y, CHAT_X]);
    assert_eq!(chats[0].status, ChatStatus::Invited);
    assert_eq!(chats[1].status, ChatStatus::Connected);
}

#[test]
fn the_list_is_bounded_and_a_full_list_spends_nothing() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let mut receipts = Vec::new();
    for index in 0..MAX_PENDING_ITEMS {
        let sent = a
            .core
            .encrypt_text_kept(CHAT_X.into(), format!("m{index}"))
            .unwrap();
        receipts.push(sent.receipt);
    }
    let counter = a
        .core
        .opened()
        .unwrap()
        .load_state(CHAT_X)
        .unwrap()
        .send_counter;
    let before = a.state_bytes(CHAT_X);
    assert_eq!(
        a.core
            .encrypt_text_kept(CHAT_X.into(), "one more".into())
            .err(),
        Some(CoreError::Io)
    );
    assert_eq!(a.state_bytes(CHAT_X), before);
    assert_eq!(
        a.core
            .opened()
            .unwrap()
            .load_state(CHAT_X)
            .unwrap()
            .send_counter,
        counter,
        "no counter spent"
    );
    let unique: std::collections::HashSet<_> = receipts.iter().collect();
    assert_eq!(unique.len(), MAX_PENDING_ITEMS);

    // Acknowledged, there is room again.
    a.core
        .acknowledge(CHAT_X.into(), receipts[0].clone())
        .unwrap();
    a.core
        .encrypt_text_kept(CHAT_X.into(), "one more".into())
        .unwrap();
}

/// Security analysis round 2: one kept result too large for the app's
/// database could never be saved, was counted against the byte bound at
/// every later spend, and so stopped the chat for good on both sides. Now
/// no kept result can be that large (a text is at most 1 MiB), and one
/// result still waiting never stops the next, whatever its size.
#[test]
fn one_result_the_app_has_not_saved_never_blocks_the_chat() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let largest = "x".repeat(MAX_TEXT_LEN);
    // Neither side ever saves or acknowledges this one.
    let stuck = a
        .core
        .encrypt_text_kept(CHAT_X.into(), largest.clone())
        .unwrap();
    let opened = b.core.decrypt_text_kept(CHAT_X.into(), stuck.blob).unwrap();
    assert_eq!(opened.text.len(), MAX_TEXT_LEN);
    for device in [&mut a, &mut b] {
        let kept = device.pending(CHAT_X);
        assert_eq!(kept.len(), 1);
        let size = kept[0].row.len() + kept[0].seal.len();
        assert!(size <= MAX_PENDING_ITEM_BYTES, "{size} bytes kept");
    }
    // The chat goes on in both directions, the largest text included.
    for text in [largest.as_str(), "short"] {
        let sent = a
            .core
            .encrypt_text_kept(CHAT_X.into(), text.into())
            .unwrap();
        let opened = b.core.decrypt_text_kept(CHAT_X.into(), sent.blob).unwrap();
        assert_eq!(opened.text, text);
        a.core.acknowledge(CHAT_X.into(), sent.receipt).unwrap();
        b.core.acknowledge(CHAT_X.into(), opened.receipt).unwrap();
        let back = b
            .core
            .encrypt_text_kept(CHAT_X.into(), text.into())
            .unwrap();
        let opened = a.core.decrypt_text_kept(CHAT_X.into(), back.blob).unwrap();
        assert_eq!(opened.text, text);
        b.core.acknowledge(CHAT_X.into(), back.receipt).unwrap();
        a.core.acknowledge(CHAT_X.into(), opened.receipt).unwrap();
    }
    // After a restart too.
    a.kill();
    a.core
        .encrypt_text_kept(CHAT_X.into(), "after a restart".into())
        .unwrap();
    assert_eq!(a.pending(CHAT_X).len(), 2);
}

#[test]
fn a_text_over_the_limit_is_refused_on_both_sides_and_spends_nothing() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let too_long = "x".repeat(MAX_TEXT_LEN + 1);
    let before = a.state_bytes(CHAT_X);
    assert_eq!(
        a.core
            .encrypt_text_kept(CHAT_X.into(), too_long.clone())
            .err(),
        Some(CoreError::UnsupportedFormat)
    );
    assert_eq!(
        a.core.encrypt_text(CHAT_X.into(), too_long.clone()).err(),
        Some(CoreError::UnsupportedFormat)
    );
    assert_eq!(a.state_bytes(CHAT_X), before);

    // A partner without the limit (the published app has none) sends one
    // far over it: refused unopened, no key spent, nothing kept.
    let huge = "y".repeat(MAX_TEXT_LEN + (64 << 10));
    let blob = a
        .core
        .opened_mut()
        .unwrap()
        .with_state_mut(CHAT_X, |state| {
            Ok(encode_text(&crate::pq::tests::support::send_tweaked(
                state,
                &huge,
                &|_, _| {},
            )))
        })
        .unwrap();
    let before = b.state_bytes(CHAT_X);
    assert_eq!(
        b.core.decrypt_text_kept(CHAT_X.into(), blob.clone()).err(),
        Some(CoreError::UnsupportedFormat)
    );
    assert_eq!(
        b.core.decrypt_text(CHAT_X.into(), blob).err(),
        Some(CoreError::UnsupportedFormat)
    );
    assert_eq!(b.state_bytes(CHAT_X), before);
    assert!(b.pending(CHAT_X).is_empty());
    // The message after it opens as after any lost message.
    let next = a.core.encrypt_text(CHAT_X.into(), "next".into()).unwrap();
    assert_eq!(
        b.core.decrypt_text_kept(CHAT_X.into(), next).unwrap().text,
        "next"
    );
}

#[test]
fn the_byte_bound_refuses_before_anything_is_spent() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let largest = "x".repeat(MAX_TEXT_LEN);
    let mut kept = 0;
    let refused = loop {
        let before = a.state_bytes(CHAT_X);
        match a.core.encrypt_text_kept(CHAT_X.into(), largest.clone()) {
            Ok(_) => kept += 1,
            Err(error) => {
                assert_eq!(a.state_bytes(CHAT_X), before);
                break error;
            }
        }
        assert!(kept < MAX_PENDING_ITEMS, "the byte bound comes first");
    };
    assert_eq!(refused, CoreError::Io);
    assert!(kept >= 2, "two of the largest always fit: {kept}");
    let used: usize = a
        .pending(CHAT_X)
        .iter()
        .map(|item| item.row.len() + item.seal.len())
        .sum();
    assert!(used <= MAX_PENDING_BYTES);
    // A short one still fits beside them.
    a.core
        .encrypt_text_kept(CHAT_X.into(), "short".into())
        .unwrap();
}

#[test]
fn acknowledging_an_unknown_receipt_or_chat_writes_nothing() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let before = a.state_bytes(CHAT_X);
    a.core
        .acknowledge(CHAT_X.into(), "0000000000000000".into())
        .unwrap();
    assert_eq!(a.state_bytes(CHAT_X), before);
    a.core
        .acknowledge(CHAT_Y.into(), "0000000000000000".into())
        .unwrap();
    assert_eq!(
        a.core.acknowledge("../x".into(), String::new()).err(),
        Some(CoreError::Corrupt)
    );
}

#[test]
fn a_state_without_pending_items_writes_no_pending_field() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let state = a.core.opened().unwrap().load_state(CHAT_X).unwrap();
    let body = crate::state::serialize_exact(&state).unwrap();
    let text = std::str::from_utf8(&body).unwrap();
    assert!(!text.contains("\"pending\""));

    let sent = a
        .core
        .encrypt_text_kept(CHAT_X.into(), "kept".into())
        .unwrap();
    let state = a.core.opened().unwrap().load_state(CHAT_X).unwrap();
    let body = crate::state::serialize_exact(&state).unwrap();
    let text = std::str::from_utf8(&body).unwrap();
    // `pending` sits before `pq`, which stays last.
    let pending_at = text.find("\"pending\"").unwrap();
    assert!(pending_at < text.find("\"pq\"").unwrap());
    assert!(!text.contains("kept\""), "no plaintext in the state");
    a.core.acknowledge(CHAT_X.into(), sent.receipt).unwrap();
}

#[test]
fn a_wrapped_paste_is_kept_under_the_row_without_whitespace() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let blob = a
        .core
        .encrypt_text(CHAT_X.into(), "wrapped".into())
        .unwrap();
    let (head, tail) = blob.split_at(blob.len() / 2);
    let pasted = format!("  {head}\r\n {tail}\n");

    let opened = b.core.decrypt_text_kept(CHAT_X.into(), pasted).unwrap();
    assert_eq!(opened.row, Device::received_row(&blob));
    assert_eq!(b.pending(CHAT_X)[0].row, opened.row);
    assert_eq!(b.open_seal(CHAT_X, &opened.row, &opened.seal), "wrapped");
}

#[test]
fn a_kill_in_the_middle_of_the_state_write_spends_nothing() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let blob = a.core.encrypt_text(CHAT_X.into(), "torn".into()).unwrap();
    let before = b.state_bytes(CHAT_X);

    // What a kill between "temp file written" and "renamed over the state"
    // leaves: the old state, and a temp file (here half of a new one).
    let half = &before[..before.len() / 2];
    fs::write(b.root().join(format!("{CHAT_X}.state.tmp")), half).unwrap();
    b.kill();

    assert_eq!(b.state_bytes(CHAT_X), before);
    assert!(b.pending(CHAT_X).is_empty());
    assert_eq!(
        b.core.stored_chats().unwrap().len(),
        1,
        "the temp file is no chat"
    );
    // The key was never spent, and the next write replaces the torn file.
    let opened = b.core.decrypt_text_kept(CHAT_X.into(), blob).unwrap();
    assert_eq!(opened.text, "torn");
    assert!(!b.root().join(format!("{CHAT_X}.state.tmp")).exists());
    b.kill();
    assert_eq!(b.pending(CHAT_X).len(), 1);
}

#[test]
fn kept_results_wait_in_order_through_later_messages_and_kills() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let first = a.core.encrypt_text(CHAT_X.into(), "one".into()).unwrap();
    let second = a.core.encrypt_text(CHAT_X.into(), "two".into()).unwrap();

    let one = b.core.decrypt_text_kept(CHAT_X.into(), first).unwrap();
    b.kill();
    let two = b.core.decrypt_text_kept(CHAT_X.into(), second).unwrap();
    let reply = b
        .core
        .encrypt_text_kept(CHAT_X.into(), "three".into())
        .unwrap();
    b.kill();

    let receipts: Vec<_> = b.pending(CHAT_X).into_iter().map(|e| e.receipt).collect();
    assert_eq!(receipts, [one.receipt.clone(), two.receipt, reply.receipt]);
    // Killed between the app's save and its acknowledgement: the result is
    // offered again, and acknowledging then is all that is left to do.
    b.core
        .acknowledge(CHAT_X.into(), one.receipt.clone())
        .unwrap();
    b.kill();
    assert_eq!(b.pending(CHAT_X).len(), 2);
    assert!(b.pending(CHAT_X).iter().all(|e| e.receipt != one.receipt));
}

#[test]
fn a_handshake_keeps_the_reply_without_whitespace() {
    let mut a = Device::new();
    let mut b = Device::new();
    let invitation = a.core.create_invitation(CHAT_X.into()).unwrap();
    let acceptance = b.core.accept_invitation(CHAT_X.into(), invitation).unwrap();
    let pasted = format!(" {}\n{} ", &acceptance[..40], &acceptance[40..]);
    a.core
        .complete_handshake_kept(CHAT_X.into(), pasted)
        .unwrap();
    assert_eq!(a.pending(CHAT_X)[0].row, acceptance.as_bytes());
}

#[test]
fn a_refused_handshake_keeps_nothing() {
    let mut a = Device::new();
    let mut b = Device::new();
    let invitation = a.core.create_invitation(CHAT_X.into()).unwrap();
    let other = a.core.create_invitation(CHAT_Y.into()).unwrap();
    b.core.accept_invitation(CHAT_X.into(), invitation).unwrap();
    let wrong = b.core.accept_invitation(CHAT_Y.into(), other).unwrap();
    let before = a.state_bytes(CHAT_X);
    assert!(a
        .core
        .complete_handshake_kept(CHAT_X.into(), wrong)
        .is_err());
    assert_eq!(a.state_bytes(CHAT_X), before);
    assert!(a.pending(CHAT_X).is_empty());
    assert_eq!(
        a.core.stored_chats().unwrap()[0].status,
        ChatStatus::Invited
    );
}

#[test]
fn a_locked_store_acknowledges_nothing_and_the_result_stays() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let sent = a
        .core
        .encrypt_text_kept(CHAT_X.into(), "kept through a lock".into())
        .unwrap();
    // The app locked between its save and its acknowledgement.
    a.core.close();
    assert_eq!(
        a.core
            .acknowledge(CHAT_X.into(), sent.receipt.clone())
            .err(),
        Some(CoreError::StoreLocked)
    );
    assert_eq!(
        a.core.pending_items(CHAT_X.into()).err(),
        Some(CoreError::StoreLocked)
    );
    a.kill();
    assert_eq!(a.pending(CHAT_X)[0].receipt, sent.receipt);
}

#[test]
fn deleting_the_chat_deletes_its_kept_results() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let sent = a
        .core
        .encrypt_text_kept(CHAT_X.into(), "gone with the chat".into())
        .unwrap();
    a.core.delete_chat(CHAT_X.into()).unwrap();
    assert_eq!(
        a.core.pending_items(CHAT_X.into()).err(),
        Some(CoreError::UnknownChat)
    );
    assert!(a.core.stored_chats().unwrap().is_empty());
    a.core.acknowledge(CHAT_X.into(), sent.receipt).unwrap();
}

/// Security analysis round 3: every text the core locks is also read when
/// its blob travels as a text file ("Send as a file"), not only pasted.
#[test]
fn the_largest_text_shared_as_a_text_file_is_read_as_its_message() {
    use crate::api::formats::{PeekKind, MAX_TEXT_FILE_LEN};

    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    for len in [700_000usize, 800_000, MAX_TEXT_LEN] {
        let sent = a
            .core
            .encrypt_text_kept(CHAT_X.into(), "x".repeat(len))
            .unwrap();
        a.core.acknowledge(CHAT_X.into(), sent.receipt).unwrap();
        // As a messenger may wrap it: a line break every 76 characters.
        let wrapped: String = sent
            .blob
            .as_bytes()
            .chunks(76)
            .flat_map(|line| line.iter().copied().chain(*b"\r\n"))
            .map(char::from)
            .collect();
        assert!(wrapped.len() as u64 <= MAX_TEXT_FILE_LEN);
        let path = b.dir.join(format!("message-{len}.fuzz"));
        fs::write(&path, wrapped.as_bytes()).unwrap();
        let peek = b
            .core
            .peek_file(path.to_string_lossy().into_owned(), vec![CHAT_X.into()])
            .unwrap();
        assert_eq!(peek.kind, PeekKind::Message, "{len} bytes of text");
        assert!(peek.is_text_file);
        assert_eq!(peek.chat_id.as_deref(), Some(CHAT_X));
        let opened = b.core.decrypt_text_kept(CHAT_X.into(), wrapped).unwrap();
        assert_eq!(opened.text.len(), len);
        b.core.acknowledge(CHAT_X.into(), opened.receipt).unwrap();
    }
}
