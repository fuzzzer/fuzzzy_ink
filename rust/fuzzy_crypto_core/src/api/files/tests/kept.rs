//! A received file whose key message is spent is never lost before the app
//! has saved its row (PROTOCOL.md §10.3a): a kill at each step.

use super::*;
use crate::api::pending::PendingKind;

const TAG: &str = "chats/x/report.pdf.fuzz";

fn received(b: &mut Device, sealed: &Path) -> FileTicket {
    b.core
        .prepare_file_receive_kept(
            CHAT_X.into(),
            sealed.to_string_lossy().into_owned(),
            TAG.into(),
        )
        .unwrap()
}

#[test]
fn a_kill_after_prepare_keeps_the_key_and_the_container_opens_again() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let plaintext = pattern(70_001);
    let sealed = send(&mut a, CHAT_X, "report.pdf", &plaintext);

    let ticket = received(&mut b, &sealed);
    assert_eq!(ticket.original_name(), "report.pdf");
    let seal = ticket.kept_key().unwrap();
    let receipt = ticket.receipt().unwrap();
    // Killed: the ticket never runs, the app never writes the row.
    drop(ticket);
    b.restart();

    let pending = b.core.pending_items(CHAT_X.into()).unwrap();
    assert_eq!(pending.len(), 1);
    assert_eq!(pending[0].kind, PendingKind::ReceivedFile);
    assert_eq!(pending[0].receipt, receipt);
    assert_eq!(pending[0].row, TAG.as_bytes());
    assert_eq!(pending[0].seal, seal);
    assert_eq!(pending[0].name.as_deref(), Some("report.pdf"));

    // The key message is spent: a second prepare is a replay…
    assert_eq!(
        b.core
            .prepare_file_receive_kept(
                CHAT_X.into(),
                sealed.to_string_lossy().into_owned(),
                TAG.into()
            )
            .err(),
        Some(CoreError::Replay)
    );
    // …but the kept seal opens the container, with no state change.
    let mut again = b
        .core
        .reopen_kept_file(
            CHAT_X.into(),
            sealed.to_string_lossy().into_owned(),
            pending[0].seal.clone(),
        )
        .unwrap();
    let output = b.path("report.out");
    run(&mut again, &output).unwrap();
    assert_eq!(fs::read(&output).unwrap(), plaintext);

    b.core.acknowledge(CHAT_X.into(), receipt.clone()).unwrap();
    b.restart();
    assert!(b.core.pending_items(CHAT_X.into()).unwrap().is_empty());
    // Acknowledging again changes nothing.
    let before = b.state_bytes(CHAT_X);
    b.core.acknowledge(CHAT_X.into(), receipt).unwrap();
    assert_eq!(b.state_bytes(CHAT_X), before);
}

#[test]
fn a_refused_file_keeps_nothing_and_spends_nothing() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let sealed = send(&mut a, CHAT_X, "report.pdf", &pattern(5_000));
    let mut bytes = fs::read(&sealed).unwrap();
    let last = bytes.len() - 40;
    bytes.truncate(last.min(60));
    let cut = b.path("cut.fuzz");
    fs::write(&cut, &bytes).unwrap();

    let before = b.state_bytes(CHAT_X);
    assert!(b
        .core
        .prepare_file_receive_kept(
            CHAT_X.into(),
            cut.to_string_lossy().into_owned(),
            TAG.into()
        )
        .is_err());
    assert_eq!(b.state_bytes(CHAT_X), before);
    assert!(b.core.pending_items(CHAT_X.into()).unwrap().is_empty());
    // The real container still opens.
    let mut ticket = received(&mut b, &sealed);
    run(&mut ticket, &b.path("out")).unwrap();
}

/// A copy of `sealed` damaged inside its (only) chunk in a way the
/// structural check cannot see: `flip` changes one byte of the body, the
/// other kind cuts the last 100 bytes off.
fn damaged_copy(b: &Device, sealed: &Path, name: &str, flip: bool) -> PathBuf {
    let mut bytes = fs::read(sealed).unwrap();
    if flip {
        let middle = bytes.len() - 5_000;
        bytes[middle] ^= 0x01;
    } else {
        bytes.truncate(bytes.len() - 100);
    }
    let path = b.path(name);
    fs::write(&path, &bytes).unwrap();
    path
}

/// The app's steps for a copy whose run proves it damaged: prepare, run
/// (`corrupt`), delete the container, acknowledge.
fn receive_damaged(b: &mut Device, damaged: &Path) {
    let mut ticket = received(b, damaged);
    let output = b.path("damaged.out");
    assert_eq!(run(&mut ticket, &output).err(), Some(CoreError::Corrupt));
    assert_absent(&output);
    fs::remove_file(damaged).unwrap();
    b.core
        .acknowledge(CHAT_X.into(), ticket.receipt().unwrap())
        .unwrap();
}

fn replays(b: &mut Device, sealed: &Path) -> bool {
    b.core
        .prepare_file_receive_kept(
            CHAT_X.into(),
            sealed.to_string_lossy().into_owned(),
            TAG.into(),
        )
        .err()
        == Some(CoreError::Replay)
}

