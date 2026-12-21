//! Byte-exact test vectors for `documents/security/PROTOCOL.md` (F5-1).
//!
//! Every vector is built from fixed inputs — seeds, keys, salts, nonces, chat
//! id, text — through the same code paths production uses, with the
//! randomness injected via the crate's `*_with` hooks. The files live in
//! `documents/security/vectors/` next to the specification:
//!
//! * `<name>.hex`  — the bytes, lowercase hex, 32 bytes per line (`xxd -r -p`);
//! * `<name>.txt`  — the paste-able `Fuzz/` text where the vector is a wire blob;
//! * `<name>.json` — every input the vector was built from.
//!
//! [`committed_vectors_match`] runs in every `cargo test` and fails when the
//! codec, a constant or a crate drifts from what is committed. To (re)write the
//! files run `FUZZY_WRITE_VECTORS=1 cargo test --locked vectors::write_vectors`;
//! that test also proves a second generation is byte-identical.
//!
//! Only test-only paths know the fixed secrets here; nothing in this module is
//! reachable from the FFI (`rust_input: crate::api`) or from a release build.

use std::collections::BTreeSet;
use std::fs;
use std::path::{Path, PathBuf};
use std::sync::atomic::AtomicU8;

use serde_json::{json, Value};
use vodozemac::olm::Account;
use vodozemac::{Curve25519PublicKey, Curve25519SecretKey};
use zeroize::Zeroizing;

use crate::files::{self, FileSetup, JOB_RUNNING};
use crate::formats::{
    encode_text, Acceptance, ContentType, Direction, FileHeader, FileKeyBody, FileKeyMode,
    InnerHeader, Message, OlmType, CHUNK_SIZE, MIN_CHUNK_SIZE, SIGNATURE_LEN,
};
use crate::master;
use crate::pairing;
use crate::passwords;
use crate::safety;
use crate::state::{serialize_exact, ChatState, Role};
use crate::store::{self, test_support::temp_dir, ARGON2_PARAMS};
use crate::vault;

/// Where the vectors live, relative to the crate: `<repo>/documents/security/vectors`.
const VECTORS_DIR: &str = "../../documents/security/vectors";
const WRITE_ENV: &str = "FUZZY_WRITE_VECTORS";
/// State and blobs written by the published 1.1.7 build (`published_state.rs`):
/// evidence of what an older build saved, never produced by this generator.
const PUBLISHED_FIXTURE_DIR: &str = "published_1_1_7";
/// An excerpt of the NIST ACVP ML-KEM-768 vectors: evidence, never produced
/// by this generator (checked by [`mlkem768_matches_nist_acvp`]).
const ACVP_FIXTURE_DIR: &str = "nist_acvp_ml_kem_768";

const CHAT_ID: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";
const PASSWORD: &[u8] = b"pw";
const SALT_11: [u8; 16] = [0x11; 16];
const NONCE_22: [u8; 24] = [0x22; 24];
const NONCE_44: [u8; 24] = [0x44; 24];
const STORE_KEY_33: [u8; 32] = [0x33; 32];
/// A chat's history key (F2-12) — random in production, fixed here.
const HISTORY_KEY_55: [u8; 32] = [0x55; 32];
/// The store (or vault) key wrapped under the master key `STORE_KEY_33`.
const STORE_KEY_66: [u8; 32] = [0x66; 32];
/// A history row's binding: direction byte (sent) ‖ the row's blob text.
const LOCAL_ROW: &[u8] = b"\x01Fuzz/RlVaWgEDAd6tvu8";
const FILE_KEY_42: [u8; 32] = [0x42; 32];
const NONCE_PREFIX_90: [u8; 19] = [
    0x90, 0x91, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0x9b, 0x9c, 0x9d, 0x9e, 0x9f,
    0xa0, 0xa1, 0xa2,
];
const SALT_A0: [u8; 16] = [
    0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab, 0xac, 0xad, 0xae, 0xaf,
];
/// A's account: Ed25519 seed, Curve25519 identity secret, one-time-key secret.
const A_SEEDS: (u8, u8, u8) = (0x01, 0x02, 0x03);
/// B's account: Ed25519 seed, Curve25519 identity secret (no one-time key).
const B_SEEDS: (u8, u8) = (0x04, 0x05);
/// Stands in for vodozemac's pre-key message, whose bytes are randomised.
const PREKEY_PLACEHOLDER: [u8; 5] = [0xa1, 0xa2, 0xa3, 0xa4, 0xa5];
const OLM_BODY_PLACEHOLDER: [u8; 4] = [0xde, 0xad, 0xbe, 0xef];
const FILE_OLM_BODY_PLACEHOLDER: [u8; 3] = [0xf1, 0xf2, 0xf3];
/// The inviter's safety-pictures secret `r` — random in production, fixed here.
const PICTURES_SECRET_77: [u8; 32] = [0x77; 32];
const SAFETY_KEY_A: [u8; 32] = {
    let mut key = [0u8; 32];
    let mut i = 0;
    while i < 32 {
        key[i] = i as u8;
        i += 1;
    }
    key
};
const SAFETY_KEY_B: [u8; 32] = {
    let mut key = [0u8; 32];
    let mut i = 0;
    while i < 32 {
        key[i] = 0xff - i as u8;
        i += 1;
    }
    key
};

/// One vector: its bytes and/or text, the inputs it was built from, and an
/// optional extra output file (the state file's decrypted body).
struct Vector {
    name: &'static str,
    bytes: Option<Vec<u8>>,
    text: Option<String>,
    inputs: Value,
    extra: Option<(String, Vec<u8>)>,
}

impl Vector {
    fn bytes(name: &'static str, bytes: Vec<u8>, inputs: Value) -> Self {
        Self {
            name,
            bytes: Some(bytes),
            text: None,
            inputs,
            extra: None,
        }
    }

    fn blob(name: &'static str, bytes: Vec<u8>, inputs: Value) -> Self {
        let text = encode_text(&bytes);
        Self {
            name,
            bytes: Some(bytes),
            text: Some(text),
            inputs,
            extra: None,
        }
    }

    /// Every file this vector owns, with its exact content.
    fn files(&self) -> Vec<(String, Vec<u8>)> {
        let mut files = Vec::new();
        if let Some(bytes) = &self.bytes {
            files.push((format!("{}.hex", self.name), hex_lines(bytes)));
        }
        if let Some(text) = &self.text {
            files.push((
                format!("{}.txt", self.name),
                format!("{text}\n").into_bytes(),
            ));
        }
        let mut inputs = serde_json::to_string_pretty(&self.inputs).expect("json inputs");
        inputs.push('\n');
        files.push((format!("{}.json", self.name), inputs.into_bytes()));
        if let Some((name, content)) = &self.extra {
            files.push((name.clone(), content.clone()));
        }
        files
    }
}

// ---------------------------------------------------------------------------
// Fixed accounts (vodozemac has no "from seed" constructor; its pickle is serde)
// ---------------------------------------------------------------------------

