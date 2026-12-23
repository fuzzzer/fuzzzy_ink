# Fuzzzy Ink — Protocol Specification, format version 1

**Status:** normative for the code in `rust/fuzzy_crypto_core` (crate `fuzzy_crypto_core` 0.1.0) on the
`feat/ink-post-quantum` branch. Where this document and the code disagree, the code is the
truth and the document has a bug — file it. Every layout below is pinned by a machine-generated vector in
[`vectors/`](vectors/README.md) that `cargo test` checks against the crate on every build.

**Audience:** a cryptographer or security reviewer reading the protocol *before* the code. Nothing here
assumes knowledge of the app; everything here can be verified with `xxd`, a hex editor and the vectors.

**Companion documents:** the threat model is `THREAT_MODEL.md` (F5-2, separate); the reasoning behind the
design is `HARDENING_2026.md` (F5-5); the post-quantum layer (ML-KEM-768 around every new Olm message) is
specified in full in [`PQ_LAYER.md`](PQ_LAYER.md), which this document summarises in §18 and points to
(`PQ§n`) wherever a section below gained a post-quantum case. This document only says *what the bytes are and
what the code checks*.

---

## 0. Conventions

- Offsets are decimal byte offsets from the start of the blob or file; `a..b` is half-open (`a` inclusive,
  `b` exclusive). Multi-byte integers are **big-endian** everywhere (`u16 BE`, `u32 BE`, `u64 BE`).
- `‖` is byte concatenation. Hex is lowercase. `0x..×n` means the byte repeated `n` times.
- "AEAD" means XChaCha20-Poly1305 (24-byte nonce, 16-byte tag, tag appended to the ciphertext); "KDF" means
  Argon2id; "Olm" means the Olm v1 double ratchet as vodozemac implements it (`SessionConfig::version_1()`).
