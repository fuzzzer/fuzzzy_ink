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
