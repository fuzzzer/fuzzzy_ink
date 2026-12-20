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
