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

fn damaged_waiting(b: &Device) -> usize {
    b.core
        .opened()
        .unwrap()
        .load_state(CHAT_X)
        .unwrap()
        .damaged
        .len()
}

/// Security analysis round 3: the bound counts from the first proof of
/// damage. Showing the damaged copy again does not start it over.
#[test]
fn a_damaged_copy_shown_again_does_not_keep_the_key_past_the_bound() {
    use crate::state::DAMAGED_FILE_KEPT_FOR;

    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let sealed = send(&mut a, CHAT_X, "f.bin", &pattern(20_000));
    let keep = |b: &Device, n: usize| damaged_copy(b, &sealed, &format!("d{n}.fuzz"), true);
    let first = keep(&b, 0);
    receive_damaged(&mut b, &first);
    let mut further = 0;
    for round in 1..=3 {
        for index in 0..20 {
            let sent = b
                .core
                .encrypt_text_kept(CHAT_X.into(), format!("m{index}"))
                .unwrap();
            b.core.acknowledge(CHAT_X.into(), sent.receipt).unwrap();
            further += 1;
        }
        assert!(further < DAMAGED_FILE_KEPT_FOR);
        assert_eq!(damaged_waiting(&b), 1, "inside the bound it still waits");
        let again = keep(&b, round);
        receive_damaged(&mut b, &again);
        further += 1;
    }
    // 63 further results so far; the 64th ends the wait.
    assert_eq!(further, DAMAGED_FILE_KEPT_FOR - 1);
    assert_eq!(damaged_waiting(&b), 1);
    let again = keep(&b, 9);
    receive_damaged(&mut b, &again);
    assert_eq!(damaged_waiting(&b), 0, "damaged again at the bound: gone");
    assert!(replays(&mut b, &sealed));
}

/// Security analysis round 3: the bound in time. A chat in which nothing
/// else happens drops the key seven days after the first proof of damage,
/// at the unlock's listing of the chats; a retry does not move the end.
#[test]
fn a_damaged_file_key_is_dropped_when_its_time_is_up() {
    use crate::state::DAMAGED_FILE_KEPT_SECS;

    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let sealed = send(&mut a, CHAT_X, "f.bin", &pattern(20_000));
    let first = damaged_copy(&b, &sealed, "d0.fuzz", true);
    receive_damaged(&mut b, &first);
    let until = |b: &Device| {
        let state = b.core.opened().unwrap().load_state(CHAT_X).unwrap();
        state.damaged[0].wait.until
    };
    let end = until(&b);

    crate::store::advance_clock(DAMAGED_FILE_KEPT_SECS - 3_600);
    let again = damaged_copy(&b, &sealed, "d1.fuzz", true);
    receive_damaged(&mut b, &again);
    assert_eq!(until(&b), end, "a retry never moves the end");
    b.core.stored_chats().unwrap();
    assert_eq!(damaged_waiting(&b), 1);

    crate::store::advance_clock(3_600);
    b.restart();
    assert_eq!(damaged_waiting(&b), 1, "still in the file, nothing ran yet");
    b.core.stored_chats().unwrap();
    assert_eq!(damaged_waiting(&b), 0, "the unlock's listing dropped it");
    assert!(replays(&mut b, &sealed));
}

/// A clock set back never makes the wait longer than seven days.
#[test]
fn a_clock_set_back_does_not_lengthen_the_wait() {
    use crate::state::{ChatState, DamagedFile, DamagedWait, DAMAGED_FILE_KEPT_SECS};

    let now = 1_800_000_000;
    let mut state: ChatState = crate::store::test_support::fresh_state(CHAT_X);
    let entry = |until| DamagedFile {
        header: [1; 16],
        seal: vec![2; 8],
        name: "f".into(),
        wait: DamagedWait { age: 0, until },
    };
    state.damaged.push(entry(now + DAMAGED_FILE_KEPT_SECS));
    assert!(!state.expire_damaged(now));
    assert!(!state.expire_damaged(now + DAMAGED_FILE_KEPT_SECS - 1));
    assert!(state.has_expired_damaged(now - 1));
    assert!(state.expire_damaged(now - 1));
    state.damaged.push(entry(now + DAMAGED_FILE_KEPT_SECS));
    assert!(state.expire_damaged(now + DAMAGED_FILE_KEPT_SECS));
    assert!(state.damaged.is_empty());
}