/// An account rebuilt from fixed secrets through the pickle's serde form
/// (`Ed25519KeypairPickle` = `SecretKeys::Normal(32 B)`, `Curve25519KeypairPickle`
/// = 32 B, one-time keys keyed by id) — the F2-3 fixed-key golden's trick.
fn fixed_account(signing: u8, dh: u8, one_time: Option<u8>) -> Account {
    let (next_key_id, private_keys) = match one_time {
        Some(seed) => (1, json!({ "0": vec![seed; 32] })),
        None => (0, json!({})),
    };
    let pickle = json!({
        "signing_key": { "Normal": vec![signing; 32] },
        "diffie_hellman_key": vec![dh; 32],
        "one_time_keys": {
            "next_key_id": next_key_id,
            "public_keys": {},
            "private_keys": private_keys,
        },
        "fallback_keys": { "key_id": 0, "fallback_key": null, "previous_fallback_key": null }
    });
    Account::from_pickle(serde_json::from_value(pickle).expect("account pickle"))
}

fn account_a() -> (Account, Curve25519PublicKey) {
    let (signing, dh, one_time) = A_SEEDS;
    let account = fixed_account(signing, dh, Some(one_time));
    let one_time_key = Curve25519PublicKey::from(&Curve25519SecretKey::from_slice(&[one_time; 32]));
    (account, one_time_key)
}

fn account_b() -> Account {
    let (signing, dh) = B_SEEDS;
    fixed_account(signing, dh, None)
}

fn ed25519(account: &Account) -> [u8; 32] {
    *account.ed25519_key().as_bytes()
}

// ---------------------------------------------------------------------------
// The vectors
// ---------------------------------------------------------------------------