/// Security analysis round 2: a copy damaged or cut off inside a chunk
/// passed the structural check, spent the file's key message, failed in the
/// run and was acknowledged — and the intact copy was then a replay for
/// good, although the key had been in the core's hands.
#[test]
fn a_damaged_copy_does_not_cost_the_intact_copy_its_key() {
    for (classical, flip) in [(false, true), (false, false), (true, true)] {
        let mut a = Device::new();
        let mut b = Device::new();
        if classical {
            pair_classical(&mut a, &mut b, CHAT_X);
        } else {
            pair(&mut a, &mut b, CHAT_X);
        }
        let plaintext = pattern(70_001);
        let sealed = send(&mut a, CHAT_X, "report.pdf", &plaintext);
        let damaged = damaged_copy(&b, &sealed, "damaged.fuzz", flip);

        receive_damaged(&mut b, &damaged);
        assert!(b.core.pending_items(CHAT_X.into()).unwrap().is_empty());
        // Only what is on disk is left.
        b.restart();

        // The intact copy: a normal ticket and a normal kept result.
        let mut ticket = received(&mut b, &sealed);
        assert_eq!(ticket.original_name(), "report.pdf");
        let pending = b.core.pending_items(CHAT_X.into()).unwrap();
        assert_eq!(pending.len(), 1);
        assert_eq!(pending[0].kind, PendingKind::ReceivedFile);
        assert_eq!(pending[0].name.as_deref(), Some("report.pdf"));
        assert_eq!(Some(&pending[0].seal), ticket.kept_key().as_ref());
        let output = b.path("report.out");
        run(&mut ticket, &output).unwrap();
        assert_eq!(fs::read(&output).unwrap(), plaintext);
        b.core
            .acknowledge(CHAT_X.into(), ticket.receipt().unwrap())
            .unwrap();

        // Opened in full: the key is gone, the file opens once.
        assert!(replays(&mut b, &sealed));
        b.restart();
        assert!(replays(&mut b, &sealed));
        crate::pq::emulate_1_1_7_sender(false);
    }
}

#[test]
fn a_damaged_copy_seen_twice_still_leaves_the_key_for_the_intact_one() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let plaintext = pattern(70_001);
    let sealed = send(&mut a, CHAT_X, "report.pdf", &plaintext);
    let first = damaged_copy(&b, &sealed, "first.fuzz", true);
    let second = damaged_copy(&b, &sealed, "second.fuzz", false);
    receive_damaged(&mut b, &first);
    receive_damaged(&mut b, &second);
    // Another container never gets this key: its header differs.
    let other = send(&mut a, CHAT_X, "other.pdf", &pattern(1_000));
    let mut ticket = received(&mut b, &other);
    run(&mut ticket, &b.path("other.out")).unwrap();
    b.core
        .acknowledge(CHAT_X.into(), ticket.receipt().unwrap())
        .unwrap();

    let mut ticket = received(&mut b, &sealed);
    let output = b.path("report.out");
    run(&mut ticket, &output).unwrap();
    assert_eq!(fs::read(&output).unwrap(), plaintext);
}

#[test]
fn a_file_that_ran_without_proof_of_damage_keeps_no_key_after_the_acknowledgement() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let sealed = send(&mut a, CHAT_X, "report.pdf", &pattern(70_001));
    // Never run (a kill, a stopped run): acknowledged once the app has its
    // row and the container. The row's own seal opens it from then on.
    let ticket = received(&mut b, &sealed);
    b.core
        .acknowledge(CHAT_X.into(), ticket.receipt().unwrap())
        .unwrap();
    assert!(replays(&mut b, &sealed));
    let state = b.core.opened().unwrap().load_state(CHAT_X).unwrap();
    assert!(state.damaged.is_empty());
}

#[test]
fn damaged_file_keys_wait_within_bounds() {
    use crate::state::{DAMAGED_FILE_KEPT_FOR, MAX_DAMAGED_FILES};

    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    // One more damaged file than a chat keeps keys for: the oldest goes.
    let mut files = Vec::new();
    for index in 0..=MAX_DAMAGED_FILES {
        let sealed = send(&mut a, CHAT_X, &format!("f{index}.bin"), &pattern(20_000));
        let damaged = damaged_copy(&b, &sealed, &format!("d{index}.fuzz"), true);
        receive_damaged(&mut b, &damaged);
        files.push(sealed);
    }
    let waiting = |b: &Device| {
        b.core
            .opened()
            .unwrap()
            .load_state(CHAT_X)
            .unwrap()
            .damaged
            .len()
    };
    assert_eq!(waiting(&b), MAX_DAMAGED_FILES);
    assert!(replays(&mut b, &files[0]));
    let mut ticket = received(&mut b, &files[MAX_DAMAGED_FILES]);
    run(&mut ticket, &b.path("last.out")).unwrap();
    b.core
        .acknowledge(CHAT_X.into(), ticket.receipt().unwrap())
        .unwrap();
    assert_eq!(waiting(&b), MAX_DAMAGED_FILES - 1);

    // And none waits past 64 further kept results of the chat.
    for index in 0..DAMAGED_FILE_KEPT_FOR {
        let sent = b
            .core
            .encrypt_text_kept(CHAT_X.into(), format!("m{index}"))
            .unwrap();
        b.core.acknowledge(CHAT_X.into(), sent.receipt).unwrap();
    }
    assert_eq!(waiting(&b), 0);
    assert!(replays(&mut b, &files[1]));
}