/// Security analysis round 3: an acknowledgement whose state write fails
/// loses nothing; the next one sets the key aside as the first would have.
#[cfg(unix)]
#[test]
fn a_failed_acknowledgement_write_keeps_the_word_of_damage() {
    use std::os::unix::fs::PermissionsExt;

    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let plaintext = pattern(20_000);
    let sealed = send(&mut a, CHAT_X, "f.bin", &plaintext);
    let damaged = damaged_copy(&b, &sealed, "d.fuzz", true);
    let mut ticket = received(&mut b, &damaged);
    assert_eq!(
        run(&mut ticket, &b.path("damaged.out")).err(),
        Some(CoreError::Corrupt)
    );
    let receipt = ticket.receipt().unwrap();
    let root = b.dir.join(crate::store::STORE_SUBDIR);
    fs::set_permissions(&root, fs::Permissions::from_mode(0o500)).unwrap();
    let first = b.core.acknowledge(CHAT_X.into(), receipt.clone());
    fs::set_permissions(&root, fs::Permissions::from_mode(0o700)).unwrap();
    assert_eq!(first, Err(CoreError::Io));
    let state = b.core.opened().unwrap().load_state(CHAT_X).unwrap();
    assert_eq!((state.pending.len(), state.damaged.len()), (1, 0));

    b.core.acknowledge(CHAT_X.into(), receipt.clone()).unwrap();
    let state = b.core.opened().unwrap().load_state(CHAT_X).unwrap();
    assert_eq!((state.pending.len(), state.damaged.len()), (0, 1));
    // Any number of times, as before.
    b.core.acknowledge(CHAT_X.into(), receipt).unwrap();
    let mut ticket = received(&mut b, &sealed);
    let output = b.path("late.out");
    run(&mut ticket, &output).unwrap();
    assert_eq!(fs::read(&output).unwrap(), plaintext);
}

/// Security analysis round 3: the kept container is synced before its key
/// message is spent; one that cannot be synced spends nothing.
#[cfg(unix)]
#[test]
fn a_container_that_cannot_be_synced_spends_nothing() {
    use std::os::unix::fs::PermissionsExt;

    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let plaintext = pattern(20_000);
    let sealed = send(&mut a, CHAT_X, "f.bin", &plaintext);
    let folder = b.path("kept");
    fs::create_dir(&folder).unwrap();
    let copy = folder.join("f.bin.fuzz");
    fs::copy(&sealed, &copy).unwrap();
    // The folder can be searched but not opened: its entry cannot be synced.
    fs::set_permissions(&folder, fs::Permissions::from_mode(0o300)).unwrap();
    let refused = b
        .core
        .prepare_file_receive_kept(
            CHAT_X.into(),
            copy.to_string_lossy().into_owned(),
            TAG.into(),
        )
        .err();
    fs::set_permissions(&folder, fs::Permissions::from_mode(0o700)).unwrap();
    assert_eq!(refused, Some(CoreError::Io));
    assert!(b.core.pending_items(CHAT_X.into()).unwrap().is_empty());

    let mut ticket = received(&mut b, &copy);
    let output = b.path("f.out");
    run(&mut ticket, &output).unwrap();
    assert_eq!(fs::read(&output).unwrap(), plaintext);
    crate::api::files::sync_kept_file(copy.to_string_lossy().into_owned()).unwrap();
    assert_eq!(
        crate::api::files::sync_kept_file(b.path("missing").to_string_lossy().into_owned()),
        Err(CoreError::Io)
    );
}