fn all_vectors() -> Vec<Vector> {
    let (a, a_one_time_key) = account_a();
    let b = account_b();
    let a_ed = ed25519(&a);
    let b_ed = ed25519(&b);
    let argon2 = json!({
        "algorithm": "Argon2id v0x13",
        "m_cost_kib": ARGON2_PARAMS.m_cost,
        "t_cost": ARGON2_PARAMS.t_cost,
        "p_cost": ARGON2_PARAMS.p_cost,
        "output_len": 32,
    });

    let mut vectors = Vec::new();

    // --- pairing blobs ------------------------------------------------------

    let invitation =
        pairing::invitation_blob(&a, CHAT_ID, a_one_time_key, None, None).expect("invitation");
    vectors.push(Vector::blob(
        "invitation",
        invitation.clone(),
        json!({
            "chat_id": CHAT_ID,
            "a_ed25519_seed": hex(&[A_SEEDS.0; 32]),
            "a_curve25519_secret": hex(&[A_SEEDS.1; 32]),
            "a_one_time_key_secret": hex(&[A_SEEDS.2; 32]),
            "derived": {
                "a_curve25519": hex(&a.curve25519_key().to_bytes()),
                "a_ed25519": hex(&a_ed),
                "a_one_time_key": hex(&a_one_time_key.to_bytes()),
            },
            "signature": "Ed25519(a_ed25519_seed) over bytes[0 .. len-64], envelope included",
        }),
    ));

    let pictures_commit = safety::pictures_commit(CHAT_ID, &a_ed, &PICTURES_SECRET_77);
    vectors.push(Vector::blob(
        "invitation_committed",
        pairing::invitation_blob(&a, CHAT_ID, a_one_time_key, Some(pictures_commit), None)
            .expect("committed invitation"),
        json!({
            "chat_id": CHAT_ID,
            "a_ed25519_seed": hex(&[A_SEEDS.0; 32]),
            "a_curve25519_secret": hex(&[A_SEEDS.1; 32]),
            "a_one_time_key_secret": hex(&[A_SEEDS.2; 32]),
            "type": "0x06 (invitation with the safety-pictures commitment)",
            "pictures_secret": hex(&PICTURES_SECRET_77),
            "pictures_commit": hex(&pictures_commit),
            "commit": "SHA-256(\"FUZZZYINK_PICTURES_COMMIT_V2\" | 0x00 | chat_id | 0x00 | a_ed25519 | pictures_secret)",
            "signature": "Ed25519(a_ed25519_seed) over bytes[0 .. len-64], envelope included",
        }),
    ));

    let mut acceptance = Acceptance {
        chat_id: CHAT_ID.to_string(),
        b_curve25519: b.curve25519_key().to_bytes(),
        b_ed25519: b_ed,
        kem_ct: None,
        prekey_msg: PREKEY_PLACEHOLDER.to_vec(),
        signature: [0; SIGNATURE_LEN],
    };
    acceptance.signature = b
        .sign(acceptance.to_be_signed().expect("acceptance tbs"))
        .to_bytes();
    vectors.push(Vector::blob(
        "acceptance",
        acceptance.encode().expect("acceptance"),
        json!({
            "chat_id": CHAT_ID,
            "b_ed25519_seed": hex(&[B_SEEDS.0; 32]),
            "b_curve25519_secret": hex(&[B_SEEDS.1; 32]),
            "derived": {
                "b_curve25519": hex(&b.curve25519_key().to_bytes()),
                "b_ed25519": hex(&b_ed),
            },
            "prekey_msg": hex(&PREKEY_PLACEHOLDER),
            "prekey_msg_note": "placeholder — a real pre-key message is vodozemac's randomised \
                                output (282 bytes for the 116-byte handshake plaintext)",
            "signature": "Ed25519(b_ed25519_seed) over bytes[0 .. len-64], envelope included",
        }),
    ));

    vectors.push(Vector::blob(
        "message",
        Message {
            olm_type: OlmType::Normal,
            olm_body: OLM_BODY_PLACEHOLDER.to_vec(),
        }
        .encode()
        .expect("message"),
        json!({
            "olm_type": "0x01 Normal",
            "olm_body": hex(&OLM_BODY_PLACEHOLDER),
            "olm_body_note": "placeholder — a real body is vodozemac's `Message::to_bytes()`",
        }),
    ));

    // --- inner headers (Olm plaintexts) --------------------------------------

    let handshake = InnerHeader {
        chat_id: CHAT_ID.to_string(),
        sender_ed25519: b_ed,
        recipient_ed25519: a_ed,
        direction: Direction::BToA,
        counter: 0,
        content_type: ContentType::Handshake,
        pictures_secret: None,
        pq: None,
        body: Vec::new(),
    };
    vectors.push(Vector::bytes(
        "inner_header_handshake",
        handshake.encode().expect("handshake"),
        json!({
            "chat_id": CHAT_ID,
            "sender_ed25519": hex(&b_ed),
            "recipient_ed25519": hex(&a_ed),
            "direction": "0x01 B->A",
            "counter": 0,
            "content_type": "0x00 handshake",
            "body": "",
        }),
    ));

    let text = InnerHeader {
        chat_id: CHAT_ID.to_string(),
        sender_ed25519: a_ed,
        recipient_ed25519: b_ed,
        direction: Direction::AToB,
        counter: 7,
        content_type: ContentType::Text,
        pictures_secret: None,
        pq: None,
        body: b"hello".to_vec(),
    };
    vectors.push(Vector::bytes(
        "inner_header_text",
        text.encode().expect("text header"),
        json!({
            "chat_id": CHAT_ID,
            "sender_ed25519": hex(&a_ed),
            "recipient_ed25519": hex(&b_ed),
            "direction": "0x00 A->B",
            "counter": 7,
            "content_type": "0x01 text",
            "body": "hello",
        }),
    ));

    let text_reveal = InnerHeader {
        pictures_secret: Some(PICTURES_SECRET_77),
        pq: None,
        ..text.clone()
    };
    vectors.push(Vector::bytes(
        "inner_header_text_reveal",
        text_reveal.encode().expect("reveal header"),
        json!({
            "inner_version": "0x02 (reveals the pictures secret)",
            "chat_id": CHAT_ID,
            "sender_ed25519": hex(&a_ed),
            "recipient_ed25519": hex(&b_ed),
            "direction": "0x00 A->B",
            "counter": 7,
            "content_type": "0x01 text",
            "pictures_secret": hex(&PICTURES_SECRET_77),
            "body": "hello",
        }),
    ));

    let file_key_body = FileKeyBody {
        file_key: Zeroizing::new(FILE_KEY_42),
        original_name: "report.pdf".to_string(),
    }
    .encode()
    .expect("file key body");
    vectors.push(Vector::bytes(
        "file_key_body",
        file_key_body.to_vec(),
        json!({
            "file_key": hex(&FILE_KEY_42),
            "original_name": "report.pdf",
        }),
    ));

    let file_key = InnerHeader {
        chat_id: CHAT_ID.to_string(),
        sender_ed25519: a_ed,
        recipient_ed25519: b_ed,
        direction: Direction::AToB,
        counter: 8,
        content_type: ContentType::FileKeyEnvelope,
        pictures_secret: None,
        pq: None,
        body: file_key_body.to_vec(),
    };
    vectors.push(Vector::bytes(
        "inner_header_file_key",
        file_key.encode().expect("file key header"),
        json!({
            "chat_id": CHAT_ID,
            "sender_ed25519": hex(&a_ed),
            "recipient_ed25519": hex(&b_ed),
            "direction": "0x00 A->B",
            "counter": 8,
            "content_type": "0x02 file key envelope",
            "body": "file_key_body.hex",
        }),
    ));

    // --- KDF, wrapping, seals -----------------------------------------------

    let kek = store::derive_kek(PASSWORD, &SALT_11, ARGON2_PARAMS).expect("kek");
    vectors.push(Vector::bytes(
        "argon2id_kek",
        kek.to_vec(),
        json!({
            "password": "pw",
            "salt": hex(&SALT_11),
            "argon2": argon2,
        }),
    ));

    vectors.push(Vector::bytes(
        "wrapped_master_key",
        master::wrap_with_password_with(&STORE_KEY_33, PASSWORD, SALT_11, NONCE_22).expect("wrap"),
        json!({
            "master_key": hex(&STORE_KEY_33),
            "password": "pw",
            "salt": hex(&SALT_11),
            "nonce": hex(&NONCE_22),
            "argon2": argon2,
            "aad": "master-key",
        }),
    ));

    vectors.push(Vector::bytes(
        "store_key_wrap",
        master::wrap_key_with(
            &STORE_KEY_33,
            &STORE_KEY_66,
            master::STORE_KEY_WRAP_AAD,
            NONCE_44,
        )
        .expect("store key wrap"),
        json!({
            "master_key": hex(&STORE_KEY_33),
            "store_key": hex(&STORE_KEY_66),
            "nonce": hex(&NONCE_44),
            "aad": "store-key-wrap",
        }),
    ));

    vectors.push(Vector::bytes(
        "vault_key_wrap",
        master::wrap_key_with(
            &STORE_KEY_33,
            &STORE_KEY_66,
            master::VAULT_KEY_WRAP_AAD,
            NONCE_44,
        )
        .expect("vault key wrap"),
        json!({
            "master_key": hex(&STORE_KEY_33),
            "vault_key": hex(&STORE_KEY_66),
            "nonce": hex(&NONCE_44),
            "aad": "vault-key-wrap",
        }),
    ));

    vectors.push(Vector::bytes(
        "wrapped_vault_key",
        vault::wrap_with(&STORE_KEY_33, PASSWORD, SALT_11, NONCE_22).expect("vault wrap"),
        json!({
            "vault_key": hex(&STORE_KEY_33),
            "password": "pw",
            "salt": hex(&SALT_11),
            "nonce": hex(&NONCE_22),
            "argon2": argon2,
            "aad": "vault-key",
        }),
    ));

    // The recovery key 00 01 … 12 ‖ its check byte (`master::tests`' fixed key).
    let recovery_text = "AAAQ-EAYE-AUDA-OCAJ-BIFQ-YDIO-B4IB-CEQZ";
    let recovery_lock = master::RecoveryKey::parse(recovery_text)
        .expect("fixed recovery key")
        .lock();
    vectors.push(Vector::bytes(
        "recovery_lock",
        recovery_lock.to_vec(),
        json!({
            "recovery_key": recovery_text,
            "recovery_key_bytes": "000102030405060708090a0b0c0d0e0f10111219",
            "derivation": "X25519(SHA-256(recovery key bytes ‖ 00000001 ‖ \"fuzzy-recovery-lock-v1\"), 9)",
        }),
    ));

    vectors.push(Vector::bytes(
        "vault_key_recovery",
        master::seal_to_lock_with(
            &recovery_lock,
            &STORE_KEY_33,
            vault::VAULT_KEY_RECOVERY_AAD,
            &[0x55; 32],
            NONCE_22,
        )
        .expect("recovery box"),
        json!({
            "vault_key": hex(&STORE_KEY_33),
            "recovery_lock": hex(&recovery_lock),
            "ephemeral_secret": hex(&[0x55; 32]),
            "nonce": hex(&NONCE_22),
            "box_key": "SHA-256(X25519(ephemeral, lock) ‖ 00000001 ‖ \"fuzzy-recovery-box-v1\" ‖ ephemeral public ‖ lock)",
            "aad": "vault-key-recovery",
        }),
    ));

    vectors.push(Vector::bytes(
        "local_seal_chat",
        store::seal_local_with(&HISTORY_KEY_55, CHAT_ID, LOCAL_ROW, b"hello", NONCE_44)
            .expect("history seal"),
        json!({
            "history_key": hex(&HISTORY_KEY_55),
            "chat_id": CHAT_ID,
            "row": hex(LOCAL_ROW),
            "nonce": hex(&NONCE_44),
            "aad": format!("local-seal{CHAT_ID} ‖ row (01 ‖ \"Fuzz/RlVaWgEDAd6tvu8\")"),
            "plaintext": "hello",
        }),
    ));

    vectors.push(Vector::bytes(
        "vault_item",
        vault::seal_item_with(&STORE_KEY_33, CHAT_ID, 3, b"item", NONCE_44).expect("vault item"),
        json!({
            "vault_key": hex(&STORE_KEY_33),
            "item_id": CHAT_ID,
            "version": 3,
            "nonce": hex(&NONCE_44),
            "aad": format!("vault-item ‖ 00000003 ‖ {CHAT_ID}"),
            "plaintext": "item",
        }),
    ));

    vectors.push(Vector::bytes(
        "vault_label",
        vault::seal_label_with(&STORE_KEY_33, CHAT_ID, 3, "user", NONCE_44).expect("vault label"),
        json!({
            "vault_key": hex(&STORE_KEY_33),
            "item_id": CHAT_ID,
            "version": 3,
            "nonce": hex(&NONCE_44),
            "aad": format!("vault-label ‖ 00000003 ‖ {CHAT_ID}"),
            "label": "user",
            "plaintext": "04 ‖ \"user\" ‖ 251 zero bytes (256 bytes)",
        }),
    ));

    vectors.push(Vector::blob(
        "password_sealed_text",
        passwords::seal_bytes_with(PASSWORD, b"hello", ARGON2_PARAMS, SALT_11, NONCE_22)
            .expect("0x05"),
        json!({
            "password": "pw",
            "salt": hex(&SALT_11),
            "nonce": hex(&NONCE_22),
            "argon2": argon2,
            "key": "argon2id_kek.hex",
            "aad": "the blob's first 31 bytes: FUZZ 01 05 | salt | m | t | p",
            "plaintext": "hello",
        }),
    ));

    // --- state file ---------------------------------------------------------

    // A version 1 body, as every build before the post-quantum layer wrote it
    // (`store::tests::pq::state_file_vector_loads_and_migrates` opens it).
    let mut state = ChatState::new_legacy(
        Role::Inviter,
        CHAT_ID.to_string(),
        a.pickle(),
        a_ed,
        HISTORY_KEY_55,
    );
    state.last_invitation = Some(invitation);
    let body = serialize_exact(&state).expect("state body");
    vectors.push(Vector {
        name: "state_file",
        bytes: Some(store::seal_state_with(&STORE_KEY_33, &state, NONCE_44).expect("state")),
        text: None,
        inputs: json!({
            "store_key": hex(&STORE_KEY_33),
            "nonce": hex(&NONCE_44),
            "aad": format!("chat-state{CHAT_ID}"),
            "state": "a freshly invited chat on A's fixed account (invitation.hex), no session",
            "history_key": hex(&HISTORY_KEY_55),
            "plaintext": "state_file.body.json",
        }),
        extra: Some(("state_file.body.json".to_string(), body.to_vec())),
    });

    // --- files ----------------------------------------------------------------

    let password_setup = FileSetup {
        chunk_size: CHUNK_SIZE,
        nonce_prefix: NONCE_PREFIX_90,
        salt: SALT_A0,
        params: ARGON2_PARAMS,
    };
    let password_header = FileHeader {
        chunk_size: CHUNK_SIZE,
        nonce_prefix: NONCE_PREFIX_90,
        key_mode: FileKeyMode::Password {
            salt: SALT_A0,
            params: ARGON2_PARAMS,
        },
    };
    vectors.push(Vector::bytes(
        "file_header_password",
        password_header.encode().expect("password header"),
        json!({
            "key_mode": "0x02 password",
            "chunk_size": CHUNK_SIZE,
            "nonce_prefix": hex(&NONCE_PREFIX_90),
            "salt": hex(&SALT_A0),
            "argon2": argon2,
        }),
    ));

    vectors.push(Vector::bytes(
        "file_header_chat",
        FileHeader {
            chunk_size: CHUNK_SIZE,
            nonce_prefix: NONCE_PREFIX_90,
            key_mode: FileKeyMode::Chat {
                olm_type: OlmType::PreKey,
                olm_body: FILE_OLM_BODY_PLACEHOLDER.to_vec(),
            },
        }
        .encode()
        .expect("chat header"),
        json!({
            "key_mode": "0x01 chat",
            "chunk_size": CHUNK_SIZE,
            "nonce_prefix": hex(&NONCE_PREFIX_90),
            "olm_type": "0x00 PreKey",
            "olm_body": hex(&FILE_OLM_BODY_PLACEHOLDER),
            "olm_body_note": "placeholder — a real body is vodozemac's `PreKeyMessage::to_bytes()` \
                              of an inner header with content type 0x02 (inner_header_file_key.hex)",
        }),
    ));

    let fox = b"The quick brown fox jumps over the lazy dog";
    let container = {
        let dir = temp_dir();
        let input = dir.join("fox.txt");
        let output = dir.join("fox.fuzz");
        fs::write(&input, fox).expect("write plaintext");
        files::encrypt_with_password(
            PASSWORD,
            &password_setup,
            &input,
            &output,
            &AtomicU8::new(JOB_RUNNING),
            &mut |_| {},
        )
        .expect("password container");
        let container = fs::read(&output).expect("read container");
        let _ = fs::remove_dir_all(&dir);
        container
    };
    vectors.push(Vector::bytes(
        "file_container_password",
        container,
        json!({
            "header": "file_header_password.hex",
            "password": "pw",
            "file_key": "Argon2id(pw, salt a0..af) — same parameters as argon2id_kek.hex, other salt",
            "plaintext": String::from_utf8_lossy(fox),
            "chunks": "one chunk, sealed with the last flag: nonce = prefix | 00000000 | 01, \
                       aad = header (55 bytes) | 00000000",
        }),
    ));

    let two_chunk_plaintext = xorshift_pattern(MIN_CHUNK_SIZE as usize + 5);
    let container = {
        let dir = temp_dir();
        let input = dir.join("pattern.bin");
        let output = dir.join("pattern.fuzz");
        fs::write(&input, &two_chunk_plaintext).expect("write plaintext");
        let header = FileHeader {
            chunk_size: MIN_CHUNK_SIZE,
            nonce_prefix: NONCE_PREFIX_90,
            key_mode: FileKeyMode::Password {
                salt: SALT_A0,
                params: ARGON2_PARAMS,
            },
        };
        files::encrypt_chunks(
            &FILE_KEY_42,
            &header,
            &input,
            &output,
            &AtomicU8::new(JOB_RUNNING),
            &mut |_| {},
        )
        .expect("fixed-key container");
        let container = fs::read(&output).expect("read container");
        let _ = fs::remove_dir_all(&dir);
        container
    };
    vectors.push(Vector::bytes(
        "file_container_fixed_key",
        container,
        json!({
            "key": hex(&FILE_KEY_42),
            "key_note": "the bench path: the header still records salt a0..af and the Argon2 \
                         parameters, but the key was supplied directly — no password opens it",
            "chunk_size": MIN_CHUNK_SIZE,
            "nonce_prefix": hex(&NONCE_PREFIX_90),
            "salt": hex(&SALT_A0),
            "argon2": argon2,
            "plaintext": format!(
                "{} bytes of xorshift64 (state 0x9e3779b97f4a7c15; x ^= x<<13, x ^= x>>7, \
                 x ^= x<<17; low byte per step)",
                two_chunk_plaintext.len()
            ),
            "chunks": "chunk 0 (65536 bytes): nonce = prefix | 00000000 | 00, aad = header | 00000000; \
                       chunk 1 (5 bytes, last): nonce = prefix | 00000001 | 01, aad = header | 00000001",
        }),
    ));

    // --- safety number ------------------------------------------------------

    vectors.push(Vector {
        name: "safety_number",
        bytes: None,
        text: Some(safety::safety_number_for(
            CHAT_ID,
            &SAFETY_KEY_A,
            &SAFETY_KEY_B,
        )),
        inputs: json!({
            "version": safety::SAFETY_NUMBER_VERSION,
            "chat_id": CHAT_ID,
            "key_1": hex(&SAFETY_KEY_A),
            "key_2": hex(&SAFETY_KEY_B),
            "digest": "SHA-512(\"FUZZZYINK_SAFETY_NUMBER_V1\" | 0x00 | chat_id | 0x00 | min(key_1, key_2) | max(key_1, key_2))",
            "encoding": "12 groups: big-endian u40 of digest[5i .. 5i+5] mod 100000, zero-padded to 5 digits, space-joined",
        }),
        extra: None,
    });

    // --- safety pictures (safety check version 2) ----------------------------

    vectors.push(Vector {
        name: "safety_pictures",
        bytes: None,
        text: Some(
            safety::safety_pictures_for(CHAT_ID, &SAFETY_KEY_A, &SAFETY_KEY_B, &PICTURES_SECRET_77)
                .iter()
                .map(|index| index.to_string())
                .collect::<Vec<_>>()
                .join(" "),
        ),
        inputs: json!({
            "version": safety::SAFETY_PICTURES_VERSION,
            "chat_id": CHAT_ID,
            "key_1": hex(&SAFETY_KEY_A),
            "key_2": hex(&SAFETY_KEY_B),
            "pictures_secret": hex(&PICTURES_SECRET_77),
            "digest": "SHA-512(\"FUZZZYINK_SAFETY_PICTURES_V2\" | 0x00 | chat_id | 0x00 | min(key_1, key_2) | max(key_1, key_2) | pictures_secret)",
            "encoding": "the first 4 digest bytes, each an index 0..255 into the picture set, space-joined in decimal",
        }),
        extra: None,
    });

    vectors.extend(pq_vectors(&a, a_one_time_key, &b));
    vectors
}

