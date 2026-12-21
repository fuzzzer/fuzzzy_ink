//! Recognising protected and classical blobs (PQ_LAYER.md §9.6, §16).

use std::fs;

use crate::api::formats::{
    blob_is_protected, blob_type_of, file_is_protected, invitation_carries_pictures,
    invitation_is_protected, peek_chat_id, BlobType, PeekKind,
};
use crate::error::CoreError;
use crate::pq::tests::support::*;

fn pair_classical_devices(inviter: &mut Device, accepter: &mut Device, chat_id: &str) {
    let invitation = inviter
        .core
        .create_classical_invitation(chat_id.into())
        .unwrap();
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
fn peek_finds_the_chat_of_a_protected_message_without_writing() {
    let mut a = Device::new();
    let mut b = Device::new();
    let mut c = Device::new();
    pair_devices(&mut a, &mut b, CHAT_X);
    pair_devices(&mut a, &mut c, CHAT_Y);
    let from_b = b.send(CHAT_X, "for x");
    let from_c = c.send(CHAT_Y, "for y");
    assert!(blob_is_protected(from_b.clone()).unwrap());
    let (x_before, y_before) = (a.state_bytes(CHAT_X), a.state_bytes(CHAT_Y));
    for order in [[CHAT_X, CHAT_Y], [CHAT_Y, CHAT_X]] {
        let chats: Vec<String> = order.iter().map(|id| id.to_string()).collect();
        let peek = a.core.peek_pasted(from_b.clone(), chats.clone()).unwrap();
        assert_eq!(
            (peek.kind, peek.chat_id.as_deref()),
            (PeekKind::Message, Some(CHAT_X))
        );
        let peek = a.core.peek_pasted(from_c.clone(), chats).unwrap();
        assert_eq!(
            (peek.kind, peek.chat_id.as_deref()),
            (PeekKind::Message, Some(CHAT_Y))
        );
    }
    assert_eq!(a.state_bytes(CHAT_X), x_before);
    assert_eq!(a.state_bytes(CHAT_Y), y_before);
    assert_eq!(a.recv(CHAT_X, &from_b).as_deref(), Ok("for x"));

    // A protected file is routed the same way, read-only.
    let input = b.dir.join("photo.jpg");
    fs::write(&input, b"pixels").unwrap();
    let mut ticket = b
        .core
        .prepare_file_send(CHAT_X.into(), input.to_string_lossy().into_owned())
        .unwrap();
    let container = b.dir.join("photo.fuzz");
    crate::api::files::run_ticket(
        &mut ticket,
        &container,
        &std::sync::atomic::AtomicU8::new(crate::files::JOB_RUNNING),
        &mut |_| {},
    )
    .unwrap();
    let path = container.to_string_lossy().into_owned();
    assert!(file_is_protected(path.clone()).unwrap());
    let before = a.state_bytes(CHAT_X);
    let peek = a
        .core
        .peek_file(path, vec![CHAT_Y.into(), CHAT_X.into()])
        .unwrap();
    assert_eq!(
        (peek.kind, peek.chat_id.as_deref()),
        (PeekKind::ChatFile, Some(CHAT_X))
    );
    assert_eq!(a.state_bytes(CHAT_X), before);
}

#[test]
fn old_types_still_peek_and_decode() {
    let mut a = Device::new();
    let mut b = Device::new();
    // A classical chat whose partner never upgrades (both send as 1.1.7).
    as_old(|| pair_classical_devices(&mut a, &mut b, CHAT_X));
    let invitation_06 = a.core.current_invitation(CHAT_X.into()).unwrap();
    let acceptance_02 = b.core.current_acceptance(CHAT_X.into()).unwrap();
    assert!(!invitation_is_protected(invitation_06.clone()).unwrap());
    assert!(invitation_carries_pictures(invitation_06.clone()).unwrap());
    assert_eq!(blob_type_of(invitation_06.clone()), BlobType::Invitation);
    assert_eq!(blob_type_of(acceptance_02.clone()), BlobType::Acceptance);
    assert_eq!(peek_chat_id(acceptance_02.clone()).unwrap(), CHAT_X);
    let message_03 = as_old(|| b.send(CHAT_X, "classical"));
    assert!(!blob_is_protected(message_03.clone()).unwrap());
    assert_eq!(blob_type_of(message_03.clone()), BlobType::Message);
    let peek = a
        .core
        .peek_pasted(message_03.clone(), vec![CHAT_X.into()])
        .unwrap();
    assert_eq!(
        (peek.kind, peek.chat_id.as_deref()),
        (PeekKind::Message, Some(CHAT_X))
    );
    assert_eq!(a.recv(CHAT_X, &message_03).as_deref(), Ok("classical"));
    // Already opened: a classical message is still routed (Olm knows it).
    let peek = a.core.peek_pasted(message_03, vec![CHAT_X.into()]).unwrap();
    assert_eq!(peek.chat_id.as_deref(), Some(CHAT_X));

    // The new types.
    let mut c = Device::new();
    let invitation_08 = c.core.create_invitation(CHAT_Y.into()).unwrap();
    assert!(invitation_is_protected(invitation_08.clone()).unwrap());
    assert!(invitation_carries_pictures(invitation_08.clone()).unwrap());
    assert_eq!(blob_type_of(invitation_08.clone()), BlobType::Invitation);
    assert_eq!(peek_chat_id(invitation_08.clone()).unwrap(), CHAT_Y);
    let mut d = Device::new();
    let acceptance_09 = d
        .core
        .accept_invitation(CHAT_Y.into(), invitation_08.clone())
        .unwrap();
    assert_eq!(blob_type_of(acceptance_09.clone()), BlobType::Acceptance);
    assert_eq!(peek_chat_id(acceptance_09.clone()).unwrap(), CHAT_Y);
    let peek = c.core.peek_pasted(acceptance_09.clone(), vec![]).unwrap();
    assert_eq!(
        (peek.kind, peek.chat_id.as_deref()),
        (PeekKind::Acceptance, Some(CHAT_Y))
    );
    c.core
        .check_acceptance(CHAT_Y.into(), acceptance_09.clone())
        .unwrap();

    // Wrong kinds.
    assert_eq!(
        invitation_is_protected(acceptance_09.clone()),
        Err(CoreError::UnsupportedFormat)
    );
    assert_eq!(
        blob_is_protected(invitation_08),
        Err(CoreError::UnsupportedFormat)
    );
    assert_eq!(
        file_is_protected(a.dir.join("missing").to_string_lossy().into_owned()),
        Err(CoreError::Io)
    );
    let not_a_container = a.dir.join("text.fuzz");
    fs::write(
        &not_a_container,
        crate::formats::decode_text(&acceptance_09).unwrap(),
    )
    .unwrap();
    assert_eq!(
        file_is_protected(not_a_container.to_string_lossy().into_owned()),
        Err(CoreError::UnsupportedFormat)
    );
}

/// A protected file container made by `from` on `chat`, as a path.
fn protected_file(from: &mut Device, chat: &str, name: &str) -> String {
    let input = from.dir.join(name);
    fs::write(&input, b"pixels").unwrap();
    let mut ticket = from
        .core
        .prepare_file_send(chat.into(), input.to_string_lossy().into_owned())
        .unwrap();
    let container = from.dir.join(format!("{name}.fuzz"));
    crate::api::files::run_ticket(
        &mut ticket,
        &container,
        &std::sync::atomic::AtomicU8::new(crate::files::JOB_RUNNING),
        &mut |_| {},
    )
    .unwrap();
    container.to_string_lossy().into_owned()
}

/// Security analysis round 1: a protected message or file that was already
/// opened, or is too old, read as "damaged" because peek named no chat.
#[test]
fn peek_names_the_chat_of_a_protected_blob_opened_before() {
    let mut a = Device::new();
    let mut b = Device::new();
    let mut c = Device::new();
    pair_devices(&mut a, &mut b, CHAT_X);
    pair_devices(&mut a, &mut c, CHAT_Y);
    let chats = vec![CHAT_Y.to_string(), CHAT_X.to_string()];
    let from_b = b.send(CHAT_X, "opened once");
    assert_eq!(a.recv(CHAT_X, &from_b).as_deref(), Ok("opened once"));
    let peek = a.core.peek_pasted(from_b.clone(), chats.clone()).unwrap();
    assert_eq!(
        (peek.kind, peek.chat_id.as_deref(), peek.unplaced),
        (PeekKind::Message, Some(CHAT_X), None)
    );
    assert_eq!(a.recv(CHAT_X, &from_b), Err(CoreError::Replay));
    // Survives a lock and unlock (the fingerprint is in the state file).
    a.reopen();
    let peek = a.core.peek_pasted(from_b.clone(), chats.clone()).unwrap();
    assert_eq!(peek.chat_id.as_deref(), Some(CHAT_X));

    // A protected file received once, chosen again.
    let path = protected_file(&mut b, CHAT_X, "photo.jpg");
    a.core
        .prepare_file_receive(CHAT_X.into(), path.clone())
        .unwrap();
    let peek = a.core.peek_file(path.clone(), chats.clone()).unwrap();
    assert_eq!(
        (peek.kind, peek.chat_id.as_deref(), peek.unplaced),
        (PeekKind::ChatFile, Some(CHAT_X), None)
    );
    assert_eq!(
        a.core.prepare_file_receive(CHAT_X.into(), path).map(|_| ()),
        Err(CoreError::Replay)
    );
}

#[test]
fn peek_only_names_a_chat_for_the_exact_bytes_it_opened() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair_devices(&mut a, &mut b, CHAT_X);
    let chats = vec![CHAT_X.to_string()];
    let from_b = b.send(CHAT_X, "opened once");
    a.recv(CHAT_X, &from_b).unwrap();
    let mut blob = crate::formats::decode_text(&from_b).unwrap();
    let last = blob.len() - 1;
    blob[last] ^= 1; // the tag
    let changed = crate::formats::encode_text(&blob);
    let peek = a.core.peek_pasted(changed, chats.clone()).unwrap();
    assert_eq!(peek.chat_id, None, "not attributed");
    assert_eq!(
        peek.unplaced,
        Some(CoreError::Replay),
        "the clear index is used"
    );
    // A blob of a chat nobody here has, at a fresh index, places nowhere.
    let mut d = Device::new();
    let mut e = Device::new();
    pair_devices(&mut d, &mut e, CHAT_X);
    let mut foreign = String::new();
    for _ in 0..5 {
        foreign = e.send(CHAT_X, "someone else's, at a fresh index");
    }
    let fresh = b.send(CHAT_X, "fresh, unread");
    let peek = a.core.peek_pasted(foreign, chats.clone()).unwrap();
    assert_eq!((peek.chat_id, peek.unplaced), (None, None));
    let peek = a.core.peek_pasted(fresh, chats).unwrap();
    assert_eq!(peek.chat_id.as_deref(), Some(CHAT_X));
}

#[test]
fn peek_says_too_old_for_a_protected_message_behind_the_window() {
    let mut a = Device::new();
    let mut b = Device::new();
    pair_devices(&mut a, &mut b, CHAT_X);
    let chats = vec![CHAT_X.to_string()];
    let old = b.send(CHAT_X, "never opened");
    let mut newest = String::new();
    for _ in 0..70 {
        newest = b.send(CHAT_X, "newer");
    }
    a.recv(CHAT_X, &newest).unwrap();
    let peek = a.core.peek_pasted(old.clone(), chats).unwrap();
    assert_eq!(
        (peek.kind, peek.chat_id, peek.unplaced),
        (PeekKind::Message, None, Some(CoreError::TooOld))
    );
    assert_eq!(a.recv(CHAT_X, &old), Err(CoreError::TooOld));
}
