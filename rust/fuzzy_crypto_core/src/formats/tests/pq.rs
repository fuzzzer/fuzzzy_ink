//! The post-quantum wire formats (PQ_LAYER.md §5).

use super::super::*;

const CHAT: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";

fn v3(pq: InnerPq, secret: Option<[u8; 32]>) -> InnerHeader {
    InnerHeader {
        chat_id: CHAT.into(),
        sender_ed25519: [1; 32],
        recipient_ed25519: [2; 32],
        direction: Direction::AToB,
        counter: COUNTER_CAP_FLAG | 7,
        content_type: ContentType::Text,
        pictures_secret: secret,
        pq: Some(pq),
        body: b"hi".to_vec(),
    }
}

fn slot() -> Option<InnerSlot> {
    Some(InnerSlot {
        epoch: 2,
        n: 9,
        since: 4,
    })
}

fn offer() -> Option<InnerOffer> {
    Some(InnerOffer {
        epoch: 3,
        ek: vec![0x11; KEM_EK_LEN],
    })
}

/// Offset of the flags byte in a version 3 header with the 36-byte chat id.
const FLAGS_AT: usize = 1 + 1 + 36 + 32 + 32 + 1 + 8 + 1;

#[test]
fn inner_v3_flag_rules() {
    // Every allowed combination round-trips, fields in the fixed order.
    for secret in [None, Some([0x77; 32])] {
        for slot in [None, slot()] {
            for answer in [None, Some([0x33; 32])] {
                for offer in [None, offer()] {
                    if answer.is_some() && slot.is_none() {
                        continue;
                    }
                    let header = v3(
                        InnerPq {
                            slot,
                            answer_ct_hash: answer,
                            offer: offer.clone(),
                        },
                        secret,
                    );
                    let bytes = header.encode().unwrap();
                    assert_eq!(bytes[0], INNER_VERSION_PQ);
                    let flags = u8::from(secret.is_some())
                        | u8::from(slot.is_some()) << 1
                        | u8::from(offer.is_some()) << 2
                        | u8::from(answer.is_some()) << 3;
                    assert_eq!(bytes[FLAGS_AT], flags);
                    assert_eq!(InnerHeader::decode(&bytes).unwrap(), header);
                }
            }
        }
    }
    let honest = v3(
        InnerPq {
            slot: slot(),
            answer_ct_hash: None,
            offer: None,
        },
        None,
    );
    let bytes = honest.encode().unwrap();
    assert_eq!(bytes.len(), 133 + 2, "133 bytes before the body (§5.5)");
    // Unknown flag bits.
    for bit in 4..8 {
        let mut bad = bytes.clone();
        bad[FLAGS_AT] |= 1 << bit;
        assert_eq!(
            InnerHeader::decode(&bad),
            Err(CoreError::Corrupt),
            "bit {bit}"
        );
    }
    // ANSWER without SLOT (whatever follows).
    let mut bad = v3(InnerPq::default(), None).encode().unwrap();
    bad[FLAGS_AT] |= 1 << 3;
    assert_eq!(InnerHeader::decode(&bad), Err(CoreError::Corrupt));
    // The counter must carry the flag and not bit 63.
    for counter in [7u64, COUNTER_CAP_FLAG | 1 << 63 | 7] {
        let mut header = honest.clone();
        header.counter = counter;
        assert_eq!(header.encode(), Err(CoreError::Corrupt));
        let mut bad = bytes.clone();
        bad[FLAGS_AT - 9..FLAGS_AT - 1].copy_from_slice(&counter.to_be_bytes());
        assert_eq!(
            InnerHeader::decode(&bad),
            Err(CoreError::Corrupt),
            "{counter:x}"
        );
    }
    // No handshake content in version 3.
    let mut header = honest.clone();
    header.content_type = ContentType::Handshake;
    assert_eq!(header.encode(), Err(CoreError::Corrupt));
    let mut bad = bytes.clone();
    bad[FLAGS_AT - 1] = 0x00;
    assert_eq!(InnerHeader::decode(&bad), Err(CoreError::Corrupt));
    // Truncated or extended.
    assert_eq!(
        InnerHeader::decode(&bytes[..bytes.len() - 1]),
        Err(CoreError::Corrupt)
    );
    let mut longer = bytes.clone();
    longer.push(0);
    assert_eq!(InnerHeader::decode(&longer), Err(CoreError::Corrupt));
    // An offer key of the wrong length never encodes.
    let mut header = honest.clone();
    header.pq.as_mut().unwrap().offer = Some(InnerOffer {
        epoch: 3,
        ek: vec![0; KEM_EK_LEN - 1],
    });
    assert_eq!(header.encode(), Err(CoreError::Corrupt));
    // Versions 1 and 2 still decode as before, flag or not.
    let mut old = honest.clone();
    old.pq = None;
    let old_bytes = old.encode().unwrap();
    assert_eq!(old_bytes[0], INNER_VERSION);
    assert_eq!(InnerHeader::decode(&old_bytes).unwrap(), old);
}

#[test]
fn protected_message_and_file_header_layouts() {
    let slot = PqSlot {
        epoch: 1,
        n: 0,
        nonce: [0xe5; 24],
        kem_ct: None,
    };
    let message = ProtectedMessage {
        slot: slot.clone(),
        sealed: vec![0x5e; 18],
    };
    let bytes = message.encode().unwrap();
    assert_eq!(bytes.len(), 39 + 18);
    assert_eq!(&bytes[..7], &[0x46, 0x55, 0x5A, 0x5A, 0x01, 0x07, 0x00]);
    let (decoded, aad) = ProtectedMessage::decode(&bytes).unwrap();
    assert_eq!(decoded, message);
    assert_eq!(aad, bytes[..39]);
    assert_eq!(
        ProtectedMessage::decode(&bytes[..bytes.len() - 1]).map(|_| ()),
        Err(CoreError::Corrupt),
        "fewer than 18 sealed bytes"
    );
    let with_ct = PqSlot {
        kem_ct: Some(vec![0xc7; KEM_CT_LEN]),
        ..slot.clone()
    };
    let bytes = ProtectedMessage {
        slot: with_ct.clone(),
        sealed: vec![0; 20],
    }
    .encode()
    .unwrap();
    assert_eq!(bytes.len(), 1127 + 20);
    assert_eq!(bytes[6], 0x01);

    let header = FileHeader {
        chunk_size: CHUNK_SIZE,
        nonce_prefix: [0x90; 19],
        key_mode: FileKeyMode::Protected {
            slot: with_ct,
            sealed: vec![0xab; 100],
        },
    };
    let bytes = header.encode().unwrap();
    assert_eq!(bytes[5], PROTECTED_FILE_TYPE);
    assert_eq!(bytes.len(), 1150 + 2 + 100);
    let (decoded, len) = FileHeader::decode(&bytes).unwrap();
    assert_eq!((decoded, len), (header, bytes.len()));
    // The longest header the decoder may meet.
    let longest = FileHeader {
        chunk_size: CHUNK_SIZE,
        nonce_prefix: [0; 19],
        key_mode: FileKeyMode::Protected {
            slot: PqSlot {
                kem_ct: Some(vec![0; KEM_CT_LEN]),
                ..slot
            },
            sealed: vec![0; u16::MAX as usize],
        },
    };
    assert_eq!(longest.encode().unwrap().len(), 66_687);
}