// ---------------------------------------------------------------------------
// The post-quantum layer (PQ_LAYER.md §18.1)
// ---------------------------------------------------------------------------

/// The pairing KEM seed `a1×64`, its encapsulation randomness `b2×32`, the
/// re-key seed `c3×64` and randomness `d4×32`, the outer nonce `e5×24`.
const KEM_SEED_A1: [u8; 64] = [0xa1; 64];
const KEM_M_B2: [u8; 32] = [0xb2; 32];
const REKEY_SEED_C3: [u8; 64] = [0xc3; 64];
const REKEY_M_D4: [u8; 32] = [0xd4; 32];
const OUTER_NONCE_E5: [u8; 24] = [0xe5; 24];

fn pq_vectors(a: &Account, a_one_time_key: Curve25519PublicKey, b: &Account) -> Vec<Vector> {
    use crate::formats::{
        InnerOffer, InnerPq, InnerSlot, Invitation, PqSlot, ProtectedMessage, COUNTER_CAP_FLAG,
    };
    use crate::pq;

    let a_ed = ed25519(a);
    let b_ed = ed25519(b);
    let a_curve = a.curve25519_key().to_bytes();
    let b_curve = b.curve25519_key().to_bytes();
    let mut vectors = Vec::new();

    // --- ML-KEM-768 on the fixed seeds (the NIST check is its own test) ------
    let ek = pq::kem_ek(&KEM_SEED_A1).expect("ek");
    let (ct, ss) = pq::kem_encaps_with(&ek, &Zeroizing::new(KEM_M_B2)).expect("encaps");
    let ss_decaps = pq::kem_decaps(&KEM_SEED_A1, &ct).expect("decaps");
    assert_eq!(*ss, *ss_decaps);
    let mut kat = ek.clone();
    kat.extend_from_slice(&ct);
    kat.extend_from_slice(&*ss);
    vectors.push(Vector::bytes(
        "mlkem768_kat",
        kat,
        json!({
            "parameter_set": "ML-KEM-768 (FIPS 203), libcrux-ml-kem 0.0.13",
            "seed": hex(&KEM_SEED_A1),
            "seed_layout": "d (32) | z (32), the FIPS 203 ML-KEM.KeyGen_internal inputs",
            "m": hex(&KEM_M_B2),
            "layout": "ek (1184) | ct (1088) | ss (32); decaps(keygen(seed).dk, ct) = ss",
            "nist_acvp": "nist_acvp_ml_kem_768/ml_kem_768.json: vsId 42, keyGen tgId 2 tcId 26 and 27, \
                          encapsulation tgId 2 tcId 26 and 27, decapsulation tgId 5 tcId 86 (valid) \
                          and 87 (modified ciphertext, implicit rejection), encapsulationKeyCheck \
                          tgId 10 tcId 139 (valid) and 136 (invalid); checked by \
                          vectors::mlkem768_matches_nist_acvp",
        }),
    ));

    // --- pairing blobs -------------------------------------------------------
    let ctx = safety::commit_ctx(&a_curve, &a_ed, &a_one_time_key.to_bytes(), &ek);
    let commit = safety::pictures_commit_v4(CHAT_ID, &ctx, &PICTURES_SECRET_77);
    let invitation =
        pairing::invitation_blob(a, CHAT_ID, a_one_time_key, Some(commit), Some(ek.clone()))
            .expect("0x08");
    assert_eq!(invitation.len(), 1419);
    vectors.push(Vector::blob(
        "invitation_pq",
        invitation.clone(),
        json!({
            "type": "0x08 (post-quantum invitation)",
            "chat_id": CHAT_ID,
            "a_ed25519_seed": hex(&[A_SEEDS.0; 32]),
            "a_curve25519_secret": hex(&[A_SEEDS.1; 32]),
            "a_one_time_key_secret": hex(&[A_SEEDS.2; 32]),
            "kem_seed": hex(&KEM_SEED_A1),
            "kem_ek": "mlkem768_kat.hex bytes 0..1184",
            "pictures_secret": hex(&PICTURES_SECRET_77),
            "commit_ctx": hex(&ctx),
            "commit_ctx_rule": "SHA-256(a_curve25519 | a_ed25519 | a_one_time_key | kem_ek)",
            "pictures_commit": hex(&commit),
            "commit": "SHA-256(\"FUZZZYINK_PICTURES_COMMIT_V4\" | 0x00 | chat_id | 0x00 | commit_ctx | pictures_secret)",
            "signature": "Ed25519(a_ed25519_seed) over bytes[0 .. len-64], envelope included",
        }),
    ));

    let mut acceptance = Acceptance {
        chat_id: CHAT_ID.to_string(),
        b_curve25519: b_curve,
        b_ed25519: b_ed,
        kem_ct: Some(ct.clone()),
        prekey_msg: PREKEY_PLACEHOLDER.to_vec(),
        signature: [0; SIGNATURE_LEN],
    };
    acceptance.signature = b.sign(acceptance.to_be_signed().expect("tbs")).to_bytes();
    let acceptance_blob = acceptance.encode().expect("0x09");
    vectors.push(Vector::blob(
        "acceptance_pq",
        acceptance_blob.clone(),
        json!({
            "type": "0x09 (post-quantum acceptance)",
            "chat_id": CHAT_ID,
            "b_ed25519_seed": hex(&[B_SEEDS.0; 32]),
            "b_curve25519_secret": hex(&[B_SEEDS.1; 32]),
            "kem_ct": "mlkem768_kat.hex bytes 1184..2272: encaps(invitation_pq.kem_ek, m = b2 x 32)",
            "prekey_msg": hex(&PREKEY_PLACEHOLDER),
            "prekey_msg_note": "placeholder, as in acceptance.hex; a real one is 282 bytes",
            "signature": "Ed25519(b_ed25519_seed) over bytes[0 .. len-64], envelope included",
        }),
    ));

    // --- transcripts and epoch secrets ----------------------------------------
    let signed_i = &invitation[..invitation.len() - SIGNATURE_LEN];
    let signed_r = &acceptance_blob[..acceptance_blob.len() - SIGNATURE_LEN];
    let th_1 = pq::th_pairing(signed_i, signed_r).expect("th_1");
    vectors.push(Vector::bytes(
        "pq_transcript_pairing",
        th_1.to_vec(),
        json!({
            "rule": "SHA-512(\"FUZZZYINK_PQ_PAIRING_V1\" | 0x00 | u32(len I) | I | u32(len R) | R)",
            "I": "invitation_pq.hex bytes 0 .. len-64",
            "R": "acceptance_pq.hex bytes 0 .. len-64",
        }),
    ));

    let rekey_ek = pq::kem_ek(&REKEY_SEED_C3).expect("rekey ek");
    let (rekey_ct, rekey_ss) =
        pq::kem_encaps_with(&rekey_ek, &Zeroizing::new(REKEY_M_D4)).expect("rekey encaps");
    let ids = pq::ChatIds {
        chat_id: CHAT_ID,
        a_ed25519: a_ed,
        a_curve25519: a_curve,
        b_ed25519: b_ed,
        b_curve25519: b_curve,
    };
    let th_2 = pq::th_rekey(&ids, 0x00, 2, Some(&th_1), &rekey_ek, &rekey_ct).expect("th_2");
    let mut rekey_bytes = rekey_ek.clone();
    rekey_bytes.extend_from_slice(&rekey_ct);
    rekey_bytes.extend_from_slice(&*rekey_ss);
    rekey_bytes.extend_from_slice(&th_2);
    vectors.push(Vector::bytes(
        "pq_transcript_rekey",
        rekey_bytes,
        json!({
            "rule": "SHA-512(\"FUZZZYINK_PQ_REKEY_V1\" | 0x00 | u8(len chat_id) | chat_id | A_ed25519 | \
                     A_curve25519 | B_ed25519 | B_curve25519 | offerer | u32(epoch) | th_prev | kem_ek | kem_ct)",
            "chat_id": CHAT_ID,
            "a_ed25519": hex(&a_ed),
            "a_curve25519": hex(&a_curve),
            "b_ed25519": hex(&b_ed),
            "b_curve25519": hex(&b_curve),
            "offerer": "0x00 (A)",
            "epoch": 2,
            "th_prev": "pq_transcript_pairing.hex",
            "kem_seed": hex(&REKEY_SEED_C3),
            "m": hex(&REKEY_M_D4),
            "layout": "kem_ek (1184) | kem_ct (1088) | ss (32) | th_2 (64)",
        }),
    ));

    let (rk_1, ab_1, ba_1) = pq::epoch_secrets(None, &ss, &th_1).expect("epoch 1");
    let (rk_2, ab_2, ba_2) = pq::epoch_secrets(Some(&rk_1), &rekey_ss, &th_2).expect("epoch 2");
    let mut epoch_bytes = Vec::new();
    for key in [&rk_1, &ab_1, &ba_1, &rk_2, &ab_2, &ba_2] {
        epoch_bytes.extend_from_slice(&**key);
    }
    vectors.push(Vector::bytes(
        "pq_epoch_secrets",
        epoch_bytes,
        json!({
            "rule": "ms = HKDF-SHA-512(salt = rk_prev, ikm = ss, info = \"FUZZZYINK_PQ_EPOCH_V1\" | 0x00 | th, L = 96); \
                     rk = ms[0..32], ck_AB = ms[32..64], ck_BA = ms[64..96]",
            "epoch_1": "rk_prev = 32 zero bytes, ss = mlkem768_kat.hex bytes 2272..2304, th = pq_transcript_pairing.hex",
            "epoch_2": "rk_prev = rk of epoch 1, ss and th from pq_transcript_rekey.hex",
            "layout": "rk_1 | ck_AB_1 | ck_BA_1 | rk_2 | ck_AB_2 | ck_BA_2 (32 bytes each)",
        }),
    ));

    let mut ck = *ab_1;
    let mut chain_bytes = Vec::new();
    let mut message_keys = Vec::new();
    for _ in 0..3 {
        let (next, mk) = pq::step(&ck).expect("step");
        chain_bytes.extend_from_slice(&*mk);
        chain_bytes.extend_from_slice(&*next);
        message_keys.push(*mk);
        ck = *next;
    }
    vectors.push(Vector::bytes(
        "pq_chain_steps",
        chain_bytes,
        json!({
            "rule": "out = HKDF-SHA-512(salt = none (64 zero bytes), ikm = ck_n, info = \"FUZZZYINK_PQ_STEP_V1\", L = 64); \
                     ck_n+1 = out[0..32], mk_n = out[32..64]",
            "ck_0": "ck_AB of epoch 1 (pq_epoch_secrets.hex bytes 32..64)",
            "layout": "mk_0 | ck_1 | mk_1 | ck_2 | mk_2 | ck_3",
        }),
    ));

    // Sub-chains (§4.5): seed_1 from ck_0, then (head_s, seed_s+1) per sub-chain,
    // and the message keys either side of the first two boundaries, through the
    // production sending chain.
    let seed_1 = pq::first_subchain_seed(&ab_1).expect("seed");
    let (head_1, seed_2) = pq::next_subchain(&seed_1).expect("sub-chain");
    let (head_2, seed_3) = pq::next_subchain(&seed_2).expect("sub-chain");
    let mut sender = pq::PqSendChain::new(1, &ab_1, &seed_1);
    let mut boundary_keys = Vec::new();
    for _ in 0..=2 * pq::PQ_SUBCHAIN_LEN {
        let (n, mk) = sender.next_key().expect("next key");
        if [1023, 1024, 2047, 2048].contains(&n) {
            boundary_keys.extend_from_slice(&*mk);
        }
    }
    let mut subchain_bytes = Vec::new();
    for part in [&*seed_1, &*head_1, &*seed_2, &*head_2, &*seed_3] {
        subchain_bytes.extend_from_slice(part);
    }
    subchain_bytes.extend_from_slice(&boundary_keys);
    vectors.push(Vector::bytes(
        "pq_subchains",
        subchain_bytes,
        json!({
            "rule": "seed_1 = HKDF-SHA-512(salt = none, ikm = ck_0, info = \"FUZZZYINK_PQ_SUBSEED_V1\", L = 32); \
                     out = HKDF-SHA-512(salt = none, ikm = seed_s, info = \"FUZZZYINK_PQ_SUBCHAIN_V1\", L = 64); \
                     head_s = out[0..32] (the chain key at index s * 1024), seed_s+1 = out[32..64]",
            "ck_0": "ck_AB of epoch 1 (pq_epoch_secrets.hex bytes 32..64)",
            "layout": "seed_1 | head_1 | seed_2 | head_2 | seed_3 | mk_1023 | mk_1024 | mk_2047 | mk_2048",
        }),
    ));

    // --- inner headers version 3 ----------------------------------------------
    let header = |direction, sender, recipient, secret, pq| InnerHeader {
        chat_id: CHAT_ID.to_string(),
        sender_ed25519: sender,
        recipient_ed25519: recipient,
        direction,
        counter: COUNTER_CAP_FLAG | 7,
        content_type: ContentType::Text,
        pictures_secret: secret,
        pq: Some(pq),
        body: b"hello".to_vec(),
    };
    let slot_1 = InnerSlot {
        epoch: 1,
        n: 0,
        since: 0,
    };
    let common = json!({
        "chat_id": CHAT_ID,
        "counter": "0x4000000000000007 (capability flag | seq 7)",
        "content_type": "0x01 text",
        "body": "hello",
    });
    let inner_cases = [
        (
            "inner_header_pq_text",
            header(Direction::AToB, a_ed, b_ed, None, InnerPq {
                slot: Some(slot_1),
                answer_ct_hash: None,
                offer: None,
            }),
            "A->B, flags SLOT; pq_epoch 1, pq_n 0, pq_since 0",
        ),
        (
            "inner_header_pq_reveal",
            header(Direction::AToB, a_ed, b_ed, Some(PICTURES_SECRET_77), InnerPq {
                slot: Some(slot_1),
                answer_ct_hash: None,
                offer: None,
            }),
            "A->B, flags REVEAL | SLOT; pictures_secret 77 x 32",
        ),
        (
            "inner_header_pq_offer",
            header(Direction::AToB, a_ed, b_ed, None, InnerPq {
                slot: Some(slot_1),
                answer_ct_hash: None,
                offer: Some(InnerOffer {
                    epoch: 2,
                    ek: rekey_ek.clone(),
                }),
            }),
            "A->B, flags SLOT | OFFER; offer_epoch 2, offer_ek = pq_transcript_rekey.hex bytes 0..1184",
        ),
        (
            "inner_header_pq_answer",
            header(Direction::BToA, b_ed, a_ed, None, InnerPq {
                slot: Some(InnerSlot {
                    epoch: 2,
                    n: 0,
                    since: 0,
                }),
                answer_ct_hash: Some(pq::ct_hash(&rekey_ct)),
                offer: None,
            }),
            "B->A, flags SLOT | ANSWER; pq_epoch 2, pq_n 0, pq_since 0, answer_ct_hash = SHA-256(kem_ct of pq_transcript_rekey)",
        ),
        (
            "inner_header_classical_offer",
            header(Direction::AToB, a_ed, b_ed, None, InnerPq {
                slot: None,
                answer_ct_hash: None,
                offer: Some(InnerOffer {
                    epoch: 1,
                    ek: rekey_ek.clone(),
                }),
            }),
            "A->B inside a classical 0x03, flags OFFER; offer_epoch 1, offer_ek = pq_transcript_rekey.hex bytes 0..1184",
        ),
    ];
    for (name, inner, note) in inner_cases {
        let mut inputs = common.clone();
        inputs["inner_version"] = json!("0x03");
        inputs["fields"] = json!(note);
        vectors.push(Vector::bytes(name, inner.encode().expect("v3"), inputs));
    }

    // --- protected message and file header --------------------------------------
    let slot = PqSlot {
        epoch: 1,
        n: 0,
        nonce: OUTER_NONCE_E5,
        kem_ct: None,
    };
    let aad = ProtectedMessage::aad_for(&slot).expect("aad");
    let sealed = pq::seal_outer(
        &message_keys[0],
        &OUTER_NONCE_E5,
        &aad,
        OlmType::Normal,
        &OLM_BODY_PLACEHOLDER,
    )
    .expect("seal");
    vectors.push(Vector::blob(
        "message_protected",
        ProtectedMessage { slot, sealed }.encode().expect("0x07"),
        json!({
            "type": "0x07, A->B, epoch 1, n 0, no ciphertext",
            "key": "mk_0 (pq_chain_steps.hex bytes 0..32)",
            "nonce": hex(&OUTER_NONCE_E5),
            "aad": "the blob's bytes 0..39 (envelope | flags | epoch | n | nonce)",
            "plaintext": "olm_type 0x01 | olm_body de ad be ef (placeholder, as in message.hex)",
        }),
    ));

    let (_, mk_ba_2) = pq::step(&ba_2).expect("step");
    let slot = PqSlot {
        epoch: 2,
        n: 0,
        nonce: OUTER_NONCE_E5,
        kem_ct: Some(rekey_ct.clone()),
    };
    let aad = ProtectedMessage::aad_for(&slot).expect("aad");
    let sealed = pq::seal_outer(
        &mk_ba_2,
        &OUTER_NONCE_E5,
        &aad,
        OlmType::Normal,
        &OLM_BODY_PLACEHOLDER,
    )
    .expect("seal");
    vectors.push(Vector::blob(
        "message_protected_answer",
        ProtectedMessage { slot, sealed }.encode().expect("0x07"),
        json!({
            "type": "0x07, B->A, epoch 2, n 0, KEM_CT with the re-key ciphertext (pq_transcript_rekey.hex bytes 1184..2272)",
            "key": "mk_0 of ck_BA of epoch 2: HKDF-SHA-512(none, ck_BA_2, \"FUZZZYINK_PQ_STEP_V1\", 64)[32..64]",
            "nonce": hex(&OUTER_NONCE_E5),
            "aad": "the blob's bytes 0..1127",
            "plaintext": "olm_type 0x01 | olm_body de ad be ef (placeholder)",
        }),
    ));

    let slot = PqSlot {
        epoch: 1,
        n: 1,
        nonce: OUTER_NONCE_E5,
        kem_ct: None,
    };
    let aad = FileHeader::protected_aad(CHUNK_SIZE, &NONCE_PREFIX_90, &slot).expect("aad");
    let sealed = pq::seal_outer(
        &message_keys[1],
        &OUTER_NONCE_E5,
        &aad,
        OlmType::PreKey,
        &FILE_OLM_BODY_PLACEHOLDER,
    )
    .expect("seal");
    vectors.push(Vector::bytes(
        "file_header_protected",
        FileHeader {
            chunk_size: CHUNK_SIZE,
            nonce_prefix: NONCE_PREFIX_90,
            key_mode: FileKeyMode::Protected { slot, sealed },
        }
        .encode()
        .expect("0x0A"),
        json!({
            "type": "0x0A, A->B, epoch 1, n 1, no ciphertext",
            "chunk_size": CHUNK_SIZE,
            "nonce_prefix": hex(&NONCE_PREFIX_90),
            "key": "mk_1 (pq_chain_steps.hex bytes 64..96)",
            "nonce": hex(&OUTER_NONCE_E5),
            "aad": "the header's bytes 0..62 (envelope | chunk_size | nonce_prefix | flags | epoch | n | nonce)",
            "plaintext": "olm_type 0x00 | olm_body f1 f2 f3 (placeholder, as in file_header_chat.hex)",
        }),
    ));

    // --- safety versions 3 and 4 ---------------------------------------------------
    vectors.push(Vector {
        name: "safety_number_v3",
        bytes: None,
        text: Some(safety::safety_number_v3_for(
            CHAT_ID,
            &SAFETY_KEY_A,
            &SAFETY_KEY_B,
            &th_1,
        )),
        inputs: json!({
            "version": safety::SAFETY_NUMBER_VERSION_PQ,
            "chat_id": CHAT_ID,
            "key_1": hex(&SAFETY_KEY_A),
            "key_2": hex(&SAFETY_KEY_B),
            "bind": "pq_transcript_pairing.hex",
            "digest": "SHA-512(\"FUZZZYINK_SAFETY_NUMBER_V3\" | 0x00 | chat_id | 0x00 | min(key_1, key_2) | max(key_1, key_2) | bind)",
            "encoding": "as safety_number.txt",
        }),
        extra: None,
    });
    vectors.push(Vector {
        name: "safety_pictures_v4",
        bytes: None,
        text: Some(
            safety::safety_pictures_v4_for(
                CHAT_ID,
                &SAFETY_KEY_A,
                &SAFETY_KEY_B,
                &th_1,
                &PICTURES_SECRET_77,
            )
            .iter()
            .map(|index| index.to_string())
            .collect::<Vec<_>>()
            .join(" "),
        ),
        inputs: json!({
            "version": safety::SAFETY_PICTURES_VERSION_PQ,
            "chat_id": CHAT_ID,
            "key_1": hex(&SAFETY_KEY_A),
            "key_2": hex(&SAFETY_KEY_B),
            "bind": "pq_transcript_pairing.hex",
            "pictures_secret": hex(&PICTURES_SECRET_77),
            "pictures_commit": hex(&commit),
            "commit": "as in invitation_pq.json",
            "digest": "SHA-512(\"FUZZZYINK_SAFETY_PICTURES_V4\" | 0x00 | chat_id | 0x00 | min | max | bind | pictures_secret)",
            "encoding": "the first 4 digest bytes, space-joined in decimal",
        }),
        extra: None,
    });

    // --- state file version 2 ---------------------------------------------------------
    let mut state = ChatState::new(
        Role::Inviter,
        CHAT_ID.to_string(),
        a.pickle(),
        a_ed,
        HISTORY_KEY_55,
    );
    state.last_invitation = Some(invitation.clone());
    state.pictures_secret = Some(PICTURES_SECRET_77);
    {
        let pq = state.pq_mut().expect("pq");
        pq.born = true;
        pq.pairing_seed = Some(KEM_SEED_A1.to_vec());
    }
    let body = serialize_exact(&state).expect("state body");
    vectors.push(Vector {
        name: "state_file_pq",
        bytes: Some(store::seal_state_with(&STORE_KEY_33, &state, NONCE_44).expect("state")),
        text: None,
        inputs: json!({
            "store_key": hex(&STORE_KEY_33),
            "nonce": hex(&NONCE_44),
            "aad": format!("chat-state{CHAT_ID}"),
            "state": "a chat created protected, its 0x08 invitation (invitation_pq.hex) pending: \
                      body version 2, pq last with born and the pairing seed",
            "history_key": hex(&HISTORY_KEY_55),
            "plaintext": "state_file_pq.body.json",
        }),
        extra: Some(("state_file_pq.body.json".to_string(), body.to_vec())),
    });

    // Each fixed input reproduces the blob the production paths would build.
    let _ = Invitation::decode(&invitation).expect("decodes");
    vectors
}

