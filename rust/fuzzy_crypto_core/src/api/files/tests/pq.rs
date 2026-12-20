//! Protected file containers `0x0A` end to end (PQ_LAYER.md §5.4, §9.5).

use super::*;
use crate::api::formats::file_is_protected;

/// A's next message offers a re-key, B answers: B's next file carries the
/// answer's ciphertext (the longest header there is).
fn b_has_an_answer_pending(a: &mut Device, b: &mut Device) {
    a.core
        .opened_mut()
        .unwrap()
        .with_state_mut(CHAT_X, |state| {
            state.pq_mut()?.since_epoch = crate::pq::PQ_REKEY_AFTER_INVITER;
            Ok(())
        })
        .unwrap();
    let offer = a.core.encrypt_text(CHAT_X.into(), "offer".into()).unwrap();
    b.core.decrypt_text(CHAT_X.into(), offer).unwrap();
    let on_b = b.core.opened().unwrap().load_state(CHAT_X).unwrap();
    assert_eq!(on_b.pq().unwrap().epoch, 2);
    assert!(on_b.pq().unwrap().answer.is_some());
}

#[test]
fn file_roundtrip_in_a_protected_chat() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);

    let plaintext = pattern(300_017);
    let sealed = send(&mut a, CHAT_X, "report.pdf", &plaintext);
    let bytes = fs::read(&sealed).unwrap();
    assert_eq!(&bytes[..6], &[0x46, 0x55, 0x5A, 0x5A, 0x01, 0x0A]);
    assert_eq!(bytes[29], 0, "no ciphertext attached");
    assert!(file_is_protected(sealed.to_string_lossy().into_owned()).unwrap());
    let header = crate::files::peek_header(&sealed).unwrap();
    assert!(matches!(header.key_mode, FileKeyMode::Protected { .. }));

    let before = b.state_bytes(CHAT_X);
    let mut ticket = b
        .core
        .prepare_file_receive(CHAT_X.into(), sealed.to_string_lossy().into_owned())
        .unwrap();
    assert_ne!(
        b.state_bytes(CHAT_X),
        before,
        "the state is saved before the key leaves"
    );
    assert_eq!(ticket.original_name(), "report.pdf");
    let output = b.path("report.out");
    run(&mut ticket, &output).unwrap();
    assert_eq!(fs::read(&output).unwrap(), plaintext);
    assert_eq!(
        b.core
            .prepare_file_receive(CHAT_X.into(), sealed.to_string_lossy().into_owned())
            .err(),
        Some(CoreError::Replay)
    );

    // A file that carries a re-key answer: the 1150-byte slot region.
    b_has_an_answer_pending(&mut a, &mut b);
    let sealed = send(&mut b, CHAT_X, "back.bin", &pattern(5000));
    let header_bytes = crate::files::peek_header(&sealed)
        .unwrap()
        .encode()
        .unwrap();
    assert_eq!(header_bytes[29], 1, "KEM_CT set");
    assert!(header_bytes.len() > 1150 + 2 + 18);
    let mut ticket = a
        .core
        .prepare_file_receive(CHAT_X.into(), sealed.to_string_lossy().into_owned())
        .unwrap();
    let output = a.path("back.out");
    run(&mut ticket, &output).unwrap();
    assert_eq!(fs::read(&output).unwrap(), pattern(5000));
    let on_a = a.core.opened().unwrap().load_state(CHAT_X).unwrap();
    assert_eq!(
        on_a.pq().unwrap().epoch,
        2,
        "the file's answer installed the epoch"
    );

    // A protected header moved onto other chunks fails at chunk 0.
    let first = send(&mut a, CHAT_X, "one.bin", &pattern(2000));
    let second = send(&mut a, CHAT_X, "two.bin", &pattern(2000));
    let first_bytes = fs::read(&first).unwrap();
    let second_bytes = fs::read(&second).unwrap();
    let first_len = crate::files::peek_header(&first)
        .unwrap()
        .encode()
        .unwrap()
        .len();
    let second_len = crate::files::peek_header(&second)
        .unwrap()
        .encode()
        .unwrap()
        .len();
    let mut spliced = first_bytes[..first_len].to_vec();
    spliced.extend_from_slice(&second_bytes[second_len..]);
    let spliced_path = b.path("spliced.fuzz");
    fs::write(&spliced_path, spliced).unwrap();
    let mut ticket = b
        .core
        .prepare_file_receive(CHAT_X.into(), spliced_path.to_string_lossy().into_owned())
        .unwrap();
    let output = b.path("spliced.out");
    assert_eq!(run(&mut ticket, &output), Err(CoreError::Corrupt));
    assert_absent(&output);
}

#[test]
fn kept_file_reopens() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair(&mut a, &mut b, CHAT_X);
    let plaintext = pattern(70_000);
    let (kept, kept_key) = receive_and_keep(&mut a, &mut b, "kept.bin", &plaintext);
    assert_eq!(fs::read(&kept).unwrap()[5], 0x0A);
    let before = b.state_bytes(CHAT_X);
    for round in 0..2 {
        let mut ticket = b
            .core
            .reopen_kept_file(
                CHAT_X.into(),
                kept.to_string_lossy().into_owned(),
                kept_key.clone(),
            )
            .unwrap();
        let output = b.path(&format!("again-{round}"));
        run(&mut ticket, &output).unwrap();
        assert_eq!(fs::read(&output).unwrap(), plaintext);
    }
    assert_eq!(
        b.state_bytes(CHAT_X),
        before,
        "reopening touches no ratchet"
    );
}