- Every error the core reports is one of 15 payload-free variants of `CoreError`
  ([`error.rs#L11`](../../rust/fuzzy_crypto_core/src/error.rs#L11)); Appendix B lists them. Tables below name the
  variant a check produces.
- Links of the form `file.rs#Lnn` point at the line that defines the constant or check in the crate at the
  commit this document ships with.
- "Vector: `name`" refers to `vectors/name.hex` (bytes), `vectors/name.txt` (the paste-able text form,
  where one exists) and `vectors/name.json` (every input the vector was built from).

---

## 1. Scope and non-goals

**In scope.** Everything the crate `fuzzy_crypto_core` does:

1. pairing two devices into one chat through two pasted blobs (invitation, acceptance) that establish an
   Olm session on a one-time key;
2. text messages and files on that session, with per-message forward secrecy, replay and ordering rules;
3. a safety number for out-of-band authentication of the pairing;
4. the device-local state: a master key wrapped under the master password (and, as a second wrap, under a
   printable recovery key), the store key and the vault key wrapped under the master key, sealed per-chat state
   files, sealed local copies of message plaintext, sealed vault items and sealed app settings;
5. password-sealed blobs and files for the "Basics" tools that need no chat at all;
6. the post-quantum layer (§18, `PQ_LAYER.md`): an ML-KEM-768 outer encryption around every Olm message of
   a chat created protected or upgraded in-band, with its own key schedule, re-key epochs and downgrade
   refusal.

**Non-goals.**

- No transport. Fuzzzy Ink is 100 % offline: every blob travels by copy and paste through whatever channel
  the users choose (SMS, e-mail, another messenger, a QR code). The protocol never sees that channel and
  makes no assumption about it beyond "an attacker may read, modify, replay and reorder anything on it".
- No server, no directory, no key server, no push. There is nothing to be online for.
- No cross-chat identity: every chat has its own fresh key material on each device. Two chats between the
  same two people share nothing cryptographically (§3).
- No group chats, no multi-device for one user, no key rotation of the identity keys of an existing chat.
- No deniability claims. Post-quantum claims only as `PQ_LAYER.md` §19 states them: protected messages resist
  record-now-decrypt-later; messages of a chat before it was protected stay classical (§17).
- The Dart/Flutter layer above the crate (UI, database, clipboard handling) is out of scope here except
  where §13 draws the boundary between the two.

---

## 2. Roles and identifiers

| Term | Meaning |
|---|---|
| **A, the inviter** | The device that creates a chat. It generates the Olm account and the one-time key, publishes the **invitation**, and later completes the handshake from the acceptance. Direction byte `0x00 = A→B`. |
| **B, the accepter** | The device that pastes the invitation. It generates its own Olm account, creates the outbound session on A's one-time key, and publishes the **acceptance**. Direction byte `0x01 = B→A`. |
| **Device / store** | One installation of the app. It owns exactly one *store*: a directory `<app support dir>/fuzzy_crypto_store/` ([`store.rs#L30`](../../rust/fuzzy_crypto_core/src/store.rs#L30)) of sealed state files and one 32-byte **store key**. A device is a store; the protocol has no other notion of identity. |
| **chat_id** | A UUID v4 in its canonical lowercase text form, chosen by A's app when the chat is created. It names the chat on both devices and is a file-name component on disk, so it is validated by **shape** before any other use: exactly 36 bytes, `[0-9a-f]` everywhere except a `-` at offsets 8, 13, 18 and 23 ([`store.rs#L299`](../../rust/fuzzy_crypto_core/src/store.rs#L299)). The version and variant nibbles are *not* checked. Anything else is `Corrupt`. The wire codec itself only requires 1..=255 bytes of UTF-8; the shape check runs at every API entry that takes a chat id from Dart, and inside the crate a chat id read out of a blob is only ever *compared* with an already-validated one, never used as a path (the one function that hands a blob's chat id to Dart unvalidated, `peek_chat_id`, is discussed in §13). |
| **Blob** | A binary message with the 6-byte envelope of §6.2, exchanged as `Fuzz/` text (§6.1). Types `0x01`–`0x09` (`0x04` is a file, never text). |
| **Container** | A file with the `0x04` or the protected `0x0A` envelope (§9, §18). Files are never turned into text. |
| **Storage-only blobs** | Types `0x10`, `0x11` and `0x20` never travel: the paste decoder refuses them ([`formats.rs#L66`](../../rust/fuzzy_crypto_core/src/formats.rs#L66)). |

---

## 3. Key material per chat

Everything below is generated by the crate with the OS CSPRNG (`getrandom::fill`, the only randomness
source in the crate) and never leaves it in the clear (§13).

| Key | Owner | Lifetime | Purpose |
|---|---|---|---|
| **Olm `Account`** (Ed25519 signing key pair + Curve25519 identity key pair + one-time keys) | one per **chat per device** | from chat creation to chat deletion | vodozemac's account. A creates hers when the chat is created; B creates his when accepting. There is deliberately no account shared between chats: a compromise, a fingerprint or a mistake in one chat says nothing about another. |
| **One-time key** (Curve25519) | A only | until the handshake completes | A generates exactly one (`generate_one_time_keys(1)`, then `mark_keys_as_published()`) and puts its public half into the invitation. vodozemac deletes the private half the moment the first valid acceptance decrypts (§4.3). No chat ever publishes a second one. |
| **Olm `Session`** | both, one per chat | from acceptance (B) / completion (A) to chat deletion | the double ratchet. B's is outbound (created from A's identity key + one-time key), A's is inbound (created from B's pre-key message). Both persist as vodozemac pickles inside the sealed state file (§10.3). |
| **Message keys** | derived by the ratchet | one message | never stored beyond the ratchet's skipped-key store (§8.1); deleted on use. |
| **File key** (32 random bytes) | sender, per file | one container | drawn per chat-mode file, sealed inside one Olm message in the container header (§9.4). |
| **Master key** (32 random bytes) | one per device | for the life of the install | wraps the keys below it — the store key and, by default, the vault key — and nothing else: it seals no data. Exists only wrapped, under the master password and under the recovery key (§10.2), and in the clear only for the length of one call: no handle keeps it. |
| **Recovery key** (19 random bytes + 1 check byte) | one per device, while the user keeps one | until replaced | a second password for the master key, drawn by the crate and shown to the user once as 32 base32 characters (§10.2). |
| **Store key** (32 random bytes) | one per device | for the life of the install | seals every state file (§10.3) — and, through them, every history key — and the app settings (§10.7). Exists only wrapped under the master key (§10.2) outside a running process. |
| **Pictures secret `r`** (32 random bytes) | A only, one per chat | from chat creation to chat deletion | the safety pictures' commitment (§5.2). Drawn by `create_invitation` with the account; the invitation carries only its hash; A reveals it inside every A→B message once connected, and B keeps it once it opens the commitment. Not secret after the first message — its job is to be unknown until the acceptance has fixed both identity keys. |
| **History key** (32 random bytes) | one per **chat per device** | from chat creation to chat deletion | seals that chat's message history (§10.4) and nothing else (owner decision D-1). Drawn from the CSPRNG at the same moment as the chat's Olm account — `create_invitation` on A, `accept_invitation` on B — and stored as the `history_key` field of the chat's sealed state (§10.3, [`state.rs#L78`](../../rust/fuzzy_crypto_core/src/state.rs#L78)); it never crosses the wire, so A's and B's history keys for one chat are unrelated. It is **not** derived from the identity secret: vodozemac (0.10.0, and still 0.11.2) exposes no accessor for the account's Curve25519 secret (`Account::curve25519_key()` is the public key and `AccountPickle`'s fields are private), and a fresh random key gives the same property — one chat's key opens no other chat's history — without parsing vodozemac's private pickle layout in library code. Regenerating an invitation (§4.2) or deleting a chat (§10.3) replaces or destroys the key; no history exists before the first message, so nothing is orphaned by regeneration. Vector: `local_seal_chat` (fixed key `55×32`). |
| **KEK** | derived | per unwrap | `Argon2id(password, salt, m, t, p)`, 32 bytes (§11). Wraps the master key (under the master password or the recovery key) and a vault key that has its own password; is the key of a password-sealed blob and of a password-mode file. |
| **Vault key** (32 random bytes) | one per vault | for the life of the vault | seals vault items (§10.6). Wrapped under the master key by default, or under a password of the vault's own (§10.6). It opens no chat, and the store key opens no vault item. |
| **ML-KEM-768 seed** (64 random bytes, `d ‖ z`) | the offering device, per offer | until the answer installs the epoch (or the offer loses the tie-break); the inviter's pairing seed until the `0x09` acceptance completes | the decapsulation key, rebuilt from the seed for the one call that needs it (`PQ§4.1`); the expanded key is never stored. Only in the sealed state (`pairing_seed`, `offer.seed`) |
| **Outer root key `rk_e`** (32 bytes) | both, per chat | until the next epoch replaces it | the HKDF salt of the next epoch's secrets (`PQ§4.4`) — continuity across re-keys |
| **Outer chain keys** (32 bytes, one per direction per epoch) | both, per chat | stepped per message; a sending chain until the next epoch, a receiving chain until pruned (`PQ§8.5`) | `ck_{n+1}, mk_n = HKDF(ck_n)` (`PQ§4.5`); each outer message key `mk_n` seals exactly one Olm message under a fresh random 24-byte nonce and is wiped; skipped ones are kept within the outer window (§18) |

The identity keys of A and B are the only long-lived public values a peer ever learns; they are what the
safety number (§5) commits to.

---

## 4. Pairing

*Post-quantum (`PQ§6`):* this build writes the `0x08` invitation (§6.3) and answers it with the `0x09`
acceptance (§6.4), which carries an ML-KEM-768 ciphertext against the invitation's encapsulation key; both
sides install epoch 1 of the outer layer at pairing, so the first message is already protected. A `0x01` or
`0x06` invitation is still answered with `0x02` exactly as below (a classical chat that upgrades in-band
later). `complete_handshake` and `check_acceptance` pair the acceptance's type with the pending
invitation's: `0x08` answered by `0x02` is `Unprotected`, `0x01`/`0x06` answered by `0x09` is `Corrupt`,
both before any Olm work and with nothing written.

The full flow, then each step's rules. All vodozemac calls use `SessionConfig::version_1()` (Olm v1:
X25519 triple Diffie-Hellman pre-key exchange, HKDF-SHA256 ratchets, AES-256-CBC + HMAC-SHA256 truncated to
8 bytes per message).

```
A: create_invitation(chat_id)                         B: accept_invitation(chat_id, invitation)
   Account::new()                                        verify signature, chat_id
   generate_one_time_keys(1); mark_keys_as_published     Account::new()
   r = 32 random bytes; c = commit(r)                    (keeps c, waits for r)
   Invitation{chat_id, A_curve, A_ed, A_otk, c} + sig ─▶ session = create_outbound_session(A_curve, A_otk)
   state: Inviter, session None                          prekey = session.encrypt(handshake inner header)
                                                         Acceptance{chat_id, B_curve, B_ed, prekey} + sig
A: complete_handshake(chat_id, acceptance)          ◀─── state: Accepter, session Some, send_counter 1
   verify signature, chat_id
   create_inbound_session(B_curve, prekey)   ← consumes the one-time key
   check the decrypted handshake header
   state: session Some, peer keys, recv bitmap 1
A: every A→B message carries r                      ───▶ B: r opens c? keep r : mark the chat (§5.2)
```

### 4.1 Signatures

Both pairing blobs end in a 64-byte Ed25519 signature by the blob's own author (A's `a_ed25519` for the
invitation, B's `b_ed25519` for the acceptance) over **every byte before the signature, the 6-byte envelope
included** ([`pairing.rs#L24`](../../rust/fuzzy_crypto_core/src/pairing.rs#L24)). The envelope's type byte is
therefore the domain separator between the two signing domains: the same field bytes relabelled under the
other type do not verify. Verification is `ed25519-dalek`'s `verify_strict` through vodozemac's
`Ed25519PublicKey::verify` ([`pairing.rs#L34`](../../rust/fuzzy_crypto_core/src/pairing.rs#L34)), always over
the **received** bytes, never over a re-encoding. A key or signature that does not parse is
`InvalidSignature`.

Order of checks on every pasted pairing blob ([`pairing.rs#L92`](../../rust/fuzzy_crypto_core/src/pairing.rs#L92),
[`#L162`](../../rust/fuzzy_crypto_core/src/pairing.rs#L162)):

1. the Dart-supplied `chat_id` has the uuid shape (`Corrupt`) — before the store is touched;
2. text envelope and outer envelope decode (`UnsupportedFormat`; a newer version or an unknown type byte
   `NewerVersion`); the blob is of the expected type
   (`UnsupportedFormat`); the payload parses with no trailing bytes (`Corrupt`);
3. **signature** verifies under the key carried in the blob (`InvalidSignature`);
4. the blob's `chat_id` equals the caller's (`WrongChat`).

Nothing from the blob is used before step 3 passes. Note what step 3 does and does not prove: it binds the
blob to *some* Ed25519 key — the one inside the blob. Binding that key to a *person* is the safety number's
job (§5); until it is compared, an attacker who replaces both blobs in transit is in the middle (§17).

### 4.2 Invitation (A) and regeneration

`create_invitation` ([`api/pairing.rs#L32`](../../rust/fuzzy_crypto_core/src/api/pairing.rs#L32)):
a brand-new account, exactly one one-time key, a fresh pictures secret `r` (§5.2), and the signed blob (§6.3)
— since 2026-12-04 always type `0x06`, which carries the commitment to `r`. The state written is
`{role: Inviter, session: None, send_counter: 0, recv_highest: 0, recv_seen_bitmap: 0, last_invitation:
Some(blob), pictures_secret: Some(r)}`. Regenerating draws a new `r` with the new account. Calling it again while the chat is still pending **regenerates**: a new account replaces the
old one in the state file, so the old invitation can never be completed (an acceptance built on it fails with
`InvitationAlreadyUsed` — vodozemac reports `MissingOneTimeKey`, because the new account never held that key).
Calling it on a connected chat is `Internal` (a programming error; the UI never offers it).

### 4.3 Acceptance (B) and the handshake message

`accept_invitation` ([`api/pairing.rs#L47`](../../rust/fuzzy_crypto_core/src/api/pairing.rs#L47),
[`pairing.rs#L105`](../../rust/fuzzy_crypto_core/src/pairing.rs#L105)): after §4.1, a chat that already has state
on B is `Internal` (B never re-accepts; recovery from a stale invitation is delete-chat then accept). Then:

1. `Account::new()`; `session = account.create_outbound_session(version_1, a_curve25519, a_one_time_key)`.
   vodozemac refuses a non-contributory (low-order) Curve25519 point here; the crate reports `Corrupt`.
2. The **handshake inner header** (§7) is built: `chat_id`, `sender_ed25519 = B_ed`, `recipient_ed25519 =
   A_ed`, `direction = 0x01 (B→A)`, `counter = 0`, `content_type = 0x00 (handshake)`, empty body — 116 bytes
   for a 36-byte chat id. Vector: `inner_header_handshake`.
3. `session.encrypt(header)` — necessarily a **pre-key message** on a fresh outbound session (anything else is
   `Internal`). Its `to_bytes()` (282 bytes for the 116-byte plaintext: PKCS#7-padded to 128 bytes = eight AES-CBC blocks, plus Olm's
   envelope) goes into the signed `0x02` blob (§6.4).
4. State: `{role: Accepter, session: Some, peer_curve25519: A_curve, peer_ed25519: A_ed, send_counter: 1,
   recv_highest: 0, recv_seen_bitmap: 0, last_acceptance: Some(blob), pictures_commit: c}` — `c` from a
   `0x06` invitation, absent for a plain `0x01` one (§5.2). **`send_counter` starts at 1** because
   the handshake occupied B→A counter 0. The acceptance format is unchanged.

B's chat is *connected* from this moment: B can already encrypt to A (every such message stays a pre-key
message until B has decrypted something from A — Olm semantics, both decryptable by A's session).

### 4.4 Completion (A) and one-time-key consumption

`complete_handshake` ([`api/pairing.rs#L68`](../../rust/fuzzy_crypto_core/src/api/pairing.rs#L68),
[`pairing.rs#L178`](../../rust/fuzzy_crypto_core/src/pairing.rs#L178)), after §4.1 and inside one atomic
state mutation (§10.3 — the file is written only if every step passes, and is byte-identical otherwise):

1. `role == Inviter` and `session.is_none()`, else `InvitationAlreadyUsed` — this catches a second
   acceptance for a chat that already completed, and an accepter pasting an acceptance into its own chat,
   before any Olm work.
2. `PreKeyMessage::from_bytes(prekey_msg)` (`Corrupt`).
3. `account.create_inbound_session(version_1, b_curve25519, &prekey)`. vodozemac checks, in this order: the
   pre-key message's identity key equals `b_curve25519` (`MismatchedIdentityKey`), the session config
   version, that the account still holds the private one-time key (`MissingOneTimeKey`), the 3DH is
   contributory, and the embedded message decrypts — and **only then** removes the private one-time key
   (`vodozemac-0.11.2/src/olm/account/mod.rs`, `create_inbound_session` → `remove_one_time_key_helper`; unchanged
   from 0.10.0).
   The crate maps `MissingOneTimeKey` and `MismatchedIdentityKey` to `InvitationAlreadyUsed`, everything else
   to `Corrupt`.
4. The decrypted plaintext must be a valid inner header (`Corrupt`, including an unknown inner version) with
   `chat_id == state.chat_id`, `sender_ed25519 == acceptance.b_ed25519` **and** `recipient_ed25519 ==
   state.our_ed25519` (both compared in constant time via `subtle::ConstantTimeEq`, the two results
   `&`-combined before one boolean conversion), `direction == B→A`, `counter == 0`, `content_type ==
   handshake`. Any mismatch is `Corrupt`.
5. Only now: `state.account` (one-time key gone), `state.session`, `peer_curve25519`, `peer_ed25519`,
   `send_counter = 0`, `recv_highest = 0`, `recv_seen_bitmap = 1` (counter 0 is the handshake, already seen).

Because the mutated account is written back only after step 4, and the state file only after step 5, **a
rejected acceptance never consumes the one-time key** (regression-tested with eleven dishonest headers over
an honest session: `api::pairing::tests::wrong_inner_header_is_corrupt_and_keeps_the_otk`).

### 4.5 The "already used" cases

| Situation | What A sees | Why |
|---|---|---|
| The same acceptance pasted twice | `InvitationAlreadyUsed` | step 1: a session exists. State file byte-identical. |
| Two people accept the same invitation; A pastes the second one | `InvitationAlreadyUsed` | step 1 (a session exists from the first). |
| A regenerated the invitation; B accepted the old one | `InvitationAlreadyUsed` | step 3: the new account never held that one-time key (`MissingOneTimeKey`). |
| An acceptance re-signed by a third party under its own identity, keeping B's pre-key message | `InvitationAlreadyUsed` | step 3: the pre-key message names B's identity key, not the signer's (`MismatchedIdentityKey`). The one-time key survives; B's real acceptance still completes. |
| A blob from another chat | `WrongChat` | §4.1 step 4; nothing written. |
| B pastes A's invitation into a chat that already has state | `Internal` | §4.3. |
| An acceptance whose handshake header is dishonest (wrong chat, wrong keys, wrong direction, counter ≠ 0, wrong content type) | `Corrupt` | §4.4 step 4; the one-time key survives. |

**Is a second reply a real answer?** (`check_acceptance`, [`api/pairing.rs`](../../rust/fuzzy_crypto_core/src/api/pairing.rs);
security review 2026-10-26). Before the app warns a connected inviter that "someone else answered your invite", it
asks the core, read-only: §4.1 steps 1–4 on the reply, then the chat must be the inviter's, and the reply's
pre-key message must name the one-time key of the invitation this chat made (`last_invitation`) and the identity
key the reply itself carries (both compared in constant time). Nothing is decrypted, no key is consumed, nothing
is written. A reply anyone could build from a chat id seen elsewhere, an invitation passed off as a reply, or a
reply to another invitation fails (`UnsupportedFormat`, `InvalidSignature`, `WrongChat`, `Corrupt`) and the app
says the reply is not valid instead of raising the alarm. What it does not prove: who answered — anyone who had
the invitation can build a real answer, which is exactly what the warning is for. Test:
`api::pairing::tests::only_a_genuine_second_reply_counts_as_an_answer`.

### 4.6 What the pairing does not do

- It does not authenticate *who* A and B are; it authenticates that whoever produced each blob controls the
  Ed25519 key inside it. See §5 and §17.
- It has no timeout: a pending chat keeps its account and one-time key until the acceptance arrives, the
  invitation is regenerated or the chat is deleted. The app's links (`https://ink.fuzzzycore.com/…#<payload>`)
  carry no expiry either.
- It never publishes a fallback key or a second one-time key; the account's one-time-key count is 0 after
  completion.

---

## 5. Safety number and safety pictures

*Post-quantum (`PQ§11`):* a chat that holds the outer layer's first transcript `bind = th_1` shows **version 3**
of the number (version 1's digits over `SHA-512("FUZZZYINK_SAFETY_NUMBER_V3" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ low ‖
high ‖ bind)`), and a chat created protected shows **version 4** of the pictures (commitment
`SHA-256("FUZZZYINK_PICTURES_COMMIT_V4" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ ctx ‖ r)` with `ctx = SHA-256(a_curve25519 ‖
a_ed25519 ‖ a_one_time_key ‖ kem_ek)`, pictures from `SHA-512("FUZZZYINK_SAFETY_PICTURES_V4" ‖ … ‖ bind ‖ r)`).
`mark_verified(chat_id, verified, version)` takes the version the screen showed: 3 sets the quantum check
(`verified_pq`), 1 never does, any other value — and 1 for a chat created protected — is `Internal`. Vectors:
`safety_number_v3`, `safety_pictures_v4`.

After the handshake both devices hold `A_ed25519` and `B_ed25519` — the exact keys that signed the blobs and
that the handshake header bound to the 3DH. The safety check is a fingerprint of those two keys and the chat
id that the two people compare out of band. The core offers two versions of it:

- **Version 1, the safety number** (§5.1): 60 digits — the full-strength check, kept as the optional deeper
  check.
- **Version 2, the safety pictures** (§5.2): 4 pictures out of a set of 256, said aloud on a call — the
  everyday check. Only 32 bits, made safe by a commitment: a man in the middle gets one guess.

Both share the inputs, the key sort and the verified flag below.

### 5.1 Version 1: the safety number

Computed by `safety_number_for` ([`safety.rs#L174`](../../rust/fuzzy_crypto_core/src/safety.rs#L174)):

```
low, high = sort_lexicographic(key_1, key_2)                     // byte-wise on the two [u8; 32]
digest    = SHA-512( "FUZZZYINK_SAFETY_NUMBER_V1" ‖ 0x00 ‖ chat_id_utf8 ‖ 0x00 ‖ low ‖ high )
group[i]  = ( u40 BE of digest[5i .. 5i+5] ) mod 100000            for i in 0..12
text      = zero-padded 5-digit groups joined by single spaces      // 60 digits, 71 characters
```

Constants: domain `FUZZZYINK_SAFETY_NUMBER_V1` ([`safety.rs#L38`](../../rust/fuzzy_crypto_core/src/safety.rs#L38)),
12 groups ([`#L40`](../../rust/fuzzy_crypto_core/src/safety.rs#L40)) of 5 digest bytes each
([`#L42`](../../rust/fuzzy_crypto_core/src/safety.rs#L42)), modulus 100 000
([`#L43`](../../rust/fuzzy_crypto_core/src/safety.rs#L43)); the last 4 bytes of the digest are unused. This
is libsignal's `DisplayableFingerprint` group encoding (5 bytes → `% 100000`), applied to one combined
digest instead of two per-side ones. Vector: `safety_number` (chat id `6f1e9b2c-…`, keys `00 01 … 1f` and
`ff fe … e0` → `77854 71920 59655 43036 43670 32437 81099 92950 15670 73365 44425 64132`).

- **Symmetry.** The sort makes the argument order irrelevant, so A (who calls it with `(our, peer)`) and B (who
  calls it with the same two keys the other way round) get the same string.
- **Strength.** 12 × log₂(100 000) ≈ 199 bits of the digest. An active attacker who substituted identity keys
  on both legs of the pairing (§17) must make both devices display the same 60 digits: A shows
  `f(sort(A_ed, M_B))` and B shows `f(sort(M_A, B_ed))`, and the attacker chooses *both* `M_A` and `M_B`. That is a
  birthday problem over two attacker-chosen key sets — with 2^k candidates for each substituted key a match is
  expected once 2^(2k) ≈ 2^199, i.e. after **about 2^100 key generations plus SHA-512 evaluations** on each side
  (not a 2^199 collision search). Still far beyond reach; the figure is stated as the birthday bound because the
  threat model inherits it. Substituting on one leg only changes the number on that side.
- **Binding.** The number commits to the identity keys only; but the signatures cover `a_curve25519 ‖
  a_one_time_key` and `b_curve25519 ‖ prekey_msg`, and the handshake header ties `b_ed25519` to the session
  — so the number transitively pins the 3DH inputs. It also commits to the chat id, so one chat's number
  cannot be reused as another's.
- **Availability.** B has A's identity key from the moment it accepts; A has B's once the handshake completes.
  Before that `safety_number` (and `safety_pictures`, §5.2) is `UnknownChat`.
- **The verified flag** (`mark_verified`, [`safety.rs#L216`](../../rust/fuzzy_crypto_core/src/safety.rs#L216)) is a
  per-device boolean in the sealed state, persisted before the call returns. It is refused (`UnknownChat`)
  while no peer key exists, so a flag can never pre-date the keys it vouches for. The only ways an identity
  key of an existing chat can change — regenerating a pending invitation, or deleting and re-pairing — replace
  the whole state with `verified = false`, so the flag cannot outlive the keys either.
- Nothing secret is hashed; both keys travel in the clear inside the pairing blobs.
- **Version.** The computation above is safety-number **version 1**
  (`SAFETY_NUMBER_VERSION`, [`safety.rs`](../../rust/fuzzy_crypto_core/src/safety.rs)); the `V1` at the end of the
  domain string is that number, and a test pins the two together. The core never returns the digits alone:
  `safety_number` answers `SafetyNumber { version, digits }` ([`api/safety.rs`](../../rust/fuzzy_crypto_core/src/api/safety.rs)),
  and the app shows "Version 1" under the digits with the instruction to update both apps if the partner sees
  another version or none. Two builds that derive the digits differently therefore show different versions,
  never silently different digits that look exactly like an attack. **Any** change to the derivation — the
  domain string (including a rename of the app), the inputs, their order, the digest or the group encoding —
  bumps the version (§12); the golden test fails until the version is bumped and the golden re-pinned.
- **History.** Release 1.1.0 (app id `com.fuzzzytechnologies.fuzzy_chat`) hashed the domain
  `FUZZZYSEAL_SAFETY_NUMBER_V1`; 1.1.1 renamed it to `FUZZZYINK_SAFETY_NUMBER_V1` without a version change and
  without showing a version, so a 1.1.0 device and a later one disagreed silently. 1.1.0 is retired (its app id
  never updates to the current one) and is not supported: its computation is the unlabelled predecessor, not a
  version. The current computation keeps exactly the digits of 1.1.1–1.1.4 and is labelled version 1, so those
  builds agree with this one digit for digit.

### 5.2 Version 2: the safety pictures

Sixty digits are strong, but people rarely read sixty digits to each other. Version 2 shows **4 pictures out of
a set of 256** that both people say aloud on a call, then tap Same or Different. Four bytes are only 32 bits, and
a bare fingerprint of 32 bits could be ground by an attacker who controls the keys. So the pictures also depend
on a random secret `r` of the inviter that is **committed** in the invitation and **revealed** only after the
acceptance has fixed both identity keys — the commitment idea of ZRTP and of Matrix's SAS verification, spread
over the app's two pairing blobs and the first message.

```
A, at create_invitation:  r = 32 CSPRNG bytes                                     (state: pictures_secret)
                          c = SHA-256("FUZZZYINK_PICTURES_COMMIT_V2" ‖ 0x00 ‖ chat_id_utf8 ‖ 0x00 ‖ A_ed25519 ‖ r)
                                                                                  (in the 0x06 invitation, signed)
B, at accept_invitation:  keeps c                                                 (state: pictures_commit)
A, every A→B message:     inner header version 0x02 carries r                     (§7.1)
B, on each such message:  c(chat_id, A_ed25519, r) == c ?  keep r  :  mark the chat (§7.2 step 9a)
both:   low, high = sort_lexicographic(A_ed25519, B_ed25519)                      // as in §5.1
        digest    = SHA-512("FUZZZYINK_SAFETY_PICTURES_V2" ‖ 0x00 ‖ chat_id_utf8 ‖ 0x00 ‖ low ‖ high ‖ r)
        picture[i] = digest[i]                                     for i in 0..4   // each an index 0..255
```

Code: `pictures_commit` ([`safety.rs#L71`](../../rust/fuzzy_crypto_core/src/safety.rs#L71)), `safety_pictures_for`
([`#L101`](../../rust/fuzzy_crypto_core/src/safety.rs#L101)), `safety_pictures` ([`#L140`](../../rust/fuzzy_crypto_core/src/safety.rs#L140)), the reveal check in
`decrypt_payload` ([`messages.rs#L230`](../../rust/fuzzy_crypto_core/src/messages.rs#L230)). Constants: version 2
(`SAFETY_PICTURES_VERSION`, [`safety.rs#L49`](../../rust/fuzzy_crypto_core/src/safety.rs#L49)), domains `FUZZZYINK_SAFETY_PICTURES_V2`
([`#L51`](../../rust/fuzzy_crypto_core/src/safety.rs#L51)) and `FUZZZYINK_PICTURES_COMMIT_V2` ([`#L54`](../../rust/fuzzy_crypto_core/src/safety.rs#L54)), 4 pictures
([`#L56`](../../rust/fuzzy_crypto_core/src/safety.rs#L56)); the last 60 digest bytes are unused. No slow step: one SHA-256 and one SHA-512.
Both domains end in the version, and tests pin both to `SAFETY_PICTURES_VERSION`.

**Why the commitment covers the chat id and A's key** (since 2026-12-04, before any release): so a commitment
means nothing outside the invitation it was made for. A man in the middle who copies A's `c` into his own
invitation towards B gains nothing even in principle: B checks the reveal against the key in the invitation it
accepted (his `M_A`), so A's `r` can never open the copy, and B lands on `CommitMismatch`.

**What the app gets** (`safety_pictures`, [`api/safety.rs#L76`](../../rust/fuzzy_crypto_core/src/api/safety.rs#L76)):
`SafetyPictures { version: 2, status, indices }`, with `indices` (4 bytes, in the order shown and said) only when
`status` is `Ready`:

| Status | When | What the app does |
|---|---|---|
| `Ready` | A: as soon as the acceptance is completed. B: once it has opened an A→B message whose `r` opens `c` | show the 4 pictures |
| `WaitingForFirstMessage` | B, before it has opened any message from A | say the pictures come with A's first message; the number (§5.1) works already |
| `OldInvite` | the chat was paired through a plain `0x01` invitation (an older A), or created before this version | no pictures; only the number can be checked |
| `CommitMismatch` | B opened an A→B message whose `r` does **not** open `c` | never show pictures for this chat; warn that someone may be in the middle; the number stays available |

A chat without a peer key is `UnknownChat`, as in §5.1.

**Marking a chat checked** (`mark_verified_by_pictures`, [`safety.rs#L241`](../../rust/fuzzy_crypto_core/src/safety.rs#L241)). "Same
pictures" goes through its own call, which the core refuses (`Internal`) unless this phone's status is `Ready`:
`WaitingForFirstMessage`, `OldInvite` and `CommitMismatch` can never mark a chat checked through the pictures,
whatever the screen does. The full number keeps `mark_verified` and is allowed whenever there is a peer key.
The state records which check set the flag (`verified_by_pictures`, §10.3; `checked_by`, Nobody / Pictures /
FullNumber, [`safety.rs#L255`](../../rust/fuzzy_crypto_core/src/safety.rs#L255)). A wrong `r` arriving after the pictures were compared
(below) withdraws a pictures-based check (`verified` becomes false) and leaves a number-based one.

**Mismatch behaviour, exactly.** A reveal that does not open the commitment is not a refusal: the message
authenticated under the Olm session, so its text (or file key) is returned as usual, but the chat's state gets
`pictures_mismatch = true` in the same atomic write, and that flag is **sticky** — no later reveal, right or
wrong, clears it, and `safety_pictures` answers `CommitMismatch` from then on. If the chat was checked by the
pictures, that check is withdrawn in the same write; a check made with the full number stays. Refusing the message instead would
not protect anyone (the sender is whoever holds the session either way) and would make the chat unreadable. An
honest pair can never reach this state; only an attacker who committed to one secret and revealed another, or a
bug, can. A *missing* reveal on an A→B message of a committed chat, or a reveal on any message that should not
carry one (B→A, or a chat from a `0x01` invitation), is a dishonest header: `Corrupt`, nothing written (§7.2).

**Why A reveals on every message, not only the first, and not only until "checked".** Messages are single-use
blobs carried by hand: B may miss the first one, open them out of order, or open a later one first. Revealing on
each A→B message costs 32 bytes of Olm plaintext (the secret; the version byte only changes value), so 32
bytes more ciphertext after AES-CBC padding, and needs no extra state. Once B holds `r`, later reveals are
checked again (they must still open `c`) and otherwise ignored. Tying the reveal to the verified flag would add a
state dependency for no security gain: `r` protects nothing once the acceptance is completed (below).

**Strength.** The attacker of §17.1 replaces both pairing blobs: towards B it sends an invitation under its own
key `M_A` (with some commitment `c'`), towards A an acceptance under its own key `M_B`. A shows
`pictures(A_ed, M_B, r)`; B shows `pictures(M_A, B_ed, r')` for whatever `r'` opens `c'`. The order of the
pairing fixes everything the attacker chooses before it can know `r`:

1. A's `r` is drawn at invitation time and leaves A only inside Olm messages, which A can send only after it has
   completed the handshake with *one* acceptance (§4.4: one one-time key, consumed once). So `M_B` — the only
   input to A's pictures that the attacker controls — is fixed before `r` is revealed. To the attacker, A's 4
   pictures are then a uniformly random 32-bit value it cannot influence.
2. B's side is fixed by `M_A`, `B_ed` (fresh per chat, chosen by B) and `r'`, which must open `c'`. The attacker
   must make `c'` itself (a copy of A's `c` is bound to A's key and never opens for B, above), so it knows `r'`
   in advance — but that does not help it predict A's pictures.
3. The attack is undetected only if two values agree of which one is uniformly random and unknown to the
   attacker when it commits. **One try per pairing, success 2⁻³², whatever its computing power.** The attacker
   cannot retry within the chat: every new try means a new invitation from A (a new `r`) and a new acceptance,
   i.e. the users pairing again.

**How a failed try shows** (corrected 2026-12-04 after the independent review). Not only as "Different" on the
call: once A's first message has passed through him, the attacker knows both sides' pictures before the call and
can choose how his loss looks. He can withhold `r` towards B — every A→B message he relays then lacks the
reveal, B refuses each one (`Corrupt`, nothing written) and stays at `WaitingForFirstMessage`, so it looks like a
delivery problem — or send a wrong `r`, so B shows `CommitMismatch`. Neither raises his chance (still one guess),
but either lets him probe pairings without a clear "Different". So the app treats both as warnings that point to
the full number:

- `CommitMismatch` is a danger screen ("Someone may be in between"), never a neutral error, with "Compare the full
  number" as its main button and Remove beside it.
- On `WaitingForFirstMessage` the screen offers "Tamar already sent a message?". That one tap is the trigger: it
  turns into a warning ("Then the pictures should be here. Someone may be in between. Compare the full number.")
  and makes the full number the main button. The app cannot tell by itself that A sent something B could not
  open (refused messages write nothing, by design, §7.2), so it asks the person, who knows from the call.

Assumptions: SHA-256 hides `r` (preimage) and binds it (no second `r`, chat or key for the same `c`); A never sends `r`
before completing the handshake; one one-time key per invitation (§4.4). Remaining limits, stated plainly:

- **B sees the pictures only after A's first message.** Until then B can compare only the number. A has them
  at once. The app should say so rather than show nothing.
- **Downgrade to an old invitation.** The attacker can send B a plain `0x01` invitation instead of a `0x06` one.
  B then shows "no pictures, only the number" while A shows pictures. The check must therefore count as passed
  only when **both** phones show four pictures and they agree; "my phone shows no pictures" is not Same. Any
  build that knows the pictures sends `0x06` invitations, so an `OldInvite` chat is either with an old build or
  under attack, and the number is the way to check it. The core enforces the first half (above: no pictures
  check unless `Ready`). When B accepts a plain `0x01` invitation the accept screen says so at once ("This invite
  is from an older Fuzzzy Ink. You can check this person only with the full number.";
  `invitation_carries_pictures`, [`api/formats.rs#L69`](../../rust/fuzzy_crypto_core/src/api/formats.rs#L69)). New pairings from `0x01`
  invitations are still accepted; a date after which they are refused is an open owner decision.
- **32 bits remain 32 bits.** 2⁻³² per pairing is far below the number's 2⁻¹⁰⁰-level bound (§5.1), but an
  attacker gets no offline work to improve on it; the number stays available for people who want more.

Vectors: `safety_pictures` — the §5.1 inputs (chat id `6f1e9b2c-…`, keys `00 01 … 1f` and `ff fe … e0`) with
`r = 77×32` → `234 131 133 2`; with `00 01 … 1f` as A's key, `c = 2b3860f2…c3b149ec`. Also `invitation_committed` (§6.3) and
`inner_header_text_reveal` (§7.1). Pinned in `safety::tests::safety_pictures::golden` and re-derived from this
text with Python `hashlib` and `cryptography` (scratchpad `golden_pictures_commit.py`,
`golden_committed_invitation.py`). Tests of the flow: `safety::tests::commitment::*` (both sides agree after
the first message, a later message opened first, a file key's reveal, a wrong `r` is flagged and the mismatch
sticks, a missing or stray reveal is `Corrupt`, a withheld `r` keeps B waiting with every message refused, an old
invitation pairs without pictures, pictures mark a chat checked only when `Ready`, a late wrong `r` withdraws only
a pictures-based check, a man in the middle with his own commitment ends with different pictures and with a
copied one on `CommitMismatch`), `api::safety::tests::safety_number::symmetric` (through the store, across a
reload).

- **Version.** `SAFETY_PICTURES_VERSION` is hashed as the domain's `V2` and pinned by
  `safety::tests::safety_pictures::domain_carries_the_version`; any change to the commitment, the reveal, the
  digest input, its order or which bytes are read bumps it (§12). Versions 1 and 2 never share a number, so
  digits and pictures can never be mistaken for each other.

---

## 6. Wire formats

### 6.1 Text envelope

Every blob is exchanged as text: the ASCII prefix `Fuzz/` ([`formats.rs#L15`](../../rust/fuzzy_crypto_core/src/formats.rs#L15))
followed by **base64url without padding** (RFC 4648 §5 alphabet `A–Z a–z 0–9 - _`, no `=`) of the binary
blob. Decoding ([`formats.rs#L131`](../../rust/fuzzy_crypto_core/src/formats.rs#L131)):

1. every ASCII whitespace byte (space, `\t`, `\n`, `\x0c`, `\r`) anywhere in the text is dropped — so a blob
   wrapped by an e-mail or SMS client still decodes (vertical tab `\x0b` is *not* whitespace here);
2. the remaining bytes must start with `Fuzz/`, else `UnsupportedFormat`;
3. the rest must be canonical base64url with no padding — `=`, `+`, `/`, any other byte, or non-zero
   trailing bits are `UnsupportedFormat`.

There is no encoding byte in version 1: base64url is the only text encoding, and its alphabet is the
discriminator (see §12).

### 6.2 Outer envelope (every blob and every container)

| Offset | Size | Field | Value |
|---|---|---|---|
| 0..4 | 4 | magic | `46 55 5a 5a` = `FUZZ` ([`formats.rs#L17`](../../rust/fuzzy_crypto_core/src/formats.rs#L17)) |
| 4 | 1 | version | `0x01` ([`formats.rs#L19`](../../rust/fuzzy_crypto_core/src/formats.rs#L19)) |
| 5 | 1 | type | `0x01` invitation · `0x06` invitation with the pictures commitment (§6.3) · `0x02` acceptance · `0x03` message · `0x04` file container · `0x05` password-sealed blob · `0x07` protected message · `0x08` post-quantum invitation · `0x09` post-quantum acceptance · `0x0A` protected file container (§18) · `0x10` wrapped key (storage only) · `0x11` recovery box (storage only) · `0x20` local seal (storage only) ([`formats.rs#L37`](../../rust/fuzzy_crypto_core/src/formats.rs#L37)) |
| 6.. | | payload | per type |

Envelope length 6 ([`formats.rs#L21`](../../rust/fuzzy_crypto_core/src/formats.rs#L21)). Any other magic,
version is `UnsupportedFormat`, except a version above `0x01` or a type byte this build does not know, which
is `NewerVersion` (made by a newer app, §12) ([`formats.rs#L158`](../../rust/fuzzy_crypto_core/src/formats.rs#L158));
a blob of the wrong type for the call (an invitation given to the message decoder) is also
`UnsupportedFormat`. Types `0x10`, `0x11` and `0x20` are refused by the paste path (`decode_pasted`) — they are
valid only where the device stores them.

All payload fields are fixed-size or carry a big-endian length prefix (`u8` for chat ids, `u16` for Olm bodies
and names, `u32` for inner-header bodies). No JSON, no serde, no varints on the wire. Every decoder reads
through a bounds-checked cursor: a short input is `Corrupt`, trailing bytes after a fixed layout are
`Corrupt`, and no input can cause a panic or a length-driven allocation.

### 6.3 Invitation `0x01`

Vector: `invitation` (A's Ed25519 seed `01×32`, Curve25519 secret `02×32`, one-time secret `03×32`). Offsets
assume the 36-byte uuid.

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 01` |
| 6 | 1 | `chat_id_len` | 1..=255 (`0x24` = 36 for a uuid) |
| 7..43 | 36 | `chat_id` | UTF-8; non-empty; not validated for uuid shape by the codec (§2) |
| 43..75 | 32 | `a_curve25519` | A's Curve25519 identity public key |
| 75..107 | 32 | `a_ed25519` | A's Ed25519 identity public key — the signing key of this blob |
| 107..139 | 32 | `a_one_time_key` | the published Curve25519 one-time key |
| 139..203 | 64 | `sig` | Ed25519(`a_ed25519`) over bytes `0..139` (§4.1) |

203 bytes → 271 base64url characters after `Fuzz/`. The decoder rejects trailing bytes.

**Type `0x06` — the invitation the app writes since 2026-12-04** ([`formats.rs#L39`](../../rust/fuzzy_crypto_core/src/formats.rs#L39)).
The same fields, plus the safety-pictures commitment (§5.2) before the signature. Vector: `invitation_committed`
(the fixed A account above, `r = 77×32`).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 06` |
| 6..139 | 133 | as `0x01` | `chat_id_len`, `chat_id`, `a_curve25519`, `a_ed25519`, `a_one_time_key` |
| 139..171 | 32 | `pictures_commit` | `SHA-256("FUZZZYINK_PICTURES_COMMIT_V2" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ a_ed25519 ‖ r)` |
| 171..235 | 64 | `sig` | Ed25519(`a_ed25519`) over bytes `0..171` (§4.1) |

235 bytes → 314 base64url characters. It decodes as the same kind (an invitation) with the commitment present;
both type bytes are read by this build, and a plain `0x01` invitation from an older build still pairs (without
pictures). Because the type byte is inside the signed range, `0x06` is its own signing domain: stripping the
commitment and relabelling the blob `0x01` breaks the signature (and leaves 32 trailing bytes, `Corrupt`). An
older build answers `NewerVersion` for `0x06` ("needs a newer Fuzzzy Ink"), as §12 intends for a new type byte.

**Type `0x08` — the invitation this build writes** (`PQ§5.1`). The `0x06` fields with A's ML-KEM-768
encapsulation key `kem_ek` (1184 bytes, `139..1323`) before the commitment, and the commitment is version 4
(§5): `pictures_commit 1323..1355`, `sig 1355..1419` over bytes `0..1355`. 1419 bytes, 1892 base64url characters.
The accepter checks `kem_ek` with the FIPS 203 modulus check (`Corrupt` if it fails). Vector: `invitation_pq`.

### 6.4 Acceptance `0x02`

Vector: `acceptance` — B's Ed25519 seed `04×32`, Curve25519 secret `05×32`, a **5-byte placeholder** in
place of the pre-key message (vodozemac's pre-key message is randomised and cannot be pinned; the vector pins
the layout, the length prefix and the signed range with a real signature). A real acceptance carries a 282-byte
pre-key message and is 455 bytes.

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 02` |
| 6 | 1 | `chat_id_len` | 1..=255 |
| 7..43 | 36 | `chat_id` | UTF-8, non-empty |
| 43..75 | 32 | `b_curve25519` | B's Curve25519 identity public key (the pre-key message names it too; §4.4 step 3) |
| 75..107 | 32 | `b_ed25519` | B's Ed25519 identity public key — the signing key of this blob |
| 107..109 | 2 | `prekey_len` | `u16 BE`, 1..=65535 (0 is `Corrupt`) |
| 109..109+n | n | `prekey_msg` | vodozemac `PreKeyMessage::to_bytes()` — Olm's own encoding, containing B's identity key, B's base key, A's one-time key and the encrypted handshake header |
| 109+n..173+n | 64 | `sig` | Ed25519(`b_ed25519`) over bytes `0..109+n` |

**Type `0x09`** (`PQ§5.2`): the `0x02` fields with the ML-KEM-768 ciphertext `kem_ct` (1088 bytes, `107..1195`)
before `prekey_len`; `sig` over every byte before it. 1543 bytes with a real 282-byte pre-key message. Vector:
`acceptance_pq` (placeholder pre-key body, real ciphertext and signature).

### 6.5 Message `0x03`

Vector: `message` (a 4-byte placeholder body; a real body is vodozemac's `Message::to_bytes()` or
`PreKeyMessage::to_bytes()`).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 03` |
| 6 | 1 | `olm_type` | `0x00` pre-key message · `0x01` normal message ([`formats.rs#L78`](../../rust/fuzzy_crypto_core/src/formats.rs#L78)); anything else `Corrupt` |
| 7.. | ≥ 1 | `olm_body` | the Olm message bytes; empty is `Corrupt` |

Nothing else is in the clear — **no chat id, no counter, no sender**: a chat id on every message would be a
cross-blob tracking identifier. The paste target is the open chat, and the inner header (§7) enforces the
binding after decryption. The Olm plaintext of every message is an inner header.

**The protected message `0x07`** (`PQ§5.3`), which every chat with an outer epoch sends instead: `flags 6`
(bit 0 = a ciphertext follows; other bits `Corrupt`), `epoch u32 7..11` (≥ 1), `n u32 11..15`, a random
`nonce 15..39`, `[kem_ct 39..1127]`, then `sealed` = AEAD(`mk_n`, nonce, AAD = every byte before it,
`olm_type ‖ olm_body`), at least 18 bytes. The Olm ratchet key and chain index are no longer in the clear.
Vectors: `message_protected`, `message_protected_answer`.

**Size limit** (2026-12-22). A message text is at most 1 048 576 UTF-8 bytes
([`messages.rs` `MAX_TEXT_LEN`](../../rust/fuzzy_crypto_core/src/messages.rs)); `encrypt_text` refuses a longer
one, and `decrypt_text` refuses a message blob (`0x03` or `0x07`, decoded) longer than that plus 16 384 bytes,
which leaves more than 8 KiB beyond the largest message this build makes (a first message, an offer's key or
an answer's ciphertext attached). Both are `UnsupportedFormat`, before any key is touched. The published
1.1.7 app has no limit: a text of more than 1 MiB pasted there is not opened here, and the message after it
opens as after any lost message. Longer content goes as a file (§9). The reason is §10.3a.

Every text within the limit can travel every way the app offers (security analysis round 3): pasted, or as a
text file made by "Send as a file". The text file read by the peek (§8.1) is at most
`MAX_MESSAGE_BLOB_LEN · 4 / 3 + 65 536` = 1 485 482 bytes, made from the message limit
([`api/formats.rs` `MAX_TEXT_FILE_LEN`](../../rust/fuzzy_crypto_core/src/api/formats.rs)): the largest blob as
base64url text (1 398 481 characters for a text of 1 048 576 bytes) with room for the prefix and for line
breaks a messenger added. The app's limit for a paste is the same figure. Before, the file limit was a
separate 1 MiB, and a text between about 786 kB and 1 MiB locked and pasted but read as "not Fuzzzy Ink" when
shared as a file.

### 6.6 File container `0x04`

See §9 for the chunks; this is the header. Two key modes. `header_len` is not stored: the decoder recomputes
it from the fields it read ([`formats.rs#L519`](../../rust/fuzzy_crypto_core/src/formats.rs#L519)).

**Chat mode** (`key_mode 0x01`) — vector: `file_header_chat` (3-byte placeholder Olm body; a real one is a
pre-key or normal message whose plaintext is an inner header with content type `0x02`, vector
`inner_header_file_key`).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 04` |
| 6 | 1 | `key_mode` | `0x01` |
| 7..11 | 4 | `chunk_size` | `u32 BE`; encoder writes 1 048 576 ([`formats.rs#L25`](../../rust/fuzzy_crypto_core/src/formats.rs#L25)); decoder accepts 65 536 ≤ n ≤ 16 777 216 ([`#L27`](../../rust/fuzzy_crypto_core/src/formats.rs#L27), [`#L29`](../../rust/fuzzy_crypto_core/src/formats.rs#L29)), else `Corrupt` |
| 11..30 | 19 | `nonce_prefix` | random per file; the STREAM nonce prefix (§9.1) |
| 30 | 1 | `olm_type` | as §6.5 |
| 31..33 | 2 | `olm_len` | `u16 BE`, 1..=65535 |
| 33..33+n | n | `olm_body` | the Olm message carrying the file key (§9.4) |

`header_len = 33 + n`.

**Password mode** (`key_mode 0x02`) — vector: `file_header_password` (55 bytes).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 04` |
| 6 | 1 | `key_mode` | `0x02` |
| 7..11 | 4 | `chunk_size` | as above |
| 11..30 | 19 | `nonce_prefix` | random per file |
| 30..46 | 16 | `salt` | random per file; Argon2id salt |
| 46..50 | 4 | `m_cost` | `u32 BE`, KiB; encoder writes 65 536 |
| 50..54 | 4 | `t_cost` | `u32 BE`; encoder writes 4 |
| 54 | 1 | `p_cost` | encoder writes 1 |

`header_len = 55`. An unknown `key_mode` byte is `Corrupt`. The file key is `Argon2id(password, salt, m, t, p)`
(§11).

### 6.7 Password-sealed blob `0x05`

Vector: `password_sealed_text` (password `pw`, salt `11×16`, nonce `22×24`, plaintext `hello`; text form in
`password_sealed_text.txt`).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 05` |
| 6..22 | 16 | `salt` | random per seal |
| 22..26 | 4 | `m_cost` | `u32 BE`, KiB (encoder: 65 536) |
| 26..30 | 4 | `t_cost` | `u32 BE` (encoder: 4) |
| 30 | 1 | `p_cost` | (encoder: 1) |
| 31..55 | 24 | `nonce` | random per seal |
| 55.. | ≥ 16 | `ct ‖ tag` | AEAD(key = Argon2id(password, salt, m, t, p), nonce, **aad = bytes 0..31 of this blob**, plaintext) |

The AAD is the blob's own first 31 bytes — envelope, salt and the three cost fields
([`passwords.rs#L18`](../../rust/fuzzy_crypto_core/src/passwords.rs#L18)) — read from the received bytes, not
re-encoded. It binds the type byte (so a `0x10` blob re-typed as `0x05` fails its tag even under the same
password and salt) and the recorded cost parameters (so they cannot be swapped). The nonce is not in the AAD:
it is an AEAD input already, and any change to it fails the tag by itself. Fewer than 16 bytes after the nonce
is `Corrupt`. Decryption rules and error mapping: §11.

Sealing refuses an empty password (`WrongPassword`, before any Argon2 run); so does encrypting a
password-mode file container (§9). Strength beyond that is the app's judgement. Opening is unchanged, so a blob
or file an earlier build sealed under an empty password still opens.

### 6.8 Wrapped key `0x10` (storage only)

Vectors: `wrapped_master_key` (key `33×32`, password `pw`, salt `11×16`, nonce `22×24`, AAD `master-key`) and
`wrapped_vault_key` (same inputs, AAD `vault-key` — same header and ciphertext, different tag).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 10` |
| 6..22 | 16 | `salt` | random per wrap |
| 22..26 | 4 | `m_cost` | `u32 BE`, KiB (encoder: 65 536) |
| 26..30 | 4 | `t_cost` | (encoder: 4) |
| 30 | 1 | `p_cost` | (encoder: 1) |
| 31..55 | 24 | `nonce` | random per wrap |
| 55..103 | 48 | `ct ‖ tag` | AEAD(key = Argon2id(password, salt, m, t, p), nonce, aad = role string, the 32-byte key) — exactly 48 bytes ([`formats.rs#L31`](../../rust/fuzzy_crypto_core/src/formats.rs#L31)); anything else `Corrupt` |

103 bytes. The AAD names the key's **role**: `master-key` ([`master.rs#L31`](../../rust/fuzzy_crypto_core/src/master.rs#L31))
for the master key under the master password, `master-key-recovery`
([`master.rs#L33`](../../rust/fuzzy_crypto_core/src/master.rs#L33)) for the master key under the recovery key, `vault-key`
([`vault.rs#L23`](../../rust/fuzzy_crypto_core/src/vault.rs#L23)) for a vault key under the vault's own password,
`store-key-quick-unlock` and `vault-key-quick-unlock`
([`api/quick_unlock.rs`](../../rust/fuzzy_crypto_core/src/api/quick_unlock.rs)) for the store key and a vault
key under a quick-unlock secret (§10.2a), so a
blob wrapped for one role never unwraps as another. For the recovery wrap the Argon2id "password" is the recovery
key's 20 decoded bytes (§10.2). An empty password is refused (`WrongPassword`) before any Argon2 run: no wrap
under `""` can be made. Never valid on the wire.

### 6.9 Local seal `0x20` (storage only)

Vectors: `local_seal_chat` (history key `55×32`, nonce `44×24`, plaintext `hello`, AAD `local-seal` ‖ chat id ‖ row),
`vault_item` (vault key `33×32`, nonce `44×24`, plaintext `item`, AAD `vault-item` ‖ `00000003` ‖ item id),
`vault_label` (the same key, nonce and item id, the label `user` padded to 256 bytes, AAD `vault-label` ‖ `00000003` ‖ item id),
`store_key_wrap` and `vault_key_wrap` (master key `33×32`, nonce `44×24`, the key `66×32`, AAD `store-key-wrap` /
`vault-key-wrap`), `state_file` (store key
`33×32`, nonce `44×24`, AAD `chat-state` ‖ chat id, plaintext `state_file.body.json`).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 20` |
| 6..30 | 24 | `nonce` | random per seal |
| 30.. | ≥ 16 | `ct ‖ tag` | AEAD(key, nonce, aad, plaintext); the key and AAD depend on the use (§10) |

Fewer than 16 bytes after the nonce is `Corrupt`. Never valid on the wire. A **key wrapped under the master key**
is a `0x20` whose plaintext is the 32-byte key (78 bytes in all); a plaintext of any other length is `Corrupt`.

### 6.10 Recovery box `0x11` (storage only)

Vectors: `recovery_lock` (the lock of the recovery key `AAAQ-EAYE-AUDA-OCAJ-BIFQ-YDIO-B4IB-CEQZ`, i.e. the bytes
`00 01 … 12` ‖ its check byte) and `vault_key_recovery` (the vault key `33×32` sealed to that lock, ephemeral
secret `55×32`, nonce `22×24`).

A 32-byte key **sealed to the recovery lock** — an X25519 public key the recovery key determines (§10.2) — so
that it can be sealed without the recovery key at hand and opened only with it
([`RecoveryBox`](../../rust/fuzzy_crypto_core/src/formats.rs#L405), [`master.rs#L290`](../../rust/fuzzy_crypto_core/src/master.rs#L290)).
Today its one use is the key of a vault with its own password (§10.6).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 11` |
| 6..38 | 32 | `ephemeral` | X25519 public key of a one-time secret drawn per box |
| 38..62 | 24 | `nonce` | random per box |
| 62..110 | 48 | `ct ‖ tag` | AEAD(box key, nonce, aad = role string, the 32-byte key) — exactly 48 bytes; anything else `Corrupt` |

110 bytes. **Box key** = `SHA-256(Z ‖ 00 00 00 01 ‖ "fuzzy-recovery-box-v1" ‖ ephemeral ‖ lock)`, where
`Z = X25519(ephemeral secret, lock)` — the ANSI X9.63 / SEC 1 §3.6.1 KDF with SHA-256, one output block
([`master.rs#L224`](../../rust/fuzzy_crypto_core/src/master.rs#L224)); both public keys are bound, so a box opens only
for the lock it was made for. A lock or an ephemeral key of small order (no contributory shared secret) is refused:
`Corrupt` when sealing, `WrongPassword` when opening. The AAD names the role: `vault-key-recovery`
([`vault.rs#L25`](../../rust/fuzzy_crypto_core/src/vault.rs#L25)). Opening (`open_with_recovery`,
[`master.rs#L326`](../../rust/fuzzy_crypto_core/src/master.rs#L326)) recomputes the lock's secret from the typed
recovery key; a tag failure — another device's recovery key, another role, a tampered box — is `WrongPassword`,
as for the recovery wrap of §6.8. Never valid on the wire.

---

## 7. Inner header and validation rules

The **inner header** is the plaintext of every Olm message the protocol produces — the handshake, every text
message, every chat-mode file key. It is the Matrix "m.olm" construction: the sender's and recipient's
identity keys and the room (chat) id travel *inside* the authenticated plaintext, and the receiver checks
them against its own state after decryption ([`formats.rs#L556`](../../rust/fuzzy_crypto_core/src/formats.rs#L556)).

### 7.1 Layout

Vectors: `inner_header_handshake` (116 bytes), `inner_header_text` (body `hello`, A→B, counter 7),
`inner_header_file_key` (body = `file_key_body`, A→B, counter 8). Offsets assume the 36-byte uuid.

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0 | 1 | `inner_version` | `0x01`, or `0x02` when the header reveals the pictures secret ([`formats.rs#L602`](../../rust/fuzzy_crypto_core/src/formats.rs#L602)); anything else `UnsupportedFormat` at the codec, remapped to `Corrupt` by every caller (a foreign inner version inside a message is not a negotiation signal) |
| 1 | 1 | `chat_id_len` | 1..=255 |
| 2..38 | 36 | `chat_id` | UTF-8 |
| 38..70 | 32 | `sender_ed25519` | the sender's identity key |
| 70..102 | 32 | `recipient_ed25519` | the recipient's identity key |
| 102 | 1 | `direction` | `0x00` A→B (inviter to accepter) · `0x01` B→A ([`formats.rs#L562`](../../rust/fuzzy_crypto_core/src/formats.rs#L562)); else `Corrupt` |
| 103..111 | 8 | `counter` | `u64 BE`, per direction, starts at 0 (B→A counter 0 is the handshake) |
| 111 | 1 | `content_type` | `0x00` handshake (empty body) · `0x01` text (UTF-8) · `0x02` file-key envelope (§7.3) ([`formats.rs#L580`](../../rust/fuzzy_crypto_core/src/formats.rs#L580)); else `Corrupt` |
| 112..116 | 4 | `body_len` | `u32 BE`; 0 is allowed |
| 116.. | `body_len` | `body` | per content type |

Trailing bytes are `Corrupt`.

**The counter's bit 62** is the post-quantum capability flag (`PQ§7.1`): every message this build sends sets it
(never the handshake). The window of §8.2 works on `seq = counter & (2⁶² − 1)`; bit 63 set is `Corrupt`. A
1.1.7 build takes a flagged counter as a larger one and reads the message.

**Version `0x03`** (`PQ§5.5`): version 1's fields, then `flags` (bit 0 `REVEAL`, 1 `SLOT`, 2 `OFFER`, 3
`ANSWER`, others `Corrupt`) and, in that order, `pictures_secret 32` (REVEAL), `pq_epoch u32 ‖ pq_n u32 ‖
pq_since u64` (SLOT), `answer_ct_hash 32` (ANSWER, needs SLOT), `offer_epoch u32 ‖ offer_ek 1184` (OFFER),
`body_len`, `body`. The flag must be set in `counter`; content type `0x00` is `Corrupt`. Inside a protected
blob `SLOT` is required and `ANSWER` exactly when the slot header carries a ciphertext; inside a classical blob
it only carries the epoch 1 offer (`OFFER` set, `SLOT` and `ANSWER` clear, `offer_epoch = 1`). Vectors:
`inner_header_pq_text`, `_pq_reveal`, `_pq_offer`, `_pq_answer`, `inner_header_classical_offer`.

**Version `0x02` — the pictures reveal** ([`formats.rs#L607`](../../rust/fuzzy_crypto_core/src/formats.rs#L607)): exactly version 1's
layout with one field inserted after `content_type`: `112..144 pictures_secret (32 bytes)`, then `body_len` and
`body` at 144. Only A's messages in a chat paired through a `0x06` invitation use it (§5.2); every other Olm
plaintext — the handshake, every B→A message, every message of a `0x01` chat — is still version 1, byte for byte.
Vector: `inner_header_text_reveal` (153 bytes: `inner_header_text` with `r = 77×32`).

### 7.2 Receiving a message — the ordered check list

`decrypt_text` / `unwrap_file_key` both run `decrypt_payload` ([`messages.rs#L122`](../../rust/fuzzy_crypto_core/src/messages.rs#L122));
there is exactly one implementation of these rules. The checks stop at the first failure. **Nothing in the
chat's state changes unless every check passes**, and the state file is written only on success (§10.3) — so
after any rejection the file on disk is byte-identical and the ratchet has not advanced.

| # | Check | Failure |
|---|---|---|
| 1 | Text envelope, outer envelope, type `0x03` | `UnsupportedFormat` (a newer version or unknown type byte: `NewerVersion`) |
| 2 | `olm_type` known, body non-empty, and the body parses as a vodozemac `PreKeyMessage` / `Message` | `Corrupt` |
| 3 | **Olm decrypt** on a *copy* of the session: `MissingMessageKey` (the message key was consumed or evicted) | `Replay` |
| | `TooBigMessageGap` (more than 2000 ahead of the chain) | `TooOld` |
| | any other failure — bad MAC, non-contributory ratchet key, padding; this is where a blob from **another chat** dies, its MAC being under another session | `Corrupt` |
| 4 | The plaintext decodes as an inner header (§7.1, including `inner_version == 1`) | `Corrupt` |
| 5 | `chat_id == state.chat_id` | `WrongChat` |
| 6 | `sender_ed25519 == state.peer_ed25519` **and** `recipient_ed25519 == state.our_ed25519`, both in constant time (`subtle`), the two results combined before one boolean conversion | `WrongChat` |
| 7 | `direction` is the peer's direction (B→A for an inviter, A→B for an accepter) | `Corrupt` |
| 8 | `content_type` is the one this call expects (`0x01` for text, `0x02` for a file key) | `Corrupt` |
| 9 | The body parses for that content type: valid UTF-8 for text; a valid file-key body with a usable file name for `0x02` (§7.3) | `Corrupt` |
| 9a | The pictures reveal (§5.2): an accepter whose invitation carried a commitment requires `pictures_secret` on every message; everyone else requires its absence. Whether the secret opens the commitment is decided here but **not** refused: the outcome is applied at step 11 (keep `r`, or set the sticky `pictures_mismatch`) | `Corrupt` (missing or unexpected reveal) |
| 10 | The per-direction **counter window** accepts `counter` (§8.2) | `Replay` / `TooOld` |
| 11 | Commit: the ratcheted session copy, `recv_highest`, `recv_seen_bitmap` — and the outcome of step 9a — are written into the state and the state file is sealed and written before the plaintext is returned | `Io` (nothing returned) |

*Post-quantum additions (`PQ§9.2`, `PQ§9.3`).* A protected `0x07` (and the `0x0A` header) is checked in this
order instead: slot header; a session and an epoch or own offer; the receiving chain of the slot's epoch (or
the epoch an own offer creates, derived on a copy from the attached ciphertext; an epoch already passed
without a chain is `TooOld`); the outer window (§18); the outer AEAD (`Corrupt`); then checks 2–9a above on
the Olm message plus the version 3 rules, `pq_epoch`/`pq_n` equal to the slot, `pq_since` constant and ≤ `seq`,
the answer hash; then the counter window; then one commit (Olm session, window, reveal, outer chain, a newly
installed epoch, an offer applied, pruning last). For a classical blob, before step 2 a chat created
protected answers `Unprotected`; after step 9 a `seq` at or after the partner's switch point (`peer_since`)
answers `Unprotected`; a flagged counter records `peer_capable`; a version 3 offer is applied after the
commit. Nothing is written on any refusal.

Check 3 runs before checks 5–10 by design: Olm is the cryptographic authority; the inner header is the belt,
the counter window the braces. Consequences a reviewer should expect: a cross-chat paste is `Corrupt` (step
3), not `WrongChat`; a genuine replay is `Replay` from step 3 before the window is consulted.

**Sending** (`encrypt_payload`, [`messages.rs#L78`](../../rust/fuzzy_crypto_core/src/messages.rs#L78)): the chat
must have a session (else `Internal`); the header is stamped with our identity key as sender, the peer's as
recipient, our direction, `counter = send_counter`, and — for an inviter holding a pictures secret — that secret
(inner version `0x02`); `session.encrypt`; then `send_counter += 1` (overflow is
`Internal`) and the ratcheted session are committed and the state file written **before** the blob is
returned. A crash after the write loses at most a blob nobody has seen; a counter is never reused.
Since the post-quantum layer the counter carries the capability flag (`seq | 2⁶²`), a chat with an outer epoch
sends `0x07` with inner version 3 (`PQ§9.1`), and a classical chat whose partner showed the flag adds the
epoch 1 offer in inner version 3; a device never sends a classical message once it has an epoch.

### 7.3 File-key body (content type `0x02`)

Vector: `file_key_body` (44 bytes: key `42×32`, name `report.pdf`).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..32 | 32 | `file_key` | the container's AEAD key |
| 32..34 | 2 | `original_name_len` | `u16 BE`, 1..=65535 |
| 34.. | n | `original_name` | UTF-8; then **made safe** as a file name ([`files.rs#L305`](../../rust/fuzzy_crypto_core/src/files.rs#L305)) — never refused for its content (below) |

The name is cleaned on both sides by the same function, `safe_file_name` (the sender cleans its own basename
before sealing it, the receiver cleans whatever the peer sent after opening it), with the same rules on every
platform, so a peer's choice can never make a file impossible to receive and both devices agree on the name
(since 2026-10-26; before, the receiver *refused* a bad name as `Corrupt` after the message had been spent,
and accepted names that Windows cannot create):

1. every separator (`/`, `\`), every character Windows forbids (`< > : " | ? *`), every control character
   (Unicode `Cc`) and every direction or invisible-format control (U+061C, U+200B–U+200F, U+202A–U+202E,
   U+2066–U+2069, U+FEFF) becomes `_` — so the result is a single name, never a path, and cannot hide its
   real extension behind a direction override;
2. a name over **120 bytes** ([`files.rs#L277`](../../rust/fuzzy_crypto_core/src/files.rs#L277)) is cut at a
   character boundary, keeping an extension of up to 16 bytes whole — 120 leaves room for the app's ` (n)`
   and the core's `.part` under every platform's 255 limit and keeps a file in the app's private folders, or
   in the folder the user saves it to, inside Windows' classic 260-character path limit. The app names the
   kept container and every opened or saved copy after this cleaned name, never after the container's outside
   file name (security review 2026-10-26);
3. trailing dots and spaces are removed (Windows drops them silently);
4. a Windows device name before the first dot (`CON`, `PRN`, `AUX`, `NUL`, `CONIN$`, `CONOUT$`, `COM0`–`COM9`,
   `LPT0`–`LPT9` and their `¹²³` forms; any case; trailing spaces ignored) gets a `_` in front;
5. an empty result (`.`, `..`, only dots and spaces) becomes `file`.

The function is idempotent and never fails; only the codec's own rules (length 1..=65535, valid UTF-8) can
still refuse a body, and the app's own sender never produces one that breaks them. The result is a bare *name*,
so a peer cannot steer the receiver's output outside the directory the receiver chose. It is still untrusted
text for display (the cleaning is for the file system, not for the eye). The app does (2026-10-22): every
file name and folder it shows has its direction controls and control characters removed
(`UserFileNames.forDisplay`); and since 2026-10-26 it never hands a received file to another app to open —
images and text are shown in the app, anything else is offered for saving only (§10.5, `THREAT_MODEL.md` R14).

### 7.4 Recognising without opening (the Open screen's peek)

Open takes anything the user pastes or picks and must route it — to the right person, to the password prompt,
or to an error — **before** it spends a message key or a one-time key. `peek_pasted(text, chat_ids)` and
`peek_file(path, chat_ids)` ([`api/formats.rs`](../../rust/fuzzy_crypto_core/src/api/formats.rs)) answer a
`PeekKind` and, where there is one, a chat id. Neither writes anything: no state file, no cache entry that is
not already on disk, no output file.

| Input | Answer |
|---|---|
| no `Fuzz/` prefix (text) / no `FUZZ` magic and not a small text file (file) | `NotFuzzzy` |
| `FUZZ` with a version above `0x01`, or version `0x01` with a type byte this build does not know (§12) | `NewerVersion` |
| bad base64url, a short or malformed payload, version `0x00`, a storage-only type, a container pasted as text, a truncated or header-only container | `Damaged` |
| invitation (`0x01` or `0x06`) / acceptance | `Invitation` / `Acceptance` + the clear chat id, only if it has the chat-id shape (§2) — a **hint**, exactly as `peek_chat_id`; nothing is verified until `accept_invitation` / `complete_handshake` |
| password-sealed blob / password-mode container | `PasswordText` / `PasswordFile` |
| message / chat-mode container | `Message` / `ChatFile` + the chat whose session sent it, or none |
| a file ≤ 1 485 482 bytes (§6.5) that is UTF-8 text | peeked as that text, `is_text_file` set (a `.fuzz` file holding a `Fuzz/` blob, made by "Send as a file") |

**Finding the chat of a message without a chat id (§6.5).** The app passes the chat ids of its connected people;
for each, `messages::is_for_chat` runs the Olm step on a **copy** of the session and drops it. A match is either a
successful decrypt whose inner header binds to that chat (chat id, both identity keys in constant time, the peer's
direction — §7.2 checks 4–7), or vodozemac's `MissingMessageKey`, which it only returns after finding a receiving
chain under the message's ratchet key — a random Curve25519 key of that session alone — so the message is that
chat's and was already opened (the app then says "Already opened" and where it is). A MAC failure, a
`TooBigMessageGap` (any session says that on a fresh chain) or no session is "not this chat". The plaintext of a
match is wiped at once and never crosses the bridge; the counter window is not consulted; nothing is committed.
The real open (`decrypt_text`, `prepare_file_receive`) runs the whole of §7.2 afterwards, unchanged.

What this costs: one Olm decrypt per connected chat per peek (AES-CBC + HMAC, no KDF), and a peek reveals to the
app — never to anyone else — which chat a blob belongs to, which the paste into that chat revealed anyway. The
wire format is unchanged: still no chat id on a message. Since 2026-10-26 message links carry no chat id either
(`https://ink.fuzzzycore.com/message#<blob>`): the app peeks a link's blob on arrival to name its person, and
opens it only when the user taps Open (THREAT_MODEL §2.6, §7.5). A `.fuzz` file another app hands over (the
system's "open with") is peeked the same way and opened, or its reply connected, only on the user's Open or
Connect tap; nothing that arrives from outside spends a message key or a one-time key by itself.

---

## 8. Ordering, replay and windows

### 8.1 What Olm does (vodozemac 0.11.2)

- Each received message names its ratchet key and chain index. A message on the current chain that is *ahead*
  of the chain index advances the chain and caches the skipped message keys; a message *behind* it is looked
  up in the skipped-key store and its key is **deleted on use**; a message whose key is neither current nor
  stored fails with `MissingMessageKey` (`vodozemac-0.11.2/src/olm/session/receiver_chain.rs`,
  `find_message_key`).
- The skipped-key store holds at most **40** keys per receiving chain (`MAX_MESSAGE_KEYS`, line 50 of that
  file), oldest evicted; only keys within 40 of the delivered index are stored at all (line 202).
- A message more than **2000** ahead of the chain index is refused (`MAX_MESSAGE_GAP`, line 31).
- At most **5** receiving chains are kept (`MAX_RECEIVING_CHAINS`, `session/mod.rs` line 55); older chains —
  and their skipped keys — are dropped when the peer ratchets again.
- An account holds at most 50 one-time keys (irrelevant here: this protocol publishes exactly one).

So a blob is decryptable exactly once, and only while its key is still cached — "generated but never sent"
blobs work up to 40 per chain, after which the oldest are gone. These are vodozemac's constants and are not
tunable without forking it.

### 8.2 The counter window (this protocol)

Defence in depth behind Olm, and the source of the user-facing `Replay` / `TooOld` distinction
([`counters.rs#L28`](../../rust/fuzzy_crypto_core/src/counters.rs#L28)). Per chat, per **direction**, the state
holds `recv_highest: u64` (the highest counter accepted so far) and `recv_seen_bitmap: u64` where bit `i`
marks counter `recv_highest − i` (bit 0 = `recv_highest` itself). Window width 64
([`counters.rs#L22`](../../rust/fuzzy_crypto_core/src/counters.rs#L22)).

```
if counter > highest:          shift = counter − highest
                               bitmap = (shift >= 64) ? 1 : (bitmap << shift) | 1
                               highest = counter                                     → accept
else:                          offset = highest − counter
                               if offset >= 64                                      → TooOld
                               if bitmap bit offset set                              → Replay
                               set bit offset                                        → accept
```

Initial values: an accepter starts at `(0, 0)` — A→B counter 0 is still to come; an inviter starts at
`(0, 1)` — B→A counter 0 was the handshake. The accepted window is therefore `highest − 63 ..= highest`.

**Parity with Olm — a deliberate difference.** This window is per *direction* and forgets anything more than
63 behind the newest accepted counter; Olm's store is per *chain* and keeps a key until it is consumed. So
there are messages Olm could still decrypt that this layer refuses as `TooOld`: (a) a message on an older
ratchet chain once the newer chain has advanced 64 counters past it; (b) on one chain, a counter that fell
more than 63 behind after a run of newer messages was read. The layer can therefore refuse what Olm would
accept, never the reverse — strictly safer, but a product limit users must be told: *a blob more than 63
messages behind the newest one you already read (per direction) can no longer be unfuzzed*, on top of Olm's
40-per-chain rule.

**A forward jump is not limited.** One accepted message with a counter far ahead moves the window there, and
everything the partner then sends with its real counters is `TooOld`. Only a holder of the partner's keys
can make such a message; what that means and why no limit was added is `THREAT_MODEL.md` R46.

### 8.2a The outer index window (post-quantum, `PQ§10`)

A protected message carries its outer index `n` in the clear. Per receiving chain the state holds the chain
key at `next`, the seed of its next sub-chain of 1024 indexes and the skipped message keys of the last 63
indexes; an index more than 1024 whole sub-chains ahead (about a million) is `TooOld` (`PQ§4.5`, `PQ§10`),
one 64 or more behind the newest is `TooOld`, one already used is `Replay`. It is the counter window applied to
the outer index, so the outer layer never refuses what §8.2 would accept. At most five receiving epochs are
kept; an older epoch's chain is dropped once the newer chains together advanced 64 indexes (`PQ§8.5`).

### 8.3 What "generated but never sent" means

A sender's counter and ratchet advance when the blob is *generated*, not when it is delivered. A blob the user
generated and then discarded (or that never arrived) leaves a gap the receiver's Olm store bridges with a
skipped key — up to 40 such gaps per chain, and never more than 63 behind the newest accepted message. Beyond
that the blob is unrecoverable by design: no key is kept for it anywhere.

---

## 9. Files

A file becomes a `0x04` container: the header of §6.6 followed by the plaintext sealed in chunks with the
RustCrypto STREAM construction (`aead-stream` 0.6.0, `EncryptorBE32`/`DecryptorBE32` over
`chacha20poly1305` 0.11.0). One chunk is in flight at a time; a file is never read into memory.
A chat with an outer epoch writes the protected **`0x0A`** container instead (`PQ§5.4`): `chunk_size 6..10`,
`nonce_prefix 10..29`, the slot header of `0x07` at `29..62` (or `29..1150` with a ciphertext), then `sealed_len
u16 ‖ sealed`, the outer AEAD of the Olm message with the file key; the chunks, their nonces and AAD (the exact
header bytes ‖ chunk index) are unchanged. The longest header read is 66 687 bytes. Vector:
`file_header_protected`.

### 9.1 Chunk layout, nonce and AAD

| Item | Definition |
|---|---|
| chunk size | `chunk_size` from the header: encoder 1 MiB, decoder accepts 64 KiB..=16 MiB (§6.6) |
| chunk `i` (`0 ≤ i < n`) | `AEAD(file_key, nonce_i, aad_i, plaintext_i)` = `ct ‖ tag(16)`; every chunk but the last holds exactly `chunk_size` plaintext bytes, the last holds the remainder (0..=`chunk_size`) |
| `nonce_i` (24 bytes) | `nonce_prefix(19) ‖ i as u32 BE ‖ last_flag` where `last_flag = 0x01` for chunk `n−1`, `0x00` otherwise — built by `aead-stream` (`StreamBE32::aead_nonce`, `aead-stream-0.6.0/src/lib.rs` line 440) |
| `aad_i` | the **exact header bytes as they appear in the file** (`header_len` bytes, §6.6) ‖ `i as u32 BE` ([`files.rs#L576`](../../rust/fuzzy_crypto_core/src/files.rs#L576)) |
| `n` (chunks) | encrypt: `max(1, ceil(len / chunk_size))` — an empty file is one 16-byte chunk; decrypt: `ceil(body_len / (chunk_size + 16))` |

Vectors: `file_container_password` (one 43-byte plaintext → one chunk sealed with the last flag; key =
Argon2id(`pw`, salt `a0..af`)); `file_container_fixed_key` (65 541-byte plaintext, 64 KiB chunks → chunk 0
with nonce `prefix ‖ 00000000 ‖ 00` and chunk 1 with `prefix ‖ 00000001 ‖ 01`; key `42×32` supplied directly —
the benchmark path). The fixed-key container carries a **password-mode header** (`key_mode 0x02`, `chunk_size`
65 536, prefix `90..a2`, salt `a0..af`, the production Argon2id parameters) whose KDF output is simply not used
because the key was supplied, so no password opens it. Its plaintext is 65 541 bytes of xorshift64: state
`x = 0x9e3779b97f4a7c15`; per byte `x ^= x << 13; x ^= x >> 7; x ^= x << 17` (wrapping 64-bit) and the low byte
of the *new* `x` is emitted.

### 9.2 Decoding and what the tags detect

`decrypt_chunks` ([`files.rs#L432`](../../rust/fuzzy_crypto_core/src/files.rs#L432)), in order:

1. Read at most `MAX_HEADER_LEN = 65 568` bytes ([`files.rs#L53`](../../rust/fuzzy_crypto_core/src/files.rs#L53)),
   decode the header (§6.6; `UnsupportedFormat` / `Corrupt` as there), keep its exact bytes for the AAD.
2. Derive the key (password mode: Argon2id from the header's salt and parameters, §11; chat mode: §9.4).
3. Structural check ([`files.rs#L507`](../../rust/fuzzy_crypto_core/src/files.rs#L507)): `body_len = file_len −
   header_len ≥ 16`, `n = ceil(body_len / (chunk_size + 16))`, and the last chunk `≥ 16` bytes; else `Corrupt`
   — before any output file exists.
4. For `i in 0..n`: read the chunk, `decrypt_next` for `i < n−1`, `decrypt_last` for `i = n−1`; write the
   plaintext to `<output>.part` **only after the tag verified**. A tag failure on chunk 0 is `WrongPassword` in
   password mode (the AEAD cannot tell a wrong password from a corrupt first chunk, and the password is the
   only input the user controls) and `Corrupt` in chat mode (the key is Olm-authenticated); on any later chunk
   `Corrupt`.
5. `fsync`, close, rename `<output>.part` → `<output>`.

| Tampering | Detected by |
|---|---|
| any modified byte in a chunk | that chunk's tag |
| a chunk moved, swapped or duplicated | nonce counter and AAD index |
| file truncated mid-chunk | tag of the (now short) last chunk |
| file truncated at a chunk boundary | the surviving last chunk was sealed with `last_flag = 0` but is opened with `decrypt_last` (flag 1) — tag failure |
| bytes appended | the true last chunk is now opened with `decrypt_next` (flag 0) — tag failure; or a tail `< 16` bytes fails step 3 |
| header changed (chunk size, nonce prefix, salt, parameters, Olm body) | every chunk's AAD |
| a key message moved onto another container (chat mode) | the AAD carries the whole header incl. the nonce prefix; chunk 0 fails (§9.4) |

### 9.3 The `.part` rule and jobs

- All output goes to `<output>.part` (suffix appended, so `report.pdf.part`), created with mode `0o600` on
  unix ([`store.rs#L360`](../../rust/fuzzy_crypto_core/src/store.rs#L360)), **after** the header parsed and the key
  was derived — so a header-stage rejection creates nothing. On success: `fsync` → close → rename over
  `<output>` (the core replaces an existing file silently; the app never names an existing file, or one with
  a `.part` beside it, as `<output>` — it picks `name (1).ext`, `name (2).ext`, … first,
  `UserFileNames.uniqueOutputPath`, 2026-10-22, `THREAT_MODEL.md` R15). On *any* other exit — error, cancel, panic — the `.part`
  is unlinked by a drop guard ([`files.rs#L588`](../../rust/fuzzy_crypto_core/src/files.rs#L588)). A process kill
  mid-job can leave a `.part` behind; the next job over the same output truncates it.
- A job's control word ([`files.rs#L41`](../../rust/fuzzy_crypto_core/src/files.rs#L41)) is read before every
  chunk: paused → sleep 50 ms and re-read; cancelled (terminal) → `Cancelled`, `.part` gone. Progress is one
  event per chunk (`chunks_done / n`), then exactly one terminal event; a failure is reported on the stream as
  `is_complete = true` with an `error_message` (a Dart consumer checks the message first).
- Password-mode jobs never touch the store; chat-mode jobs are two steps (§9.4) so that the store lock is
  held only for the Olm step, never for the transfer.

### 9.4 Chat mode — the file key rides in one Olm message

**Send** (`prepare_file_send` → `run_file_job`, [`api/files.rs#L207`](../../rust/fuzzy_crypto_core/src/api/files.rs#L207),
[`files.rs#L191`](../../rust/fuzzy_crypto_core/src/files.rs#L191)): the input must be a readable regular file
(`Io` otherwise — checked before anything is spent); its basename is made safe as in §7.3; a random 32-byte
file key is drawn; the file-key body `file_key ‖ name_len ‖ name` is sealed in **one Olm message** on the
chat's session with content type `0x02` and the next send counter — the sending rules of §7.2 exactly; the
ratcheted session and counter are persisted; the ticket (key + header) is returned and the core lock
released. The container header embeds that Olm message; then the chunks are streamed. **Every file consumes
one ratchet step and has the same forward secrecy as a text message.**

**Receive** (`prepare_file_receive` → `run_file_job`, [`api/files.rs#L248`](../../rust/fuzzy_crypto_core/src/api/files.rs#L248),
[`files.rs#L232`](../../rust/fuzzy_crypto_core/src/files.rs#L232)): the input must be a regular file; the header is
read and the structural check of §9.2 step 3 runs **first**, so a header-only or truncated container is
`Corrupt` before the file's message is spent; a password-mode header is `UnsupportedFormat`; then the embedded
Olm message goes through the receiving chain of §7.2 with `content_type = 0x02` and the file-key body as the
body parser — `Replay`, `TooOld`, `WrongChat`, `Corrupt` exactly as for text; the state is persisted; the
ticket carries the key and the original name. The run then opens the chunks with `Corrupt` as the chunk-0
failure, and additionally refuses to release the key unless the header on disk equals the header the ticket
was prepared on ([`api/files.rs#L366`](../../rust/fuzzy_crypto_core/src/api/files.rs#L366)) — redundant with the
AAD, kept as a belt.

**Binding.** The Olm message commits to the inner header only — chat, identities, direction, counter, key,
name — not to `chunk_size`, `nonce_prefix` or the chunks. The binding of the key to *this* container comes
from the chunk AAD, which is the entire header (Olm body included) plus the index, and from the nonce prefix
inside that header. A key message re-bound to different chunks or a different prefix unwraps fine and then
fails at chunk 0.

**Semantics a consumer must know.** A successful prepare consumes the file's message: a run that fails
afterwards (a corrupt chunk) is terminal for that container — a retry is `Replay`; the sender must send the
file again. Preparing is therefore only done on a complete local file. A ticket is one-shot (a second run is
`Internal`); an unrun receive ticket has still consumed the message; the key inside the ticket is wiped on
drop either way.

### 9.5 Chat archive export (per chat)

The app can write one chat's history to a file the user keeps. The archive is an ordinary **password-mode
`0x04` container** (§6.6 `key_mode 0x02`: fresh 16-byte salt, Argon2id m = 65 536 KiB, t = 4, p = 1; chunks
as §9.1) whose plaintext is UTF-8 **JSON lines**, one object per message row in the chat's stored order:
`chatId`, `chatName`, `direction` (`sent` | `received`), `sentAt` (UTC ISO-8601), `type` (`text` | `file`),
then exactly one of `text` (the row's opened local seal, §10.4), `fileName` (the base name of the kept
sealed file, `<name>.fuzz` — **never file bytes**; the file itself stays sealed in the app, §9.6, §10.5) or `"unreadable": true`
(a text row whose local seal did not open: absent, malformed, or `Corrupt` / `UnknownChat` / `StoreLocked`
at the core). The crate sees nothing but a password-mode file job: the lines are produced by the app
(`lib/src/fuzzzy_ink/data/repositories/chat_archive_repository/`), so no vector covers them — the container
is the `0x04` of §9.1 and the JSON is application data. The archive opens in Basics → file decryption under
the same password. **No import path exists** and none is planned: it is a human-readable backup, not a
state transfer, and a restored install cannot turn it back into a chat.

What a reader must hold: the archive is **outside forward secrecy by design** — it is plaintext the ratchet
had already released, protected only by the password (the export dialog shows its strength and suggests a stronger one; since
2026-12-23 it refuses only an empty one, `THREAT_MODEL.md` R48)
against offline, Argon2id-bounded guessing (§11). The export is gated on an open store (a locked store
returns before a byte is written, so a blank-rows archive cannot be produced). During the seal the JSON
lines exist in the clear as `<application support directory>/chat_archive_<chat_id>.jsonl` (default file
mode inside a user-private directory), deleted in a `finally` on every in-process exit; a process **kill**
mid-seal leaves that file until the next launch, whose sweep deletes every `chat_archive_*.jsonl` before
anything else runs (2026-10-26, `UserFileStore.wipeTemporaryPlainCopies`; `THREAT_MODEL.md` §2.5, R35). On a
computer the sealed container is written straight to the place the user picked in the save panel; on Android
and iOS it is written into the app's private hand-off folder (§10.1), given to the system save dialog
(Android) or the share sheet's "Save to Files" (iOS), and wiped right after — sealed bytes only.

### 9.6 Keeping a received file

The app keeps what it receives sealed, never the plaintext (2026-10-26): a received chat-mode container is
copied into the app's private files folder (§10.1) **before** it is prepared, and the copy is what the core
opens. Because the container's key message is spent by that first prepare (§9.4), the file key is sealed for
the app to keep ([`api/files.rs` `keep_received_file`](../../rust/fuzzy_crypto_core/src/api/files.rs)), between
prepare and run:

| Item | Definition |
|---|---|
| kept key | `0x20` local seal (§6.9): `AEAD(history key of chat_id, random nonce, aad = "kept-file-key" ‖ chat_id, file_key)` — exactly 32 bytes of plaintext ([`store.rs` `seal_kept_file_key`](../../rust/fuzzy_crypto_core/src/store.rs)) |
| stored | base64 in the file's message row (`StoredMessageData.sealedPlaintext`), beside the kept container's path |
| reopen | `reopen_kept_file(chat_id, container, kept key)`: open the seal (tag failure, another chat's id, a history seal or a body that is not 32 bytes → `Corrupt`; a deleted chat → `UnknownChat`), peek the container's header (truncated → `Corrupt`, password mode → `UnsupportedFormat`), then run a receive ticket — chunk 0 of any container the key was not made for is `Corrupt` (the chunk AAD binds the whole header, §9.4) |

Since 2026-12-22 the app takes the kept key from `prepare_file_receive_kept`, which makes the seal inside the
same state write that spends the key message and keeps it until the app has written the file's row (§10.3a);
`keep_received_file` on a prepared ticket remains for the tests.

A copy that the run proves damaged does not cost the file: its key waits, bounded, for an intact copy of the
same container (§10.3a).

Reopening spends no message and writes no state; it can run any number of times while the chat exists. The
domain prefix keeps a history seal (`local-seal`, §10.4) from ever opening as a file key and the reverse. A
send ticket, or a ticket already run, is `Internal` (only the receive side keeps anything; a sender keeps the
container it produced, which it cannot open — FN-013).

What this costs, stated exactly: a kept file has the **same protection as the chat's text history** (§10.4) —
the file key is outside forward secrecy once kept, readable by whoever holds the store key (or the master
password and the OS keystore) and the kept container. Deleting the chat deletes its state file and with it the
history key, so every kept key of that chat becomes unopenable; the app also deletes the chat's files folder
(§10.1). No test vector covers the kept key: it is the `0x20` of §6.9 under a new AAD, and the Rust tests
assert round trip, tamper, cross-chat, cross-domain and length rules.

---

## 10. Local state

### 10.1 Layout on disk

```
<application support directory>/fuzzy_crypto_store/<chat_id>.state      one sealed 0x20 file per chat
<application support directory>/fuzzy_crypto_store/<chat_id>.state.tmp  transient, see 10.3
<application support directory>/fuzzy_crypto_store.lock                 empty; the store's exclusive lock while it is open (§17.10)
flutter_secure_storage  key "master_key_password_v2"                    the master key under the master password (0x10), base64
flutter_secure_storage  key "master_key_recovery_v2"                    the master key under the recovery key (0x10), base64 — absent without a recovery key
flutter_secure_storage  key "store_key_wrap_v2"                         the store key under the master key (0x20), base64
flutter_secure_storage  key "recovery_lock_v2"                          the recovery lock (public) under the store key (0x20, AAD "recovery-lock"), base64 — kept with the recovery wrap
flutter_secure_storage  key "vault_key_recovery_v2"                     the vault key sealed to the recovery lock (0x11, §6.10), base64 — only for a vault with its own password and a kept recovery key
flutter_secure_storage  key "auto_lock_settings_v1"                     the auto-lock times, sealed under the store key (0x20, §10.7), base64
Isar (app database)     StoredMessageData.sealedPlaintext                one local seal (0x20) per message under the chat's history key, base64
<application support directory>/vault/vault.meta                       JSON: the wrapped vault key (field "verificationToken", base64: a 0x20 under the master key, or a 0x10 under the vault's own password); vault id and timestamps in plaintext. No auto-lock value: the vault's timer is a constant of the app
<application support directory>/vault/items/<item_id>.vault             one file per item: a 0x20 blob, AAD "vault-item" ‖ version ‖ item id (optionally wrapped again in a 0x05 under a per-item password)
<application support directory>/vault/items/<item_id>.label             the item's list label (a password's username, a file's name): a 0x20 blob of 302 bytes, AAD "vault-label" ‖ version ‖ item id, the label padded to 256 bytes (§10.6); one for every password and file item, empty without a username; none for a note or an item with its own password
<application support directory>/vault/items/<item_id>.{vault,label}.rekey  transient: an item's or label's copy under the new key while the vault moves to it (§10.6)
<application support directory>/vault/.tmp/                             transient: the vault's atomic-write temp files (VaultFileDataSource)
<application support directory>/chat_archive_<chat_id>.jsonl            transient: plaintext JSON lines during an archive export (§9.5), deleted in finally
<application support directory>/sealed_files/chats/<safe chat name> (<first 8 of chat id>)/<name>.fuzz
                                                                        one folder per chat: the containers the user sent (0x04, chat mode) and the received ones
                                                                        the app keeps (§9.6, their kept key in the message row); deleted with the chat; a taken
                                                                        name becomes <name> (1).<ext>.fuzz
<application support directory>/sealed_files/basics/<name>.fuzz        the password containers Basics made (0x04, password mode)
<application support directory>/handoff/<one folder per use>/<name>    transient: a plain (or staged sealed) file for one use — the in-app viewer, the save dialog,
                                                                        the share sheet — wiped right after, at lock and by the
                                                                        launch sweep (§10.5); the only folder
                                                                        Android's FileProvider serves
<application support directory>/incoming/<one folder per file>/<name>   a sealed .fuzz another app handed over, waiting for Open: wiped once Open used or left
                                                                        it, at erase and by the launch sweep; a lock keeps it for Open after the unlock
```

The store directory is created and canonicalised when the store opens; every path under it is formed only
from a shape-validated chat id (§2) and is asserted to stay inside the directory.

The vault folder is app-private. Builds before 2026-10-22 used the application documents directory itself as
the vault folder (`vault.meta`, `items/`, `.tmp/` loose in it); at every start, before the vault is used, a
crash-safe one-time move (`VaultLocationMigration`, `THREAT_MODEL.md` §2.5) brings such a vault into
`<application support directory>/vault/`. The wrapped vault key is not stored in Isar
(`StoredVaultMetadata` is declared but never written).

Builds before the master password (2026-10-26) kept the store key wrapped straight under the app-lock password in
`crypto_store_key_v1`, with `""` when the lock was off. No migration exists (pre-launch): such an install has no
master key, so it starts with the first run, which erases the app's own data — secure-storage entries, database,
state files, vault folder; never the user's unfuzzed files — before drawing new keys. The app says so on the
first-run screen.

### 10.2 Master key, store key and recovery key

One master password locks every key; the keys lock the data (owner, 2026-10-25: "user password locks all keys.
keys lock messages"):

```
master password ──Argon2id──▶ 0x10 "master-key" ──────────┐
recovery key ─────Argon2id──▶ 0x10 "master-key-recovery" ──┴──▶ master key (never stored, never kept)
                                                                 │
                       ┌─────────────────────────────────────────┴───────────────────┐
              0x20 "store-key-wrap"                                     0x20 "vault-key-wrap" (default)
                       ▼                                                              ▼
                  store key ──▶ state files ──▶ history keys ──▶ history         vault key ──▶ vault items
                       ├──▶ sealed app settings (§10.7)       or: vault password ──Argon2id──▶ 0x10 "vault-key"
                       └──▶ 0x20 "recovery-lock": the lock (public)       and: recovery key ──X25519──▶ 0x11 "vault-key-recovery"
```

The recovery key reaches a vault with its own password through the `0x11` box (§6.10); the master password reaches
the lock's public half only, which seals but does not open.

- **Creation** (`create_master_key`, [`api/core.rs#L65`](../../rust/fuzzy_crypto_core/src/api/core.rs#L65)), the first
  run: 32 random bytes each for the master key and the store key, and a recovery key. The master key is wrapped
  under the master password (§6.8, AAD `master-key`) and under the recovery key (AAD `master-key-recovery`), each
  with a fresh salt and nonce and `Argon2id(m = 65 536 KiB, t = 4, p = 1)`; the store key is wrapped under the
  master key (§6.9, AAD `store-key-wrap`). The master key is dropped (wiped) before the store opens with the
  store key; the recovery lock (below) is then sealed under the store key. An empty password is refused. Two
  Argon2id runs. The app writes the store wrap, then the password wrap last (its presence marks a finished first
  run); it keeps the recovery wrap and the lock only once the user confirms the key is saved, so a skipped key
  leaves neither.
- **The recovery key** ([`master.rs#L114`](../../rust/fuzzy_crypto_core/src/master.rs#L114)): 19 bytes from the OS CSPRNG
  (152 bits) and one check byte, `SHA-256("fuzzy-recovery-check-v1" ‖ the 19 bytes)[0]`; the 20 bytes are written as
  RFC 4648 base32 (32 characters, no padding) in eight groups of four, `XXXX-XXXX-…`. Reading it ignores case,
  spaces, dashes and line breaks and reads `0`, `1`, `8` as `O`, `I`, `B`; anything else, a wrong length or a
  wrong check byte is `Corrupt` — a typo, told apart before any Argon2 run from a key that does not open this
  device (`WrongPassword` at unwrap). The KDF input is the 20 bytes. The recovery key crosses the FFI as text
  only as Rust → Dart once to be shown and Dart → Rust when typed (§13): `check_recovery_key` reads its form
  and check byte (no key work, no Argon2 run) so the app can say "Key accepted." before it asks for a new
  password, then the call that uses it. The app never stores it.
- **The recovery lock** ([`master.rs#L216`](../../rust/fuzzy_crypto_core/src/master.rs#L216)): an X25519 key pair the
  recovery key determines — secret = `SHA-256(the 20 bytes ‖ 00 00 00 01 ‖ "fuzzy-recovery-lock-v1")` (X9.63 KDF,
  clamped by X25519), lock = its public key. The 20 bytes are 152 random bits drawn by the crate, so a hash KDF is
  enough: there is nothing to stretch, and a guess checked against the public lock still costs 2¹⁵¹ on average.
  The lock is public: the app keeps it sealed under the store key (`0x20`, AAD `recovery-lock`,
  [`store.rs#L639`](../../rust/fuzzy_crypto_core/src/store.rs#L639)) only so that a lock swapped in the secure
  storage does not open and nobody without the store key can make the app seal a vault key to a lock of theirs.
  Anything is sealed to it as a `0x11` box (§6.10); the recovery key alone opens a box.
- **Open** (`open_store`, [`api/core.rs#L91`](../../rust/fuzzy_crypto_core/src/api/core.rs#L91)): unwrap the master key
  under the password — a tag failure is `WrongPassword` (the AEAD cannot distinguish a wrong password from a
  tampered blob), so **the password wrap doubles as the password verifier**; there is no separate verification
  token — then the store key under the master key (`Corrupt` on failure); then the directory is
  created/canonicalised and an opaque handle is returned (§13). One Argon2id run.
- **Password change** (`change_master_password`, [`api/core.rs#L108`](../../rust/fuzzy_crypto_core/src/api/core.rs#L108)):
  unwrap the master key under the old password, wrap it under the new one with a fresh salt and nonce. One blob
  replaces the other in secure storage in a single write, so the change is atomic: nothing else is keyed by the
  password — the store wrap, the recovery wrap, a vault wrap under the master key and every state file stay as
  they are. There is no "lock off": the password cannot become empty. It rotates no key, on purpose
  (`THREAT_MODEL.md` §4.3 "Why a password change still rotates nothing", R33).
- **Recovery** (`recover_master_password`, [`api/core.rs#L125`](../../rust/fuzzy_crypto_core/src/api/core.rs#L125)):
  read the typed key, unwrap the master key from the recovery wrap, wrap it under the new master password, open
  the store. The recovery key, its lock and a vault box sealed to it stay valid. Two Argon2id runs.
- **New recovery key** (`new_recovery_key`, [`api/core.rs#L154`](../../rust/fuzzy_crypto_core/src/api/core.rs#L154)):
  the master password opens the master key, a new recovery key is drawn and the master key wrapped under it; its
  lock is sealed under the store key of the open store (a closed store is `StoreLocked`). Two Argon2id runs. When
  the vault has its own password, its password seals the vault key to the new lock (`vault_seal_for_recovery`,
  §10.6) — the master password alone cannot, by design; a wrong vault password stops the change before anything
  is deleted. The app then deletes the old recovery wrap, lock and vault box at once and stores the new ones when
  the user confirms the key is saved; once they are gone the old key opens nothing.
- **Lock** (`close`): the handle drops the store key and every cached state; every later call on the handle is
  `StoreLocked`. The app closes it on the Lock button, after the idle time, after the time in the background, and
  on every path that ends the session.

#### 10.2a Quick unlock (fingerprint or face) without a stored password

Until 2026-12-22 the app put the master password (or a vault's own password) itself behind the device's
biometric check. Now the crate makes a **quick-unlock copy**
([`api/quick_unlock.rs`](../../rust/fuzzy_crypto_core/src/api/quick_unlock.rs)):

| Item | Definition |
|---|---|
| secret | drawn by the crate, the recovery key's form: 19 random bytes and a check byte, shown as 32 base32 characters. It is never a password of the user's and is never shown |
| wrap, chats | `0x10` (§6.8): the **store key** under `Argon2id(secret's 20 bytes)`, AAD `store-key-quick-unlock` — `CryptoCore::create_quick_unlock` on an open store (a closed one is `StoreLocked`) |
| wrap, vault | `0x10`: the **vault key** under the same construction, AAD `vault-key-quick-unlock` ‖ `0x00` ‖ SHA-256(`wrapped`), where `wrapped` is the vault key's wrapping as the vault metadata stores it (the `0x10` or `0x20` of §10.6) — `VaultKey::create_quick_unlock(wrapped)` on an unlocked key. The copy is bound to that wrapping |
| open | `open_store_with_quick_unlock(store_dir, wrap, secret)` / `vault_unlock_with_quick_unlock(wrap, secret, wrapped)`: one Argon2id run. A secret that is not this wrap's, a malformed secret, a tampered wrap, a wrap of another role, or (vault) a `wrapped` other than the one the copy was made for is `WrongPassword` |
| where they live | the secret behind the OS biometric check (the app's `biometric_storage` item); the wrap in the app's ordinary secure storage, beside the other key wraps |

What this changes, stated exactly: someone who gets past the biometric check with code in the app obtains a
secret that opens one wrap on this device — the chats' store key, or the vault key — and nothing else: not the
master key, not the other scope, and no password the user may use elsewhere. The copy ends when the app deletes
the **wrap** (no biometric prompt needed, so the delete cannot be refused by the sensor): on a master password
change, a recovery, a vault password switch, a new enrolment and "erase everything". The store key does not
change with any of these, and the vault key only when the vault is given its own password, so a wrap **and**
secret captured before the delete keep opening that key —
the same limit as every other wrap here (`THREAT_MODEL.md` R33). A failed open is never a wrong password of the
user's: the app drops the copy and counts nothing.

**A vault's copy opens only the key the vault uses now** (security analysis round 2). The chats' store key
never changes, but a vault gets a **new key** when it is given its own password (§10.6). A copy of the old key
left behind by that switch — the app killed, or its storage failing, between the committed switch and the
clean-up — used to unlock the vault with a key that opens none of the re-sealed items, and new items were
then sealed under it, readable by nothing else. The core cannot compare the copy's key with the vault's (the
vault key is itself wrapped under a password), so the copy is bound, through its AAD, to the wrapping the
vault stored when the copy was made, and the app passes the wrapping it reads from the vault metadata at the
moment of the unlock. Any replacement of that wrapping — the new key of an own-password switch, but also a
changed vault password, a recovery or the way back to the master password, which keep the key — makes every
older copy `WrongPassword`: dropped, the vault stays locked, and the person turns quick unlock on again. A
stale copy can therefore never open a vault, whatever the app failed to delete. No test vector: it is the `0x10` of §6.8 under two new AADs,
and the tests assert round trip, another secret, a malformed secret, tamper and the role separation (store copy,
vault copy, password wrap) and that a copy made before a switch to the vault's own password is refused after
it (`api::quick_unlock::tests::a_copy_of_a_key_the_vault_no_longer_uses_does_not_open_it`).

### 10.3 Sealed per-chat state files

`<chat_id>.state` is a `0x20` blob (§6.9): `AEAD(store key, random nonce, aad = "chat-state" ‖ chat_id,
body)` ([`store.rs#L46`](../../rust/fuzzy_crypto_core/src/store.rs#L46), no separator — the chat id is fixed-length).
Vectors: `state_file` (a version 1 body, as builds before the post-quantum layer wrote it) and `state_file_pq`
(version 2, a chat created protected with its `0x08` invitation pending), each with its decrypted body in
`<name>.body.json`.

The body is compact serde JSON of `ChatState` ([`state.rs#L57`](../../rust/fuzzy_crypto_core/src/state.rs#L57)) —
fields in the table order below, no whitespace, no trailing newline; JSON is used *only* here, never on the wire:

| Field | Type | Meaning |
|---|---|---|
| `format_version` | `u8` | `2` since the post-quantum layer ([`state.rs#L20`](../../rust/fuzzy_crypto_core/src/state.rs#L20)); `1` is read and migrated in memory (below); anything else `UnsupportedFormat` |
| `role` | `"Inviter"` / `"Accepter"` | §2 |
| `chat_id` | string | must equal the requested chat id (belt; the AAD already enforces it) — else `Corrupt` |
| `account` | vodozemac `AccountPickle` | the chat's Olm account (private keys included) |
| `session` | vodozemac `SessionPickle` or `null` | the Olm session once connected |
| `our_ed25519` | 32 bytes | our identity key (denormalised from the account) |
| `peer_curve25519`, `peer_ed25519` | 32 bytes or `null` | the peer's keys once known |
| `send_counter` | `u64` | next counter to stamp on a sent message |
| `recv_highest`, `recv_seen_bitmap` | `u64` | the window of §8.2 |
| `verified` | bool | §5 |
| `last_invitation`, `last_acceptance` | bytes or `null` | the blob this side last produced, for re-display |
| `history_key` | 32 bytes | the chat's history key (§3, §10.4) — random, drawn with the account, wiped with the state |
| `pictures_secret` | 32 bytes, **omitted when absent** | A: its `r`, from creation. B: `r` once a revealed value opened the commitment (§5.2) |
| `pictures_commit` | 32 bytes, **omitted when absent** | B: the commitment of the `0x06` invitation it accepted |
| `pictures_mismatch` | bool, **omitted when false** | B: sticky — a revealed `r` did not open the commitment (§5.2) |
| `verified_by_pictures` | bool, **omitted when false** | `verified` was set by "Same pictures" rather than the full number (§5.2); cleared by a later mismatch together with `verified` |
| `pending` | array, **omitted when empty** | the results kept until the app has saved them (§10.3a): items `{receipt, kind, row, seal?, name?}` in the order they were kept; byte strings as JSON arrays of numbers |
| `pq` | object, **last**; required in version 2, absent in version 1 | the post-quantum state `PqState` (`PQ§12.1`): `born`, `peer_capable`, `epoch`, `rk`, `th`, `bind`, `send`, `recv`, `since_epoch`, `my_since`, `peer_since`, `pairing_seed`, `commit_ctx`, `offer`, `answer`, `verified_pq`, in that order; byte strings as JSON arrays of numbers. Its invariants are checked on load (`Corrupt`), including at most five receiving chains |

**Version 2 and the migration of version 1** (`PQ§12.2`, `§12.3`). This build writes `format_version 2` with
`pq` in every file it writes; a 1.1.7 build refuses that as `UnsupportedFormat` (its check), on purpose: the
struct tolerates unknown fields, so without the bump an older build would silently drop `pq` and continue the
chat unprotected — going back to an older app is unsupported for every chat this build has written. A version
1 body is migrated in memory when it is loaded: an empty `pq`; a `recv_highest` with the capability flag (an
old build accepted a flagged counter) has the flag removed and `peer_capable` set, the bitmap kept as it is;
a flag in `send_counter` or bit 63 in `recv_highest` is `Corrupt`. Read-only calls write nothing; the migrated
body is written with the chat's next mutation. A version 2 body without `pq` is `Corrupt`.

The four pictures fields are optional in both directions: a state file written before them has none and loads
with "absent / false" (such a chat answers `OldInvite`), and a chat that never uses them writes exactly the bytes
it wrote before — so the `state_file` vector (a `0x01` chat) is unchanged and `format_version` stays `1`.
`pending` (2026-12-22) follows the same rule: a state written by published 1.1.7 or by an earlier build of the
post-quantum branch has none and loads with an empty list, and a state with no kept result writes exactly the
bytes it wrote before, so both state vectors and the published-state fixture are unchanged (§12).

The vodozemac pickles are stored as the plain serde structs vodozemac ships (their JSON shape —
`signing_key.Normal`, `diffie_hellman_key`, `one_time_keys.{next_key_id, public_keys, private_keys}`,
`fallback_keys`, and the session's chains — is vodozemac's serde form, unchanged from 0.10.0 to 0.11.2, reproduced
verbatim in `state_file.body.json`; a vodozemac upgrade that changes it fails the vector check, and the states the
published 1.1.7 app saved under 0.10.0 are opened and used by the test `published_state` — Appendix A) — **not** through
`AccountPickle::encrypt`/`SessionPickle::encrypt` (whose scheme uses a deterministic IV and an 8-byte MAC).
One AEAD scheme with random nonces covers all local state. The JSON is produced into an exactly-sized buffer
that is wiped after use ([`state.rs#L27`](../../rust/fuzzy_crypto_core/src/state.rs#L27)), so no partial copy of a
key is left on the heap by buffer growth.

**Atomic write, save-before-return** ([`store.rs#L375`](../../rust/fuzzy_crypto_core/src/store.rs#L375),
[`#L556`](../../rust/fuzzy_crypto_core/src/store.rs#L556)): every mutation (pairing step, message, file key, flag)
runs inside `with_state_mut`: load (lazily cached), mutate, seal, write `<chat_id>.state.tmp` (mode `0o600`),
`fsync`, rename over `<chat_id>.state`, `fsync` the directory (unix). The result of the operation is returned
only after the rename. If the mutation, the seal or the write fails, the cached copy is evicted and the next
call re-reads the disk — the cache never holds a state that is not on disk, and a rejected operation leaves
the file byte-identical. On decrypt this means: a crash *between* Olm decrypt and the write leaves the message
key on disk, so the user re-pastes once; a crash *after* the write finds the result kept in the same file
(§10.3a), so nothing that was spent is lost.

**Delete** ([`store.rs#L580`](../../rust/fuzzy_crypto_core/src/store.rs#L580)): overwrite a stale `.tmp` and the
state file with zeros **in place** — opened without truncation, so the zeros land on the blocks that held the
ciphertext rather than on newly allocated ones — `fsync`, then unlink (since 2026-10-26; before, the file was
truncated first, which freed the old blocks unwritten). Best effort: on a copy-on-write file system (APFS on
iPhone and Mac, Btrfs) and on flash storage with wear levelling the old blocks can survive an in-place write;
there the protection of a deleted chat's old state is the platform's disk encryption. Idempotent. The history key goes with the state, so the
chat's sealed history (§10.4) is unreadable from then on by design — a chat re-created under the same id draws
a new key and answers `Corrupt` for the old seals.

### 10.3a Results kept until the app has saved them

The rule above ("the state is on disk before a result is returned") protects the keys. It did not protect the
**result**: the app writes its own record (a history row, a chat row) in a second step, and a kill, a lock or a
database error between the two lost a message, a file or a pairing for good, because its key was already spent
(security analysis round 1, 2026-12-21). Since 2026-12-22 the result is written **in the same atomic state
write** that spends the key ([`api/pending.rs`](../../rust/fuzzy_crypto_core/src/api/pending.rs),
[`state.rs` `keep_pending`](../../rust/fuzzy_crypto_core/src/state.rs)):

| Call | Spends | Keeps (`kind`) | `row` | `seal` | `name` |
|---|---|---|---|---|---|
| `decrypt_text_kept(chat, blob)` | what `decrypt_text` spends | `ReceivedText` | the history row (§10.4): `00` ‖ the blob's text without `Fuzz/`, whitespace removed — formed by the core from the decoded bytes | the `0x20` history seal of the text for that row | — |
| `encrypt_text_kept(chat, text)` | what `encrypt_text` spends | `SentText` | `01` ‖ the produced blob's text without `Fuzz/` | the history seal of the text | — |
| `prepare_file_receive_kept(chat, container, tag)` | the container's key message (§9.4) | `ReceivedFile` | `tag`: the app's stored path of the kept container (opaque to the core) | the kept file key (§9.6) | the file name the sender sealed inside |
| `complete_handshake_kept(chat, acceptance)` | the invitation's one-time key (§4.4) | `Paired` | the acceptance text, whitespace removed | — | — |

Each call returns what the plain call returns plus the seal and a **receipt** (16 lowercase hex characters,
random, unique within the chat). The rules:

- **One write.** The item is added inside the same `with_state_mut` as the spend. If the mutation, the seal, the
  bound check or the write fails, nothing is on disk: the key is unspent and no item exists. There is no moment
  at which a key is spent and its result exists only in memory.
- **Acknowledge after the app's own durable save.** `acknowledge(chat, receipt)` removes the item by the normal
  atomic write. The app calls it only after its database write (the history row, or the chat row marked
  connected) has returned successfully — for a file, after the row is written and the container has its final
  name. An unknown receipt, a second acknowledgement and a deleted chat are success and write nothing, so the
  call is idempotent; a locked store is `StoreLocked` and the item stays. **Durable means on disk:** the
  acknowledgement itself is synced (file and directory, §10.3), so the app's write must be too before it
  acknowledges — a database that only promises to survive an app crash can lose its last transaction in a
  power loss while the core has already dropped its copy (security analysis round 2). The app's database
  must therefore be opened with full durability (Isar: `relaxedDurability: false`; the package default is the
  relaxed mode). This is the app's side of the rule and cannot be enforced by the core.
- **A received file's container is durable too** (security analysis round 3). The spent key opens only the
  kept container, so the container must be on disk before the key message is spent and its final name before
  the acknowledgement. `prepare_file_receive_kept` syncs the container at the path it is given and that
  folder's entry for it before the state write that spends the key (`Io` with nothing spent if that fails;
  the app copied the container there a moment before, unsynced). After the app renamed or moved the kept
  container it calls `sync_kept_file(path)` (the file and its folder's entry, synced) and acknowledges only
  when that returned; this second half is the app's side. Without it a power loss within seconds of a
  receive could leave the row and the acknowledgement on disk and a short or missing container, with the
  intact copy a `Replay`.
- **Replay.** `stored_chats()` lists every state file that opens, with its handshake status and its number of
  items (a state that does not open is left out), and drops, with one write per chat that has one, every
  damaged file's key whose time is up (below); `pending_items(chat)` lists a chat's items, oldest first,
  read-only. Right after every unlock, and after a save that failed, the app writes the record of every item it
  finds, unless the record already exists (same chat, direction and blob text; for a file the same kept key; for
  a pairing the chat already connected), then acknowledges (`APP_LOGIC.md` §8.5). Replaying any number of times
  gives the same rows.
- **Bound.** At most 32 items and 8 MiB of `row` + `seal` + `name` per chat, and at most 3 MiB in one item. A
  call that would exceed a bound is `Io` **before** anything is spent: a database that keeps failing stops new
  opens and sends in that chat rather than losing them. The app answers `Io` with one replay and one retry.
- **No item is ever too large to save, and one waiting item never stops the next** (security analysis round
  2). Before, a text had no size limit: one of about 12.6 MB made a history row the app's database refuses
  for good, its item could never be acknowledged, and because it alone exceeded the byte bound every later
  open and send in that chat was `Io`, on both sides, until the chat was removed. Now a message text is at
  most 1 048 576 UTF-8 bytes (§6.5): a longer text is not locked, a longer blob is not opened, both
  `UnsupportedFormat` with nothing spent. The largest item is therefore such a text with its blob, about
  2.5 MiB, a small fraction of what one database row takes; and since the byte bound holds at least two items
  of the largest size, an item that is still waiting — for whatever reason — never refuses the next one by
  its size. What happens to an item the app cannot save: it stays, sealed, and is offered again after every
  unlock; the chat goes on beside it until 32 such items (or 8 MiB) wait, which is the "database keeps
  failing" case above. The core never drops an unacknowledged item by itself.
- **What an item holds.** No plaintext and no key in the clear: a text is the `0x20` seal under the chat's own
  history key, bound to its row — byte for byte what the history row stores for as long as the user keeps the
  message; a file's item is the same kept-key seal its row stores; a pairing's is the acceptance, which is not
  secret. The item lives only inside the sealed state file (store key), is wiped with the state in memory
  (`ZeroizeOnDrop`), and is gone from the file with the acknowledgement or with the chat (§10.3 Delete).
- **Forward secrecy** is unchanged: no key is kept longer than before, and the kept text has the protection the
  history gives it anyway (§10.4, §14) — an item is the history row, a few milliseconds early. The app has no
  "open without keeping" mode; if one is ever added it must use the plain calls. Likewise a future "delete one
  message" must acknowledge the row's item before it deletes the row, or a replay would write it again; today
  only whole chats are deleted, and their state goes first.
- **A file whose copy proved damaged keeps its key for the intact copy** (security analysis round 2). The
  structural check before the spend (§9.2) sees a missing header or a body shorter than a tag; a copy cut off
  or changed *inside* a chunk passes it, spends the key message and fails only in the run. The app then
  deletes that copy and acknowledges — and the intact copy of the same file was a `Replay` for good, although
  its key had been kept. Now, when the run of a kept receive ends `corrupt` and its receipt is acknowledged,
  the item's sealed file key moves to a second, bounded list in the state (`damaged`: the fingerprint of the
  container's header — SHA-256(`FUZZZYINK_FILE_HEADER_V1` ‖ `0x00` ‖ the header bytes), 16 bytes — the seal,
  the sender's file name). `prepare_file_receive_kept` on a container whose key message answers `Replay` or
  `TooOld` looks the header up there: a match is taken out, becomes a new kept item and a normal ticket, and
  the run proceeds as for a first receive (damaged again: back to the list; opened in full: gone with the
  acknowledgement). Only the same header, byte for byte, matches, and the key opens only the container it was
  made for (§9.4), so nothing else can be opened with it. Bounds, which are the forward-secrecy cost: at most
  4 such keys per chat (the oldest goes first), all dropped with the chat, and each dropped at the first of
  two ends, both counted **from the first proof of damage** and never started over (security analysis round
  3): after 64 further kept results in the chat, and seven days (604 800 seconds of the device's clock)
  after that first proof. The entry carries both (`wait: { age, until }`); a key taken out for another try
  carries them on its kept item (`waited`, the retry counted as one result, results kept meanwhile counted
  too) and goes back with them, or not at all once either end is reached. Before, a retry went back with a
  count of zero, so showing the damaged copy again kept the key without end, and a chat in which nothing
  else was kept held it for good. The time is enforced wherever a state is written (every state change
  drops what is over before anything else) and by `stored_chats()`, which the app calls after every unlock,
  so a chat in which nothing happens loses the key at the first unlock after the seven days; while the app
  is never unlocked the key stays in the sealed file, which nothing can open then either. A clock set back
  never lengthens the wait: an end further away than seven days counts as reached. A clock set forward ends
  it early, and the sender sends again. The key is in the sealed state for that time instead of being gone
  at the acknowledgement — the protection a kept file's key has in its history row anyway (§9.6). The run
  leaves word of a damaged container in the process's memory, since a run never touches the core: after a
  kill between the failed run and the acknowledgement the key is dropped as before and the sender sends
  again. The acknowledgement only reads that word and forgets it once its state write is on disk, so an
  acknowledgement that failed (`Io`: a full disk) changed nothing and the app's next one sets the key aside
  as the first would have (round 3; before, the failed one consumed the word and the retry dropped the
  key).
- **Not covered:** a failed file *send* still spends its message (the sender sends again; nothing is lost on
  the receiving side). The accepter's side of a pairing needs no item: an accept whose chat row was never
  written is undone by accepting the same invitation again (§4.5).

The plain calls (`decrypt_text`, `encrypt_text`, `complete_handshake`, `prepare_file_receive` +
`keep_received_file`) remain for the vectors and tests; the app uses the kept forms only. The tests kill the
handle at each step — before the state write (a directory that takes no file), in the middle of it (a torn
`.state.tmp`), after it and before the app's save, after the save and before the acknowledgement, and after it
— for every kind, on fresh chats and on the states the published 1.1.7 app saved
(`api/pending/tests.rs`, `api/files/tests/kept.rs`, `published_state.rs`).

### 10.4 Local seal of message history

The app keeps received *and* sent **text** plaintext locally (the ratchet makes a blob decryptable once, and a
sender can never decrypt its own output) — owner decision D-1, design (a). File rows carry no text seal: a
file row holds the stored path of its sealed container (§10.1), and a received file row's `sealedPlaintext`
holds the container's kept key instead (§9.6; its own AAD `kept-file-key` ‖ chat id, so it never opens as
history and history never opens as a kept key). Each text plaintext is sealed by
`seal_local(chat_id, row, plaintext)`: `AEAD(history key of chat_id, random nonce, aad = "local-seal" ‖ chat_id ‖
row, plaintext)` in a `0x20` blob, stored base64 in the database row. `row` is the row's own identity as the app
forms it: the direction byte (`01` sent, `00` received) ‖ the UTF-8 of the row's `Fuzz/` blob text (the chat id is
fixed-length, so no separator is needed). A seal copied onto another row — of this chat or another — or a row
flipped between sent and received no longer opens (`Corrupt`; security review 2026-10-22)
([`store.rs#L47`](../../rust/fuzzy_crypto_core/src/store.rs#L47), [`#L201`](../../rust/fuzzy_crypto_core/src/store.rs#L201),
[`#L610`](../../rust/fuzzy_crypto_core/src/store.rs#L610)); `open_local(chat_id, row, blob)` is the inverse. The
history key is the chat's own (§3): it is read from that chat's sealed state — the cached copy when the state is
loaded, else the file — so a chat the store does not know is `UnknownChat`, a tag failure (a tampered blob,
another chat's key, the right key under another chat's id or another row, which the AAD binds) is `Corrupt`. Vector:
`local_seal_chat`.

What this buys, stated exactly: a leaked **history key** opens one chat's history and no other's, on one device
(A's and B's keys for the same chat are independent). It does **not** limit a leaked **store key** or the master
password: the store key opens every state file, each state file holds its chat's history key, so whoever has the
store key reads every chat's history — the per-chat key is defence in depth below the store key, not a second
gate above it. History is therefore readable only while the store is unlocked; because the store key is wrapped
under the master key, and the master key under the master password, a copy of the database without the password
(or the recovery key) is ciphertext. No migration exists: seals written by the pre-F2-12 store-derived key (`HKDF(store key,
"fuzzy-local-seal-v1")`, AAD `local-seal` without a chat id) read as `Corrupt` at the core — an empty row in
the app, which never throws on a seal it cannot open (`THREAT_MODEL.md` §8) — that key was never shipped.

### 10.5 What is *not* sealed

Deliberately, so the reviewer is not misled: the app's Isar database is not encrypted as a whole. Chat names,
the chat id, timestamps, message ordering, file names and sizes, the `encryptedMessage` column (the `Fuzz/`
blob text itself — ciphertext, but a record that a message exists), and every other row are plaintext on disk.
Only the `sealedPlaintext` column, the vault item files and labels and the kept `.fuzz` files (§10.1) are sealed; a vault item's title, tags, group and
type are plaintext columns in the database. Of a vault item's list label (§10.6) a disk reader sees only what the
plaintext row already says: a label file exists for every password and file item without a password of its own
(empty when there is no username), and every label file has the same size (the label is padded to 256 bytes in
the core, a longer one cut), so neither its presence nor its size tells whether a username exists or how long
it or a file name is. Like every vault file, its modification time marks each content save. The wrapped store key lives in the platform
secure storage (Keychain / Keystore / DPAPI / libsecret) as a `0x10` blob.

**Files are kept sealed; plaintext exists only for one use** (2026-10-26, owner: "transfer ownership of
unfuzzed files to user and we store only fuzzed ones"). The app's private storage holds only sealed files:
the `.fuzz` containers of each chat and of Basics (§10.1) and the vault's items (§10.6). A received chat file
is kept as the container it arrived in, with its kept key (§9.6); a Basics container under its password.
When the user opens, saves or shares a file, it is unfuzzed into a fresh folder of the private hand-off folder
(`<application support directory>/handoff/`), shown in the app (images and plain text; text is never
selectable) or given to the system save dialog (Android `ACTION_CREATE_DOCUMENT`, a computer's save panel,
iOS the share sheet's "Save to Files") or the share sheet, and wiped right after: on closing the viewer, after
the save, when the app is back in front after a share (Android's share sheet returns before the target has
read), when the chat or Basics page closes, when the app locks (`UserFileStore.wipeAtLock`) and at every launch
(`UserFileStore.wipeTemporaryPlainCopies`,
which also deletes the file picker's cache copies, Android's old share staging `cache/user_files` and
`cache/share_plus`, the archive export's working file and, on a phone, the old Basics `Working Folder`).
A vault file item is shown from memory and written to the hand-off folder only to be saved or shared.
Nothing is written to a user-visible folder, to Android's public Downloads or MediaStore (no gallery
indexing), or to iOS's Files-app-visible Documents (the app no longer exposes it), and the app never hands a
plain file to another app to *open* it — so a received program cannot be run from the app. A file the user
saves or shares is the user's: it leaves as an ordinary file. Deleting a chat deletes its state (and with it
every kept key, §9.6), its message rows and its files folder. A file row's `encryptedMessage` column holds the
container's path relative to `sealed_files` (so iOS's container move between updates does not break it): the
database names the sealed file, not a plaintext one. While a hand-off copy exists it is plain on disk, in
user-private storage with the default file mode; a process kill leaves it until the next launch.
`THREAT_MODEL.md` §2.5, §7.13, R36.

### 10.6 Vault

The vault has its own 32-byte key ([`vault.rs`](../../rust/fuzzy_crypto_core/src/vault.rs)). By default it is wrapped
under the **master key** as a `0x20` with AAD `vault-key-wrap` (`vault_init_with_master`; one Argon2id run for the
master password), so the master password opens the vault (`vault_unlock_with_master`). On request it gets a
**password of its own** instead: a `0x10` with AAD `vault-key` under that password (`vault_unlock`,
`vault_rewrap`). The switch to its own password moves the vault to a new key (`vault_use_own_password`, below);
the way back, `vault_use_master_password` (the vault password opens the `0x10`, the master password opens the
master key, the key is wrapped under it), keeps the key. Which one a vault uses is read from
the wrapped key's type byte (`vault_uses_own_password`, synchronous, no key). Either way the vault key opens no
chat, and neither the store key nor any history key opens a vault item. An empty vault password is refused.

**Its own password means a new key and a new recovery key** (security review 2026-10-26). Every vault starts under
the master key (`vault_init_with_master`; there is no call that makes a vault with its own password from scratch).
`vault_use_own_password` ([`api/vault.rs`](../../rust/fuzzy_crypto_core/src/api/vault.rs)) takes the master
password, opens the master key and with it the current vault key, then draws a **new** vault key (wrapped as a
`0x10` under the new password), a **new** recovery key (the master key wrapped under it as a `0x10` AAD
`master-key-recovery`, its lock sealed under the store key) and seals the new vault key to the new lock (`0x11`);
three Argon2id runs. It hands back both keys as handles. The app then, in this order: locks the vault; re-seals
every item from the old key to the new one with `vault_reseal` (open under the old key, seal under the new one,
same id and version, fresh nonce; the plaintext stays in Rust and is wiped) into a copy beside each item file,
after first writing the new `vault.meta` beside the old one (`vault.meta.rekey`); deletes any old `0x11` box; then
commits with one rename of `vault.meta.rekey` over `vault.meta` and renames the item copies over the old files.
A stop before the commit leaves `vault.meta.rekey`, and the next read of the metadata deletes the copies and keeps
the old vault; a stop after it is finished at the next read by renaming the remaining copies. After the commit the
app deletes the old recovery wrap and lock and shows the new recovery key, keeping its wrap, lock and box only when
the user confirms it is saved (as at the first run). The result: a copy of the old `vault.meta` plus the master
password gives the old key, which opens no item kept after the switch; a recovery key somebody made earlier with
the master password opens neither the new box nor the master key. An item with a password of its own cannot be
re-sealed without that password; no screen makes such items any more, and the switch is refused if one exists.

**The recovery key opens a vault with its own password too** (owner, 2026-10-26); the master password alone still
does not. A vault under the master key needs nothing more: the recovery key opens the master key. A vault with its
own password is **sealed to the recovery lock** (a `0x11`, AAD `vault-key-recovery`, §6.10) of the key shown at the
switch. The master password reaches the master key, the store key and the lock's public half, none of which opens
the box.
The box needs no update when the vault password changes (`vault_rewrap`) — the vault key does not change — and is
deleted when the vault goes back under the master key. With the recovery key (a typo is `Corrupt`, before any
Argon2 run; another device's key `WrongPassword`) the vault gets a new password of its own, `vault_recover` (one
Argon2id run), or goes back under the master key,
`vault_recover_to_master` (the recovery key also opens the master key's recovery wrap; one Argon2id run); either way the vault is open and no item is
re-encrypted (the key does not change). A new recovery key reseals the box with the vault password (`vault_seal_for_recovery`, §10.2). Without a kept recovery key no box exists and
a vault with its own password is lost with its password; the app says which applies where the user chooses it.

Items are sealed under the vault key **directly** (no sub-key: the key has one purpose) as `0x20` blobs with AAD
`vault-item` ‖ u32 BE version ‖ item id ([`vault.rs#L129`](../../rust/fuzzy_crypto_core/src/vault.rs#L129)); a tag
failure is `Corrupt`. The version is the item's content version in the vault index (its database row); the app
writes the item file first and the row second, so after a stop between the two it opens the file at the row's
version or one ahead (and records the newer version). An item file copied over another item, or an older copy of
the same item put back, does not open (security review 2026-10-22). A password change, a switch back to the master
password or a recovery re-wraps the key and re-encrypts no item; only the switch to its own password moves every
item to a new key (above). The key is held in an opaque handle (`VaultKey`) that behaves like the store
handle (`close` → later calls `StoreLocked`). The vault's auto-lock is a constant of the app (5 minutes after
opening), not a value in `vault.meta`. Vectors: `wrapped_vault_key`, `vault_key_wrap`, `vault_item`, `vault_label`,
`recovery_lock`, `vault_key_recovery`.

**List labels** (2026-10-26). So that My safe's list can show a password's username or a file's name without
opening any item, each password and file item also has a small label file, `<item id>.label`, sealed by calls of
its own (`vault_seal_label`, `vault_open_label`, `vault_reseal_label`): a `0x20` under the vault key with AAD
`vault-label` ‖ u32 BE version ‖ item id, bound to the item and its content version like the item but in its own
domain, so a label never opens as an item, as another item's label or at another version, and an item never
opens as a label, whatever the ids. The plaintext is always 256 bytes, padded in the core: one length byte, the
label's UTF-8 text cut at a character boundary to at most 255 bytes, zeros to the end (any other shape is
`Corrupt`); every label file is 302 bytes. A password item without a username has an empty label, so neither the
file's presence nor its size says anything about the label (security review 2026-10-26). The app writes it after
the item file and before the database row; the list opens it at the row's version or one ahead and shows the
item's type when it does not open (a stop left it behind) or is empty. It is opened only while the vault is open,
leaves the app's memory when the vault locks (with the vault or with the whole app), holds no password, note or
file content, and is deleted with the item. A note and an item with a password of its own have none (only that
password opens anything of such an item). The switch to the vault's own password re-seals each label with its
item (`vault_reseal_label`, staged and committed with the items); every label that did not move — it did not
open, a file step failed, its item file is missing, it has no row — is deleted before the commit, and if that
delete fails the switch stops and the old vault stays whole, so no label is left under the old key. Vector:
`vault_label`.

### 10.7 Sealed app settings

A setting that guards the app — today only the auto-lock times — is sealed under the **store key** as a `0x20` with
AAD `app-setting` ‖ name ([`store.rs#L48`](../../rust/fuzzy_crypto_core/src/store.rs#L48); `seal_setting` /
`open_setting` on the store handle, name 1..=64 bytes). An edited blob is `Corrupt`, and the app then uses its
standard times; the app also accepts only the times it offers. The settings can be read only while the store is
open.

---

## 11. Password formats

**Argon2id everywhere.** One implementation, `derive_kek` ([`store.rs#L101`](../../rust/fuzzy_crypto_core/src/store.rs#L101)),
is the crate's only Argon2 entry: the master key (under the master password and under the recovery key), a vault
key under its own password, password-sealed blobs and password-mode files all go through it. The one key derived
without it is the recovery lock (§10.2): its input is the crate-drawn 152-bit recovery key, not a password.

| Parameter | Value written by this build | Where |
|---|---|---|
| algorithm | Argon2id, version 0x13 | `argon2` 0.6.0 |
| `m_cost` | 65 536 KiB (64 MiB) | [`store.rs#L32`](../../rust/fuzzy_crypto_core/src/store.rs#L32) |
| `t_cost` | 4 | same |
| `p_cost` | 1 | same |
| output | 32 bytes | same |
| salt | 16 random bytes per wrap/seal/file | §6.6–6.8 |

**Why the parameters are in every header.** They are inputs the *decoder* needs, and they are the knobs a
future build may turn (a slower phone may need `t = 3`; a memory-richer one more): recording them next to
the salt lets any later build open any earlier blob without a format change. They are authenticated — by
the AAD in the `0x05` blob, by the AAD in every file chunk, and (for `0x10`) by the tag itself, since a
changed parameter derives a different KEK.

**Caps on attacker-controlled headers.** Because a pasted `0x05` blob, a received container or a tampered
`0x10` blob dictates the cost, the decoder refuses `m_cost > 262 144 KiB (256 MiB)`
([`store.rs#L41`](../../rust/fuzzy_crypto_core/src/store.rs#L41)) or `t_cost > 16`
([`store.rs#L44`](../../rust/fuzzy_crypto_core/src/store.rs#L44)) — and anything `argon2::Params::new` rejects, e.g.
`p = 0` or `m < 8·p` — as `Corrupt` **before allocating a single block**. The worst header a peer can make the
device compute is therefore 256 MiB × 16 passes (≈ 2 s on a 2021 laptop in release, more on a phone). All
Argon2 runs in the process are serialised by one lock, taken *before* the block buffer is allocated
([`store.rs#L55`](../../rust/fuzzy_crypto_core/src/store.rs#L55)), so peak memory is one buffer, and that buffer
is owned by the crate and wiped after the run (the `argon2` crate does not wipe its own).

**Password-sealed blob `0x05`** (§6.7; vector `password_sealed_text`): `open_bytes`
([`passwords.rs#L62`](../../rust/fuzzy_crypto_core/src/passwords.rs#L62)) decodes the layout (`UnsupportedFormat` /
`Corrupt`), takes the AAD from the received bytes, derives the key with the header's parameters (caps as
above), opens. **A tag failure is `WrongPassword`** — wrong password and tampered blob are indistinguishable,
and the UI says so. `open_text` additionally requires UTF-8 plaintext (`Corrupt`). Whitespace inside the
pasted text is ignored (§6.1).

Passwords arrive over the FFI as strings and are moved into wiped buffers on the first line of every
function; the KEK is a wiped 32-byte buffer; the AEAD object wipes its key on drop.

---

## 12. Versioning policy

- **Magic, version, type** (§6.2) are the whole negotiation. A decoder that does not recognise all three
  refuses the input and never guesses: a version above its own, or a type byte it does not know, is
  `NewerVersion` (the app says "Needs a newer Fuzzzy Ink"); anything else it does not recognise is
  `UnsupportedFormat`.
- **A version bump (`0x01` → `0x02`) means an incompatible layout** of the envelope or of any payload it
  carries. Nothing in this document survives a version bump unless the next document says so explicitly.
  This build carries no compatibility shims and no legacy readers (the project's rule for the hardening);
  whether a version-2 build would read version-1 blobs is a decision that version's document must make —
  the version-1 layout is not designed to coexist with another version in one decoder.
- **Adding a type byte is not a bump.** New types can appear under version 1; an old build reports them as
  `NewerVersion`, which is the intended behaviour for "this build cannot read that".
- **Removing or changing the meaning of a type byte, a field, an AAD string, a domain string, a KDF
  parameter's semantics, a nonce layout or a check in §7.2** is a bump.
- **Inner header version** (`inner_version`, §7.1) and **state body version** (`format_version`, §10.3) are
  independent counters with the same rule each: an unknown value is refused. They are bumped only when their
  own layout changes.
- **Safety-number version** (`SAFETY_NUMBER_VERSION`, §5.1) is a third independent counter. It is not on the
  wire — each device computes the number locally — so instead of being refused it is **shown** next to the
  digits. Changing anything in the derivation of §5.1 bumps it; the domain string's `V<n>` follows it. The
  safety pictures (§5.2) are version 2 of the same check (`SAFETY_PICTURES_VERSION`) with the same rule.
- **The pictures additions (2026-12-04) are not an envelope bump.** The `0x06` invitation is a new type byte
  (old builds: `NewerVersion`); inner header version `0x02` is new and appears only inside chats that a `0x06`
  invitation created, whose accepter is therefore a build that reads it; the state fields are optional (§10.3).
  This build reads `0x01` invitations and inner version `0x01` exactly as before.
- **The post-quantum layer (2026-12-21, `PQ_LAYER.md`) is not an envelope bump.** It adds the type bytes
  `0x07`, `0x08`, `0x09`, `0x0A` (old builds: `NewerVersion`) and inner header version `0x03`, sent only to a
  partner known to read it. The **state body version is bumped** to 2 (§10.3), because its layout changes and
  an older build must not load it. Bit 62 of the inner `counter` became the capability flag in the
  post-quantum layer; this narrows the meaning of a field without an envelope bump because every version-1
  decoder accepts the flagged value as a larger counter, `PQ_LAYER.md` §7.1. Safety number version 3 and
  pictures version 4 follow the rule above (shown, not refused).
- **The kept results (2026-12-22, §10.3a) are not a bump of anything.** No wire format, type byte, AAD string
  or error code changes. The state body gains one field that is optional in both directions, like the pictures
  fields: a body without it (published 1.1.7, earlier builds of the post-quantum branch) loads as "nothing
  kept", needs no migration and is written back unchanged; a body with it is still version 2. An older
  version-2 build would ignore the field and drop it with its next write, which loses only the unsaved results
  (what every build before this one did) and never weakens a chat; no published build reads version 2 at all,
  and going back to an older build stays unsupported (§10.3). The quick-unlock wraps (§10.2a) are two new AAD
  role strings of the storage-only `0x10` blob, added, none changed.
- **The round-two fixes (2026-12-22) are not a bump either.** The state body gains optional fields only: the
  `damaged` list and an item's `header` (§10.3a), and `aside` inside the post-quantum `answered` record
  (`PQ_LAYER.md` §4.6); a body without them loads as before and is written back unchanged. The message size
  limit (§6.5) refuses, it does not change a format. The AAD of a **vault's** quick-unlock wrap changed
  (§10.2a): a copy made by an earlier build of this branch no longer opens and is dropped — quick unlock
  never left the branch, so no published app holds one. What earlier builds of this unpublished branch saved
  is otherwise not kept compatible on purpose (`PQ_LAYER.md` §19 limit 17).
- **The round-three fixes (2026-12-22) are not a bump either.** An entry of the `damaged` list carries
  `wait: { age, until }` in place of `age`, and a kept item may carry `waited` (§10.3a). Published 1.1.7
  never wrote either. A state of an earlier build of this branch that held a damaged file's key does not
  load (`PQ_LAYER.md` §19 limit 17: the release condition there covers it). The text-file limit of the peek
  (§6.5), the offer rule of `PQ_LAYER.md` §8.2 and the new `sync_kept_file` call change no format.
- **Argon2 parameters are data, not format** (§11): changing the values a build *writes* is not a bump.
- **Text encoding.** Version 1 has exactly one text encoding, base64url without padding, and no encoding byte
  after `Fuzz/`. The design note that a base91 encoding could later be added as "encoding `0x02`" of the
  same binary blob has *not* been implemented: the shipped envelope carries no such byte. A second encoding
  would have to be introduced with an explicit discriminator (a new prefix or a byte after the prefix) and
  documented here; a version-1 decoder fed base91 text refuses it at §6.1 step 3, because base91 uses
  characters outside the base64url alphabet — it can never be misread as base64url.
- **Crate pins** (§15): the four cryptographic crates and the FFI crate are `=`-pinned in `Cargo.toml`; the
  other eight dependencies are caret ranges. The effective pin for *every* crate is `Cargo.lock`, which CI builds
  `--locked`, so no resolution can change without a lock-file commit. A dependency upgrade that changes bytes
  additionally fails the vector check in `cargo test` (§Appendix A) and is therefore a deliberate act, not an
  accident.

---

## 13. Trust boundaries

Fuzzzy Ink is a Flutter app; the crate is reached through `flutter_rust_bridge` 2.13.0 (frb). The boundary
is drawn so that **no key material ever crosses it**.

**Crosses the FFI, Dart → Rust:** passwords and a typed recovery key (as strings; moved into wiped buffers
immediately), the wrapped `0x10`/`0x11`/`0x20` key blobs (ciphertext; the recovery lock is a `0x20`), a history row's binding (direction byte and blob
text), a vault item's id and version, a setting's name, `Fuzz/` blob texts and container paths (attacker-controlled input), chat ids
(validated by shape on entry), plaintext the user typed (to be encrypted), file paths, the verified flag and the
safety-number version that was on the screen.

**Crosses the FFI, Rust → Dart:** `Fuzz/` blob texts and `0x10`/`0x11`/`0x20`/`0x05` blobs (ciphertext), a new recovery
key's text, once, to be shown to the user (it is a password for the master key, like the master password the user
types; the app never stores it), the plaintext the user asked to see (a decrypted message, an opened local seal, a decrypted vault item), the
safety-number string, status enums (the post-quantum status `PqStatus` of `pq_status` among them: a state,
whether the chat was created protected, whether it refuses classical messages, the epoch number and the
quantum check — no key material), progress events, file names, and the 15 `CoreError` variants
(payload-free — no OS error text, no path, no key or digit ever appears in an error).

**Never crosses:** the master key, the store key, the KEK, the history keys, the vault key, the recovery lock's
secret half and a box's ephemeral secret, file keys, Olm accounts and
sessions, message keys, state-file bodies, and nothing of the post-quantum layer: no ML-KEM seed, shared
secret, root key, chain key or outer message key. They live inside four opaque handles the Dart side holds by
reference only — `CryptoCore` (the unlocked store), `VaultKey`, `FileTicket` (a prepared file job with its
key), `FileJob` (a pause/cancel word, no secret) — and every function that touches a key is asynchronous
(runs on frb's thread pool). The only synchronous functions in the crate are `blob_type_of`, `vault_uses_own_password` (a type byte),
`invitation_is_protected` and `blob_is_protected` (a type byte each), `peek_chat_id`
([`api/formats.rs#L22`](../../rust/fuzzy_crypto_core/src/api/formats.rs#L22), [`#L41`](../../rust/fuzzy_crypto_core/src/api/formats.rs#L41))
and the three `FileJob` controls ([`api/files.rs#L85`](../../rust/fuzzy_crypto_core/src/api/files.rs#L85)) — none
touches a key. `peek_chat_id` reads the chat id out of an `0x01`/`0x02` blob **without** verifying its
signature and **without** the uuid shape check — Dart receives whatever 1..=255 bytes of UTF-8 the blob
carries. It is a routing hint only: the Dart side validates the uuid shape before using the string as a key,
path or query, and every crate operation that acts on that id re-validates it and re-verifies the blob (§4.1).

**What the Dart side is trusted with** (and the threat model must account for): the clipboard (a blob on it
is readable by any app that can read the clipboard), the database (§10.5), the platform secure storage for
the wrapped store key, the file system paths it passes in, and the screen. On macOS in the *development*
flavour the wrapped store key is placed in the login keychain rather than the data-protection keychain, so
unsigned developer builds can run; staging and production builds use the data-protection keychain.

**Inside the crate:** every secret is a `Zeroizing` buffer or a `ZeroizeOnDrop` struct, wiped on drop; the
crate's own key-holding structs (`ChatState`, `FileKeyBody`, `OpenStore`, the opaque handles) derive neither
`Debug` nor `Clone` — note that the `Zeroizing<[u8; 32]>` / `Zeroizing<Vec<u8>>` buffers themselves do carry
`zeroize`'s `Debug`/`Clone` impls, so the guarantee against a key ever being printed rests on the fact that
there is no logging anywhere in the crate and no `format!` of a secret, not on the type system. Comparisons of secret-derived bytes against
state use `subtle::ConstantTimeEq` (§4.4, §7.2). Public-data comparisons (magic bytes, chat-id strings) are
ordinary comparisons on purpose. The crate never reads environment variables, files outside the store
directory or the paths it is given, or the network (it has no network code at all).

---

## 14. The forward-secrecy argument

**Claim.** A message blob (text or file) can be decrypted once, on the device it was addressed to, and never
again by anyone — including that device after it has done so, and including the sender. This is **forward
secrecy** (past messages stay closed). The complementary property, **post-compromise security** (a copy of the
state stops working), holds only after a DH ratchet round trip — point 3 below states exactly what a copy of
the state file can read.

1. **Per-message keys.** Every blob is an Olm message; Olm derives a fresh message key from the receiving
   chain for every chain index and, on a ratchet step, a fresh chain from a fresh Diffie-Hellman. This is
   vodozemac's double ratchet, unmodified (§8.1).
2. **The receiver deletes the key on use.** A message key that was consumed is removed from the skipped-key
   store; a current-chain key is advanced past. A second decrypt of the same blob yields `MissingMessageKey`
   from vodozemac — asserted at the Olm layer, not merely at the API, by `api::messages::tests::forward_secrecy`
   and `api::files::tests::forward_secrecy_for_files`.
3. **The deletion is persisted before the plaintext is returned** (§10.3). A snapshot of the sealed state file
   taken *after* message N−1 was read cannot decrypt N−1 or anything earlier (their keys are already gone from
   that snapshot) — forward secrecy holds for everything already read. **But the snapshot holds the receiving
   chain key**, so, together with the store key (or the master password, or the recovery key, that unwraps it), it decrypts N *and
   every later message the peer generates on that same receiving chain* — reading it on the live device does not
   close a *copy*. The copy stops working only at the next DH ratchet step, which needs a round trip: this device
   sends, the peer receives that message (advancing its ratchet), and the peer's next message arrives on a new
   chain the copy never had. Verified against the crate: a copy of B's state taken after reading one message
   opened three messages A generated afterwards; after B replied and A had read the reply, the copy got
   `Corrupt` on the next one. Post-compromise security is therefore "after a round trip", not "immediately".
4. **The sender cannot decrypt its own output.** An Olm sender holds the sending chain only; feeding its own
   blob to its own session fails the MAC (`InvalidMAC`, mapped to `Corrupt`). This is why sent plaintext must
   be kept locally (§10.4).
5. **Files inherit the property.** The file key is a random 32-byte key that exists only inside one Olm
   message (§9.4). Once that message is consumed the key is unrecoverable from the protocol; the container's
   chunks are useless without it.
6. **The window limits how long a key waits** (§8): at most 40 skipped keys per chain, 5 chains, and never
   further than 63 counters behind the newest accepted message. A key that is evicted is gone; the blob it
   protected is undecryptable forever. This bounds the exposure of a seized device to the *unread* blobs still
   inside those windows — plus, per point 3, whatever the peer keeps sending on the current chain until a round
   trip ratchets past the seized chain key.
7. **What the argument does not cover.** The plaintext the app keeps locally (§10.4) is protected by the app
   lock, not by the ratchet; a device attacker who has the unlocked store, or the password, reads history — and,
   with a copy of the state, reads *forward* on the current receiving chain until the peer ratchets (point 3),
   so the incremental exposure of a state copy over the history it already reveals is future messages, not
   past ones. The identity keys of a chat are long-lived and their compromise lets an attacker impersonate that
   party in *that* chat going forward (not read past messages). All of this is the threat model's subject, not
   this document's.
8. **The outer layer adds the same property under keys from ML-KEM only** (`PQ§4.5`, `§4.8`, `§8.4`). Every
   protected message has its own outer key `mk_n`, wiped after its one AEAD call; a sending chain key is
   overwritten per message and wiped when the next epoch is installed; a nonce is drawn fresh per message, so
   a restored older state never repeats a key and nonce pair. A copy of the state reads forward at the outer
   layer until the first re-key whose offer was created after the copy (one more epoch if the copy held an
   outstanding offer or the pairing seed); re-keys run every 10 (inviter) / 12 (accepter) messages and need
   one message each way. Against an attacker who can break X25519 this re-key is the only healing.

---

## 15. Reference crates and versions

In `rust/fuzzy_crypto_core/Cargo.toml` the cryptographic crates `vodozemac`, `chacha20poly1305`, `aead-stream`,
`argon2`, `libcrux-ml-kem`, `hkdf` and the FFI crate `flutter_rust_bridge` are exact (`=`) pins; `sha2`, `zeroize`, `getrandom`,
`subtle`, `base64`, `serde`, `serde_json` and `thiserror` are caret ranges. **The real pin is `Cargo.lock`**,
which resolves every crate to the version below, and CI builds `--locked`, so a different resolution cannot
build without a lock-file change. Toolchain: Rust 1.98.1 (`rust-toolchain.toml`), Flutter 3.41.7 / Dart 3.11.5
(`.fvmrc`).

| Crate | Version | Role here | Audit / provenance |
|---|---|---|---|
| `vodozemac` | 0.11.2 (`default-features = false`, `features = ["precomputed-tables"]`) | Olm v1: accounts, one-time keys, 3DH, double ratchet, message encoding, Ed25519 verify (`verify_strict`) | Least Authority, "Matrix vodozemac Final Audit Report", March 2022 — no significant findings; https://matrix.org/media/Least%20Authority%20-%20Matrix%20vodozemac%20Final%20Audit%20Report.pdf. Olm spec: https://gitlab.matrix.org/matrix-org/olm/blob/master/docs/olm.md. Updated from 0.10.0 on 2026-12-21 for RUSTSEC-2026-0451 (incomplete wiping of secrets) and RUSTSEC-2026-0510 (panic on a malformed base64 Ed25519 key); the Olm message bytes, the pickle form and every vector are unchanged. `precomputed-tables` keeps curve25519-dalek's base-point tables, which 0.10.0 enabled through the dalek crates' defaults (without them keygen is ~2x and Ed25519 signing ~3x slower) |
| `chacha20poly1305` | 0.11.0 (`zeroize`) | XChaCha20-Poly1305 for every AEAD use (§6.7–6.9, §9) | RustCrypto AEADs; NCC Group audit of the `chacha20poly1305` crate, 2020, no significant findings (report linked from the crate README: https://github.com/RustCrypto/AEADs/tree/master/chacha20poly1305). vodozemac 0.11.2 uses the same 0.11.0 |
| `aead-stream` | 0.6.0 (`alloc`) | the STREAM construction (BE32 nonce layout) of §9.1 | RustCrypto AEADs (same repository); implements the STREAM construction of Hoang, Reyhanitabar, Rogaway, Vizár (2015) |
| `argon2` | 0.6.0 (`zeroize`) | Argon2id of §11 | RustCrypto password-hashes; RFC 9106; parameters per OWASP Password Storage Cheat Sheet |
| `sha2` | 0.11.3 | SHA-512 for the safety number and the safety pictures, SHA-256 for the pictures commitment (§5); SHA-256 for the recovery key's check byte and for the X9.63 KDF of the recovery lock and box (§6.10, §10.2); SHA-512 for the post-quantum transcripts and safety versions 3 and 4, SHA-256 for the version 4 commitment and the answer hash (§18); the hash under `hkdf` | RustCrypto hashes (vodozemac 0.11.2 uses the same `sha2` 0.11.3) |
| `libcrux-ml-kem` | 0.0.13 (`default-features = false`, `features = ["mlkem768"]`) | ML-KEM-768 (FIPS 203) of the post-quantum layer: key generation from a 64-byte seed, encapsulation with caller randomness, decapsulation, `validate_public_key` (§18, `PQ§2`) | Cryspen; formally verified with hax and F\* (panic freedom, functional correctness against FIPS 203, secret independence of the portable code); the implementation libsignal ships. Its helpers `libcrux-sha3` 0.0.13, `libcrux-intrinsics` 0.0.11, `libcrux-secrets` 0.0.9 are past every RustSec advisory filed against them. Checked here against the NIST ACVP ML-KEM-768 vectors on aarch64 (NEON) and on the portable path |
| `hkdf` | 0.13.0 | HKDF-SHA-512, the one KDF of the post-quantum key schedule (`PQ§4.2`): epoch secrets and chain steps. Already in the lock through vodozemac's ratchet, now a direct dependency | RustCrypto KDFs (RFC 5869) |
| `subtle` | 2.6.1 | constant-time comparisons (§4.4, §7.2) | dalek-cryptography |
| `zeroize` | 1.9.2 (`zeroize_derive`) | wiped buffers and structs (§13) | RustCrypto utils |
| `getrandom` | 0.4.3 (`sys_rng`) | the only randomness source: nonces, salts, keys, one-time-key seeds (vodozemac draws its keys through `rand` 0.10.5 on the same `getrandom` 0.4.3) | rust-random |
| `base64` | 0.22.1 | base64url-no-pad text envelope (§6.1) | marshallpierce/rust-base64 |
| `ed25519-dalek` / `x25519-dalek` / `curve25519-dalek` | 3.0.0 / 3.0.0 / 5.1.0 | vodozemac's curves (transitive); the recovery lock's X25519 goes through vodozemac's `Curve25519SecretKey`/`Curve25519PublicKey` (§6.10) | dalek-cryptography (transitive through vodozemac; not separately audited for this project) |
| `serde` / `serde_json` | 1.0.230 / 1.0.157 | state-file body only (§10.3) | — |
| `flutter_rust_bridge` | 2.13.0 (Rust, Dart and codegen in lockstep) | the FFI (§13) | — |
| `thiserror` | 2.0.20 | `CoreError` | — |

Nothing else in the crate is cryptographic: there is no hand-written primitive, no custom MAC, no custom encoding
of Olm messages. The one KDF the crate composes itself is the standard ANSI X9.63 / SEC 1 KDF with SHA-256, one
output block (a single `SHA-256(Z ‖ 00000001 ‖ shared info)` call), for the recovery lock and box (§6.10). `vodozemac`'s `libolm-compat` feature is disabled — libolm pickles are
never read. vodozemac 0.11 also brings the `hpke` crate (Matrix QR login); this crate calls none of it. The crate must never be built with `--cfg fuzzing`: under it vodozemac's `Ed25519PublicKey::verify`
is a no-op (a standing comment at the top of `lib.rs` records this).

---

## 16. Threat model

This document describes the mechanism; the threat model — assets, trust boundaries, the adversaries (passive
channel observer, active attacker on the pairing channel, device thief with and without the master password,
malicious peer, harvest-now-decrypt-later), what is and is not defended, and residual risks — is
`THREAT_MODEL.md` (F5-2). Read §13 and §17 here as its inputs.

---

## 17. Known limitations

Stated so a reviewer does not have to discover them.

1. **Man-in-the-middle until the safety number is compared.** The pairing authenticates blobs to the keys
   inside them, not to people. An attacker who replaces *both* blobs in transit (the invitation on the way
   to B and the acceptance on the way to A) holds two sessions and relays. The safety check (§5) detects this
   — the 60 digits differ (version 1), and the 4 pictures differ except with probability 2⁻³² per pairing
   (version 2) — but only when the users compare it out of band. Until then the chat works and is not
   authenticated. A two-blob SAS without a commitment would be grindable by an active attacker; the pictures
   avoid that by committing to `r` in the invitation and revealing it in A's first messages, i.e. using the
   first message as the third step (§5.2). The cost: B gets the pictures only after A's first message.
2. **The counter window is stricter than Olm** (§8.2): a message more than 63 behind the newest accepted one in
   its direction is refused even though Olm could still decrypt it (and Olm itself keeps only 40 per chain,
   5 chains). Whether to widen the window or make it per-chain is an open product decision; the core ships the
   stricter rule.
3. **Plaintext at rest — owner decision D-1, answered 2026-09-13: design (a) with a per-chat key.** This build
   stores sent and received plaintext locally because a ratcheted blob cannot be re-read; each chat's history
   is sealed under that chat's own history key, which lives in the chat's state file under the store key
   (§10.4). The per-chat key bounds a *history-key* leak to one chat; it does not bound a *store-key* leak,
   which opens every state and therefore every history key. The sealed copy is exactly as strong as the master
   password (and the recovery key, a second way to the master key); there is no "lock off" and no empty-string
   wrap.
4. **Metadata is not sealed** (§10.5): chat names, timestamps, message counts and the blob texts themselves are
   readable in the database.
5. **A corrupt chat-mode file consumes its message** (§9.4): the key message is opened — and the ratchet
   advanced — before the chunks are verified, because doing it the other way round would keep the message key
   alive while the file key sits outside the store. A damaged file must be re-sent; the app says so.
6. **Olm's 8-byte MAC** (Olm v1 truncates HMAC-SHA256 to 8 bytes per message). There is no online oracle in a
   paste-only protocol — every trial is a user pasting a blob, every failed paste leaves the state file
   byte-identical, and a forgery that passed the MAC would additionally have to decrypt to a valid inner header
   carrying the right chat id and both 32-byte identity keys (§7.2) — but the reviewer should know the tag length.
7. **Olm encoding malleability.** vodozemac re-encodes the protobuf-style Olm message it MACs, so a handful of
   non-canonical encodings (an unknown protobuf field, the high bit of an X25519 key, which curve25519-dalek
   masks) of the *same* message are accepted as that message. Same plaintext, same key consumption; not a
   forgery. Inherent to Olm, documented here so nobody mistakes a fuzzer's "accepted mutant" for a bypass.
8. **macOS development flavour uses the login keychain** for the wrapped store key so that unsigned developer
   builds run; it is a development-only setting, not shipped in staging or production.
9. **Hostile Argon2 headers cost up to 256 MiB × 16 passes** (§11) before being refused by the tag. A phone may
   take ten seconds on the worst accepted header; it will not crash.
10. **One process per store.** In-process access is serialised; across processes the store directory carries an
    exclusive OS file lock (`<application support directory>/fuzzy_crypto_store.lock`, `flock` on Linux, macOS,
    Android and iOS, `LockFileEx` on Windows), taken by `open_store` and released when the last handle closes or
    the process ends ([`store.rs#L422`](../../rust/fuzzy_crypto_core/src/store.rs#L422)). A second copy of the app
    gets `Io` from `open_store` (after about a second of retries) instead of racing the first one's atomic
    writes — so it can neither corrupt a chat's state nor reuse a counter or a message key. Handles in one
    process share the lock (since 2026-10-26), and handles opened with the same store key also share one
    state cache, with every load, mutation and write of a chat under its mutex (since 2026-12-21, security
    analysis round 1): two handles can never each advance their own copy of a chat, whatever order the app opens,
    uses and closes them in. A handle with another key cannot open those states and keeps its own cache.
11. **`.part` after a process kill** (§9.3) stays on disk until the next job over the same output.
12. **Post-quantum protection covers protected messages only** (§18, `PQ_LAYER.md` §19): messages sent before a
    chat was protected — and the first message in each direction after both apps were updated — stay
    classical and a future quantum computer could open a recording of them; an upgraded chat's first key
    exchange is authenticated by classical cryptography only until the version 3 number is compared; the
    vault's recovery box stays X25519 (a later project). No deniability claim, no multi-device, no key
    rotation of a chat's identity keys (delete and re-pair instead).
13. **An Ed25519 identity key is per chat for the life of that chat.** Its compromise allows impersonation in
    that chat from then on; it does not reveal past message keys (§14).
14. **A copy of the sealed state plus the store key reads forward until the peer ratchets** (§14.3). Whoever
    holds a `<chat_id>.state` file and the store key (or the master password, or the recovery key, which unwraps it) can decrypt every
    message the peer sends on the current receiving chain after the copy was taken — not messages already read
    (forward secrecy), but future ones, until this device sends and the peer's next message arrives on a fresh
    chain. Post-compromise security needs that round trip; nothing in the protocol forces one.
15. **Files the user takes out, and exported archives, are outside every guarantee above.** The app keeps
    files sealed (§9.6, §10.5): a kept received file has the protection of the chat's text history, not forward
    secrecy. A file the user saves or shares leaves as plaintext, and an archive export is the chat's plaintext
    under a user-chosen password (§9.5); once outside the app, neither is sealed by the store, gated by the
    master password, or covered by forward secrecy. A hand-off copy is plain on disk while it is in use (§10.5).
16. **The recovery key opens everything, the vault with its own password included** (§10.6). A vault's own
    password protects it from someone who has the master password, not from someone who has the recovery key.
    A new recovery key needs the vault's password to keep that vault recoverable; without it the change is
    refused rather than made with a key that would not open the vault. The lock is sealed under the store key,
    which the master password reaches: someone who has the master password **and** can write the app's secure
    storage could plant a lock of their own, and a vault given its own password after that would be sealed to it.
    The vault's own password assumes the device was not tampered with by someone who already holds the master
    password.

---

## 18. The post-quantum layer (summary of `PQ_LAYER.md`)

`PQ_LAYER.md` is normative for the layer; this is its map onto the sections above.

- **Construction** (`PQ§4`): every Olm message of a protected chat is sealed again,
  `AEAD(mk_n, random nonce, header bytes, olm_type ‖ olm_body)`, with `mk_n` from a per-direction hash chain
  (HKDF-SHA-512) whose epoch keys come from an ML-KEM-768 shared secret, the previous root key and a
  transcript hash over both identities, the epoch, the previous transcript, the key and the ciphertext. No
  Olm secret enters the outer keys and nothing of the outer keys enters Olm: reading a message needs both
  layers broken.
- **New chats** pair through `0x08` / `0x09` (§4, §6.3, §6.4) and are protected from the first message.
- **Existing chats** upgrade in-band (`PQ§7`): the counter's capability flag (§7.1) tells the partner this
  build reads inner version 3; the next classical message carries an ML-KEM key (`OFFER`), the answer comes
  back as a protected message carrying the ciphertext; the inviter's offer wins a tie. From the partner's
  switch point on, classical messages are `Unprotected`; earlier ones still open within the windows.
- **Re-keys** (`PQ§8`): after 10 (inviter) / 12 (accepter) protected messages in an epoch the device offers
  the next epoch on every 4th message until answered; the answerer switches at once and repeats the
  ciphertext until the offerer writes back. At most five receiving epochs are kept (§8.2a).
- **Files** (§9): the `0x0A` container, same chunks.
- **Safety** (§5): number version 3, pictures version 4.
- **State** (§10.3): body version 2 with `pq`, migration of version 1.
- **API** (`PQ§16`, §13): `pq_status`, `invitation_is_protected`, `blob_is_protected`, `file_is_protected`;
  `mark_verified` takes the version on the screen; `CoreError::Unprotected`.
- **Sizes** (measured): invitation 1419 bytes, acceptance 1543, an ordinary protected text message about 248
  (B→A, `hello`), one carrying an offer or an answer about 1.4 kB, a protected file header 321 bytes (1441
  with a ciphertext). Re-keys add 18 to 56 kB to every 100 short messages, depending on how the two take
  turns (`PQ§8.1`).

---

## Appendix A — Test vectors

`documents/security/vectors/` holds 46 vectors (101 files) as `.hex` (bytes, 32 per line — `xxd -r -p name.hex | xxd`),
`.txt` (the `Fuzz/` form of wire blobs) and `.json` (inputs), plus `state_file.body.json` and
`state_file_pq.body.json`. They are
generated by `rust/fuzzy_crypto_core/src/vectors.rs` from fixed inputs through the production code paths
(randomness injected through the crate's `*_with` hooks) and **checked on every `cargo test`**: the test
`vectors::committed_vectors_match` fails if any byte of any vector differs from what the build produces, or
if a file the generator does not own appears in the directory. Regeneration after a deliberate format change
is `FUZZY_WRITE_VECTORS=1 cargo test --locked vectors::write_vectors`, which also asserts that a second
generation is byte-identical.

Every vector was also re-derived from this document's tables with an independent implementation (Python:
`argon2-cffi`, `pycryptodome`, `cryptography`/`pynacl`, `hashlib`) — first by the reviewers of the features
that introduced each layout, then again for this document. `vectors/README.md` lists each vector, its inputs
and the independent derivation it was checked against.

| Vector | Section | Bytes | Deterministic through |
|---|---|---|---|
| `invitation` | §6.3 | 203 | fixed A account (seeds `01`/`02`/`03`), real Ed25519 signature |
| `acceptance` | §6.4 | 178 | fixed B account (seeds `04`/`05`), placeholder pre-key body, real signature |
| `message` | §6.5 | 11 | placeholder Olm body |
| `inner_header_handshake` | §7.1 | 116 | A's and B's fixed identity keys |
| `inner_header_text` | §7.1 | 121 | same, body `hello`, counter 7 |
| `file_key_body` | §7.3 | 44 | key `42×32`, name `report.pdf` |
| `inner_header_file_key` | §7.1/7.3 | 160 | same, counter 8 |
| `argon2id_kek` | §11 | 32 | `pw`, salt `11×16` |
| `wrapped_master_key` | §6.8/10.2 | 103 | key `33×32`, `pw`, salt `11×16`, nonce `22×24`, AAD `master-key` |
| `wrapped_vault_key` | §6.8/10.6 | 103 | same, AAD `vault-key` |
| `store_key_wrap` | §6.9/10.2 | 78 | master key `33×32`, key `66×32`, nonce `44×24`, AAD `store-key-wrap` |
| `vault_key_wrap` | §6.9/10.6 | 78 | same, AAD `vault-key-wrap` |
| `recovery_lock` | §6.10/10.2 | 32 | the recovery key `00 01 … 12` ‖ check byte |
| `vault_key_recovery` | §6.10/10.6 | 110 | vault key `33×32` sealed to `recovery_lock`, ephemeral secret `55×32`, nonce `22×24`, AAD `vault-key-recovery` |
| `local_seal_chat` | §6.9/10.4 | 51 | history key `55×32`, chat id, row `01` ‖ `Fuzz/RlVaWgEDAd6tvu8`, `hello`, nonce `44×24` |
| `vault_item` | §6.9/10.6 | 50 | `item`, item id, version 3, nonce `44×24` |
| `vault_label` | §6.9/10.6 | 302 | the label `user` padded to 256 bytes, item id, version 3, nonce `44×24`, AAD `vault-label` |
| `password_sealed_text` | §6.7 | 76 | `pw`, salt `11×16`, nonce `22×24`, `hello` |
| `state_file` (+ `.body.json`) | §10.3 | 1662 | A's fixed account, freshly invited, history key `55×32`, nonce `44×24` |
| `file_header_password` | §6.6 | 55 | prefix `90..a2`, salt `a0..af` |
| `file_header_chat` | §6.6 | 36 | prefix `90..a2`, placeholder Olm body |
| `file_container_password` | §9 | 114 | one chunk, `pw`, salt `a0..af` |
| `file_container_fixed_key` | §9 | 65 628 | two chunks, key `42×32`, 64 KiB chunks |
| `safety_number` | §5.1 | 71 chars | keys `00..1f`, `ff..e0` |
| `safety_pictures` | §5.2 | 14 chars | keys `00..1f`, `ff..e0`, `r = 77×32` |
| `invitation_committed` | §6.3 | 235 | A's fixed account, `r = 77×32`, real Ed25519 signature |
| `inner_header_text_reveal` | §7.1 | 153 | `inner_header_text` with `r = 77×32` (inner version `0x02`) |
| `mlkem768_kat` | §18 | 2304 | ML-KEM-768 on seed `a1×64`, randomness `b2×32`: `ek ‖ ct ‖ ss` |
| `invitation_pq` | §6.3, `PQ§5.1` | 1419 | A's fixed account, KEM seed `a1×64`, `r = 77×32`, real signature |
| `acceptance_pq` | §6.4, `PQ§5.2` | 1266 | B's fixed account, real ciphertext (`b2×32`), placeholder pre-key body, real signature |
| `pq_transcript_pairing` | `PQ§4.3` | 64 | `th_1` over the two vectors above |
| `pq_transcript_rekey` | `PQ§4.3` | 2368 | re-key seed `c3×64`, randomness `d4×32`: `ek ‖ ct ‖ ss ‖ th_2` |
| `pq_epoch_secrets` | `PQ§4.4` | 192 | `rk`, `ck_AB`, `ck_BA` of epochs 1 and 2 |
| `pq_chain_steps` | `PQ§4.5` | 192 | three steps from `ck_AB` of epoch 1 |
| `inner_header_pq_text` / `_pq_reveal` / `_pq_offer` / `_pq_answer` | §7.1, `PQ§5.5` | 138 / 170 / 1326 / 170 | inner version `0x03`, flagged counter 7, body `hello` |
| `inner_header_classical_offer` | §7.1, `PQ§5.5` | 1310 | the epoch 1 offer of a classical message |
| `message_protected` | §6.5, `PQ§5.3` | 60 | epoch 1, `n` 0, nonce `e5×24`, placeholder Olm body, real AEAD |
| `message_protected_answer` | §6.5, `PQ§5.3` | 1148 | epoch 2 with the re-key ciphertext, real AEAD |
| `file_header_protected` | §9, `PQ§5.4` | 84 | prefix `90..a2`, epoch 1, `n` 1, nonce `e5×24`, placeholder Olm body |
| `safety_number_v3` | §5, `PQ§11.1` | 72 chars | keys `00..1f`, `ff..e0`, `bind = th_1` |
| `safety_pictures_v4` | §5, `PQ§11.2` | 15 chars | same, `r = 77×32` |
| `state_file_pq` (+ `.body.json`) | §10.3 | 6577 | version 2: A's fixed account, `0x08` invitation pending, KEM seed `a1×64`, `r = 77×32` |

The post-quantum vectors were re-derived independently from their `.json` inputs (Python `hashlib`,
`cryptography` for Ed25519, X25519 and HKDF-SHA-512, `pycryptodome` for XChaCha20-Poly1305, `kyber-py` as a
second ML-KEM-768 implementation): 19 of 19 matched. **NIST:** `vectors/nist_acvp_ml_kem_768/ml_kem_768.json`
is an excerpt of the NIST ACVP ML-KEM-768 vectors (vsId 42: keyGen tcId 26, 27; encapsulation 26, 27;
decapsulation 86 valid and 87 implicit rejection; encapsulation key check 139 valid and 136 invalid), never
regenerated; `vectors::mlkem768_matches_nist_acvp` checks the crate against it on every `cargo test`, and it
was also run with `LIBCRUX_DISABLE_SIMD128` and `LIBCRUX_DISABLE_SIMD256` set (the portable path).
`committed_vectors_match` skips that folder too.

**What the published app saved.** `vectors/published_1_1_7/` is not generated by this build: it holds what the crypto
core of the published Fuzzzy Ink 1.1.7 (vodozemac 0.10.0) wrote through its own API for two paired devices — their
master-password and store wraps, sealed state files (with a skipped message key on one side), one waiting message
each way, an unopened chat file, a kept file with its sealed key, a history row, and an invitation nobody answered.
The test `published_state` (`rust/fuzzy_crypto_core/src/published_state.rs`) unlocks those stores with the master
password, opens everything that was waiting and keeps chatting and sending files both ways, so a library update
that stops reading an older build's state fails `cargo test`. `committed_vectors_match` skips that one folder.

What cannot be pinned: vodozemac's outbound-session creation and message encryption draw randomness (base
key, ratchet key) with no injection point, so no vector contains a real Olm message body; the Olm message
format is vodozemac's own, audited, and outside this specification.

## Appendix B — Error codes

`CoreError` ([`error.rs#L11`](../../rust/fuzzy_crypto_core/src/error.rs#L11)), payload-free; the display text is what
a file job's terminal event carries.

| Variant | Text | Meaning |
|---|---|---|
| `UnsupportedFormat` | `unsupported format` | unknown magic or text encoding, a version below `0x01`; a blob of the wrong type for the call; storage-only type pasted; a message text or blob over the size limit (§6.5) — nothing was spent |
| `NewerVersion` | `newer version` | a version above `0x01`, or a type byte this build does not know: made by a newer app (§12) |
| `InvalidSignature` | `invalid signature` | an invitation/acceptance signature did not verify (or the key/signature bytes do not parse) |
| `InvitationAlreadyUsed` | `invitation already used` | §4.5 |
| `WrongChat` | `wrong chat` | the blob names another chat, or its identity keys are not this chat's peer/ours |
| `Replay` | `replay` | the message key was already consumed, or the counter was already seen |
| `TooOld` | `too old` | the counter fell out of the window, or Olm's gap limit was exceeded |
| `Corrupt` | `corrupt` | structurally invalid bytes, a failed authentication tag on a keyed blob, an unusable header parameter, or a dishonest inner header |
| `WrongPassword` | `wrong password` | the password does not open the store, the vault, a `0x05` blob or chunk 0 of a password-mode file (indistinguishable from tampering) |
| `StoreLocked` | `store locked` | the handle was closed or never opened |
| `UnknownChat` | `unknown chat` | no state for that chat id; or (safety number or pictures) no peer key yet |
| `Io` | `io` | a file-system failure (the OS text stays inside the crate); or a chat that already keeps as many unsaved results as it may (§10.3a) — nothing was spent |
| `Cancelled` | `cancelled` | a file job was cancelled (surfaces as `is_cancelled`, never as a message) |
| `Unprotected` | `unprotected` | a classical message, file or acceptance where only protected ones are accepted: a chat created protected, a classical message from the partner's switch point on, or a `0x02` acceptance answering a `0x08` invitation (`PQ§9.4`); a refused downgrade, never folded into `Corrupt` |
| `Internal` | `internal` | an invariant the core relies on did not hold, or a call the UI must not make (encrypt on an unconnected chat, re-accept, a second run of a ticket) |

## Appendix C — Constants index

| Constant | Value | Defined at |
|---|---|---|
| text prefix | `Fuzz/` | [`formats.rs#L15`](../../rust/fuzzy_crypto_core/src/formats.rs#L15) |
| magic | `FUZZ` | [`formats.rs#L17`](../../rust/fuzzy_crypto_core/src/formats.rs#L17) |
| envelope version | `0x01` | [`formats.rs#L19`](../../rust/fuzzy_crypto_core/src/formats.rs#L19) |
| envelope length | 6 | [`formats.rs#L21`](../../rust/fuzzy_crypto_core/src/formats.rs#L21) |
| signature length | 64 | [`formats.rs#L23`](../../rust/fuzzy_crypto_core/src/formats.rs#L23) |
| type bytes | `01 02 03 04 05 06 07 08 09 0A 10 11 20` | [`formats.rs#L37`](../../rust/fuzzy_crypto_core/src/formats.rs#L37) |
| key modes | chat `0x01`, password `0x02` | [`formats.rs#L482`](../../rust/fuzzy_crypto_core/src/formats.rs#L482) |
| chunk size written / accepted | 1 048 576 / 65 536..=16 777 216 | [`formats.rs#L25`](../../rust/fuzzy_crypto_core/src/formats.rs#L25) |
| wrapped-key ciphertext length | 48 | [`formats.rs#L31`](../../rust/fuzzy_crypto_core/src/formats.rs#L31) |
| Poly1305 tag length | 16 | [`formats.rs#L687`](../../rust/fuzzy_crypto_core/src/formats.rs#L687) |
| inner header version | `0x01`; `0x02` with the pictures reveal; `0x03` post-quantum | [`formats.rs#L602`](../../rust/fuzzy_crypto_core/src/formats.rs#L602) |
| direction bytes | A→B `0x00`, B→A `0x01` | [`formats.rs#L562`](../../rust/fuzzy_crypto_core/src/formats.rs#L562) |
| content types | `0x00 0x01 0x02` | [`formats.rs#L580`](../../rust/fuzzy_crypto_core/src/formats.rs#L580) |
| Argon2id parameters written | m 65 536 KiB, t 4, p 1 | [`store.rs#L32`](../../rust/fuzzy_crypto_core/src/store.rs#L32) |
| Argon2id caps read | m ≤ 262 144 KiB, t ≤ 16 | [`store.rs#L41`](../../rust/fuzzy_crypto_core/src/store.rs#L41) |
| AAD `master-key` / `master-key-recovery` (0x10) | | [`master.rs#L31`](../../rust/fuzzy_crypto_core/src/master.rs#L31) |
| AAD `store-key-wrap` / `vault-key-wrap` (0x20) | | [`master.rs#L35`](../../rust/fuzzy_crypto_core/src/master.rs#L35) |
| recovery key | 19 random bytes + 1 check byte, 32 base32 characters in groups of 4, check domain `fuzzy-recovery-check-v1` | [`master.rs#L46`](../../rust/fuzzy_crypto_core/src/master.rs#L46) |
| AAD `recovery-lock` (0x20 under the store key) | | [`master.rs#L39`](../../rust/fuzzy_crypto_core/src/master.rs#L39) |
| recovery lock / box KDF domains | `fuzzy-recovery-lock-v1` / `fuzzy-recovery-box-v1` (X9.63, SHA-256) | [`master.rs#L41`](../../rust/fuzzy_crypto_core/src/master.rs#L41) |
| AAD `vault-key-recovery` (0x11) | | [`vault.rs#L25`](../../rust/fuzzy_crypto_core/src/vault.rs#L25) |
| recovery box length | 110 | [`formats.rs#L405`](../../rust/fuzzy_crypto_core/src/formats.rs#L405) |
| AAD `chat-state` ‖ chat id | | [`store.rs#L46`](../../rust/fuzzy_crypto_core/src/store.rs#L46) |
| AAD `local-seal` ‖ chat id ‖ row | | [`store.rs#L47`](../../rust/fuzzy_crypto_core/src/store.rs#L47) |
| AAD `app-setting` ‖ name (≤ 64 bytes) | | [`store.rs#L48`](../../rust/fuzzy_crypto_core/src/store.rs#L48) |
| AAD `kept-file-key` ‖ chat id | | [`store.rs#L683`](../../rust/fuzzy_crypto_core/src/store.rs#L683) |
| AAD `vault-key` (0x10) / `vault-item` ‖ u32 BE version ‖ item id | | [`vault.rs#L23`](../../rust/fuzzy_crypto_core/src/vault.rs#L23) |
| `0x05` AAD length | 31 | [`passwords.rs#L18`](../../rust/fuzzy_crypto_core/src/passwords.rs#L18) |
| store directory | `fuzzy_crypto_store` | [`store.rs#L30`](../../rust/fuzzy_crypto_core/src/store.rs#L30) |
| state file extensions | `.state`, `.state.tmp` | [`store.rs#L51`](../../rust/fuzzy_crypto_core/src/store.rs#L51) |
| kept results per chat | 32 items, 8 388 608 bytes of `row` + `seal` + `name`, 3 145 728 bytes in one item; receipt 8 random bytes as 16 hex characters | [`state.rs` `MAX_PENDING_ITEMS`](../../rust/fuzzy_crypto_core/src/state.rs) |
| message text / message blob, largest | 1 048 576 UTF-8 bytes / 1 064 960 bytes decoded | [`messages.rs` `MAX_TEXT_LEN`](../../rust/fuzzy_crypto_core/src/messages.rs) |
| damaged-file keys per chat | 4, each for 64 further kept results and 604 800 s from the first proof of damage; header fingerprint domain `FUZZZYINK_FILE_HEADER_V1` | [`state.rs` `MAX_DAMAGED_FILES`](../../rust/fuzzy_crypto_core/src/state.rs), [`files.rs` `header_fingerprint`](../../rust/fuzzy_crypto_core/src/files.rs) |
| AAD `store-key-quick-unlock` / `vault-key-quick-unlock` ‖ `0x00` ‖ SHA-256(vault key wrapping) (0x10) | | [`api/quick_unlock.rs`](../../rust/fuzzy_crypto_core/src/api/quick_unlock.rs) |
| state body version | 2 (1 read and migrated) | [`state.rs#L20`](../../rust/fuzzy_crypto_core/src/state.rs#L20) |
| counter window | 64 | [`counters.rs#L22`](../../rust/fuzzy_crypto_core/src/counters.rs#L22) |
| safety-number version / domain / groups / bytes / modulus | 1 / `FUZZZYINK_SAFETY_NUMBER_V1` / 12 / 5 / 100 000 | [`safety.rs#L35`](../../rust/fuzzy_crypto_core/src/safety.rs#L35) |
| safety-pictures version / digest domain / commit domain / pictures | 2 / `FUZZZYINK_SAFETY_PICTURES_V2` / `FUZZZYINK_PICTURES_COMMIT_V2` (SHA-256 over chat id, A's key and `r`) / 4 of 256 | [`safety.rs#L49`](../../rust/fuzzy_crypto_core/src/safety.rs#L49) |
| committed invitation type / length | `0x06` / 235 | [`formats.rs#L39`](../../rust/fuzzy_crypto_core/src/formats.rs#L39) |
| original name limit (after cleaning) | 120 bytes, extension kept up to 16 | [`files.rs#L277`](../../rust/fuzzy_crypto_core/src/files.rs#L277) |
| longest header read | 66 687 (the `0x0A` header with a ciphertext) | [`files.rs#L57`](../../rust/fuzzy_crypto_core/src/files.rs#L57) |
| pause poll | 50 ms | [`files.rs#L50`](../../rust/fuzzy_crypto_core/src/files.rs#L50) |
| Olm skipped keys / gap / chains | 40 / 2000 / 5 | `vodozemac-0.11.2/src/olm/session/receiver_chain.rs` lines 50, 31; `session/mod.rs` line 55 |
| ML-KEM-768 sizes: encapsulation key / ciphertext / seed / shared secret | 1184 / 1088 / 64 / 32 | [`formats.rs#L55`](../../rust/fuzzy_crypto_core/src/formats.rs#L55), [`pq.rs#L22`](../../rust/fuzzy_crypto_core/src/pq.rs#L22) |
| post-quantum type bytes | protected message `0x07`, invitation `0x08`, acceptance `0x09`, protected file `0x0A` | [`formats.rs#L43`](../../rust/fuzzy_crypto_core/src/formats.rs#L43) |
| inner version 3 flags | `REVEAL 0x01`, `SLOT 0x02`, `OFFER 0x04`, `ANSWER 0x08` | [`formats.rs#L848`](../../rust/fuzzy_crypto_core/src/formats.rs#L848) |
| capability flag / `seq` mask | `1 << 62` / `(1 << 62) − 1` | [`formats.rs#L850`](../../rust/fuzzy_crypto_core/src/formats.rs#L850) |
| outer window / sub-chain length / sub-chain jump / receiving epochs | 64 / 1024 / 1024 / 5 | [`pq.rs#L28`](../../rust/fuzzy_crypto_core/src/pq.rs#L28) |
| re-key thresholds inviter / accepter, offer resend | 10 / 12, every 4th message | [`pq.rs#L34`](../../rust/fuzzy_crypto_core/src/pq.rs#L34) |
| outer nonce | 24 random bytes per message | [`formats.rs#L59`](../../rust/fuzzy_crypto_core/src/formats.rs#L59) |
| post-quantum domains | `FUZZZYINK_PQ_PAIRING_V1`, `FUZZZYINK_PQ_REKEY_V1`, `FUZZZYINK_PQ_EPOCH_V1`, `FUZZZYINK_PQ_STEP_V1` | [`pq.rs#L40`](../../rust/fuzzy_crypto_core/src/pq.rs#L40) |
| safety number version 3 / pictures version 4 domains | `FUZZZYINK_SAFETY_NUMBER_V3` / `FUZZZYINK_SAFETY_PICTURES_V4`, `FUZZZYINK_PICTURES_COMMIT_V4` | [`safety.rs#L61`](../../rust/fuzzy_crypto_core/src/safety.rs#L61) |