/// The crate's ML-KEM-768 against the committed NIST ACVP excerpt: keyGen
/// (seed → ek, dk), encapsulation (ek, m → c, k), decapsulation (dk, c → k,
/// implicit rejection included) and the encapsulation key check.
#[test]
fn mlkem768_matches_nist_acvp() {
    use libcrux_ml_kem::mlkem768;

    let text = fs::read_to_string(vectors_dir().join(ACVP_FIXTURE_DIR).join("ml_kem_768.json"))
        .expect("ACVP excerpt");
    let acvp: Value = serde_json::from_str(&text).expect("json");
    let field = |test: &Value, name: &str| unhex(test[name].as_str().expect(name));
    let tests = |group: &str| acvp[group]["tests"].as_array().expect(group).clone();

    for test in tests("keyGen") {
        let mut seed = field(&test, "d");
        seed.extend(field(&test, "z"));
        assert_eq!(
            crate::pq::kem_ek(&seed).unwrap(),
            field(&test, "ek"),
            "keyGen {}",
            test["tcId"]
        );
        let pair = mlkem768::generate_key_pair(seed.try_into().unwrap());
        assert_eq!(
            pair.sk().to_vec(),
            field(&test, "dk"),
            "keyGen dk {}",
            test["tcId"]
        );
    }
    for test in tests("encapsulation") {
        let m: [u8; 32] = field(&test, "m").try_into().unwrap();
        let (c, k) = crate::pq::kem_encaps_with(&field(&test, "ek"), &Zeroizing::new(m)).unwrap();
        assert_eq!(c, field(&test, "c"), "encaps c {}", test["tcId"]);
        assert_eq!(k.to_vec(), field(&test, "k"), "encaps k {}", test["tcId"]);
    }
    for test in tests("decapsulation") {
        let dk: [u8; 2400] = field(&test, "dk").try_into().unwrap();
        let c: [u8; 1088] = field(&test, "c").try_into().unwrap();
        let k = mlkem768::decapsulate(&dk.into(), &c.into());
        assert_eq!(k.to_vec(), field(&test, "k"), "decaps {}", test["tcId"]);
    }
    for test in tests("encapsulationKeyCheck") {
        let valid = crate::pq::kem_validate(&field(&test, "ek")).is_ok();
        assert_eq!(
            valid,
            test["testPassed"].as_bool().unwrap(),
            "key check {}",
            test["tcId"]
        );
    }
}

fn unhex(text: &str) -> Vec<u8> {
    (0..text.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&text[i..i + 2], 16).expect("hex"))
        .collect()
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|byte| format!("{byte:02x}")).collect()
}

/// Lowercase hex, 32 bytes per line, newline-terminated.
fn hex_lines(bytes: &[u8]) -> Vec<u8> {
    let mut out = String::with_capacity(bytes.len() * 2 + bytes.len() / 32 + 1);
    for line in bytes.chunks(32) {
        out.push_str(&hex(line));
        out.push('\n');
    }
    out.into_bytes()
}

/// The `files::tests` xorshift pattern: deterministic, non-repeating bytes.
fn xorshift_pattern(len: usize) -> Vec<u8> {
    let mut state: u64 = 0x9E37_79B9_7F4A_7C15;
    (0..len)
        .map(|_| {
            state ^= state << 13;
            state ^= state >> 7;
            state ^= state << 17;
            state as u8
        })
        .collect()
}

fn vectors_dir() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join(VECTORS_DIR)
}

/// Every file the vectors own, sorted by name.
fn expected_files() -> Vec<(String, Vec<u8>)> {
    let mut files: Vec<_> = all_vectors().iter().flat_map(Vector::files).collect();
    files.sort_by(|a, b| a.0.cmp(&b.0));
    files
}

fn write_mode() -> bool {
    std::env::var_os(WRITE_ENV).is_some_and(|value| value == "1")
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

/// Writes every vector under `documents/security/vectors/` — only when
/// `FUZZY_WRITE_VECTORS=1`; a plain `cargo test` leaves the files alone. A
/// second generation must reproduce the written bytes exactly.
#[test]
fn write_vectors() {
    if !write_mode() {
        return;
    }
    let dir = vectors_dir();
    fs::create_dir_all(&dir).expect("vectors dir");
    let written = expected_files();
    for (name, content) in &written {
        fs::write(dir.join(name), content).expect("write vector");
    }
    let again = expected_files();
    assert_eq!(
        written, again,
        "a second generation must be byte-identical to the first"
    );
    println!("wrote {} files to {}", written.len(), dir.display());
}

/// The committed vectors are what this build produces — every `.hex`, `.txt`
/// and `.json`, byte for byte, and no file the generator does not own.
#[test]
fn committed_vectors_match() {
    let dir = vectors_dir();
    let expected = expected_files();
    let mut failures = Vec::new();
    for (name, content) in &expected {
        match fs::read(dir.join(name)) {
            Ok(on_disk) if on_disk == *content => {}
            Ok(_) => failures.push(format!("{name}: differs from this build's output")),
            Err(error) => failures.push(format!("{name}: {error}")),
        }
    }
    let owned: BTreeSet<&str> = expected.iter().map(|(name, _)| name.as_str()).collect();
    let on_disk: BTreeSet<String> = fs::read_dir(&dir)
        .expect("vectors dir")
        .map(|entry| {
            entry
                .expect("dir entry")
                .file_name()
                .to_string_lossy()
                .into_owned()
        })
        .filter(|name| {
            name != "README.md" && name != PUBLISHED_FIXTURE_DIR && name != ACVP_FIXTURE_DIR
        })
        .collect();
    for stray in on_disk.iter().filter(|name| !owned.contains(name.as_str())) {
        failures.push(format!("{stray}: not produced by the generator"));
    }
    assert!(
        failures.is_empty(),
        "documents/security/vectors drifted (run `{WRITE_ENV}=1 cargo test --locked \
         vectors::write_vectors` after a deliberate format change):\n{}",
        failures.join("\n")
    );
}
