# Fuzzzy Ink: the post-quantum layer, specification version 1

**Status:** normative design for the builder. It extends `PROTOCOL.md` (format version 1) and changes none of
its existing layouts. Where this document and `PROTOCOL.md` disagree about something that exists today, the
code is the truth (§20 lists what was found). Section numbers written `P§n` point into `PROTOCOL.md`.

**Audience:** the builder (who must implement this without making a design choice) and a cryptographer (who
must be able to audit it without knowing the app). §19 is written for a reader who has never seen the app.

**Base:** worktree branch `feat/ink-post-quantum`, published 1.1.7 plus the library update in progress
(vodozemac 0.11.2, sha2 0.11.3, zeroize 1.9.2; Olm bytes unchanged).

---

## 0. The design in one page

Fuzzzy Ink is an offline messenger: two people pair once with two pasted text blobs, then exchange messages
as text blobs they carry over any channel by hand. Today every message is one Olm message (X25519 double
ratchet). A recording of the blobs can be opened by anyone who later breaks X25519.

The post-quantum layer wraps each Olm message in a second, outer encryption whose keys come only from
ML-KEM-768 shared secrets:

```
protected message  =  AEAD( outer key from the ML-KEM chain ,  the unchanged Olm message )
```

- **Olm stays untouched inside.** Nothing of Olm's keys enters the outer keys and nothing of the outer keys
  enters Olm. Reading a message needs both layers broken (§4.7).
- **New chats** carry the ML-KEM public key in a new invitation type `0x08` and the ciphertext in a new
  acceptance type `0x09`, so the first message is already protected (§6).
- **Existing chats** upgrade by themselves inside ordinary messages: a new app marks its messages with a flag
  an old app accepts unchanged (§7.1); once a device sees that flag it sends the ML-KEM public key inside its
  next message, and the partner's next message is already protected (§7.2).
- **After the upgrade** a device sends only protected messages and refuses classical ones from the partner's
  switch point on, with a new error `Unprotected` (§7.4).
- **Re-key:** about every 50 messages a fresh ML-KEM exchange replaces the outer keys (§8). Between re-keys a
  hash chain gives one key per message, deleted after use (§4.5).
- **Safety check:** new safety versions 3 (number) and 4 (pictures) also commit to the ML-KEM material, so a
  future attacker who can forge Ed25519 at pairing time is still caught by the out-of-band check (§11). No
  post-quantum signature is added, with the reason in §11.4.

New wire type bytes: `0x07` protected message, `0x08` invitation, `0x09` acceptance, `0x0A` protected file
container. New inner header version `0x03`. New state body version `2`. No envelope version bump (P§12:
adding a type byte is not a bump; an old build answers `NewerVersion`).

---

## 1. Owner decisions this design sits inside

1. Hybrid on top of Olm; a record-now-decrypt-later attacker who later breaks X25519 and Ed25519 learns
   nothing of a protected message; if ML-KEM is broken and X25519 is not, Olm's protection is intact.
2. Every existing blob type, layout and vector keeps working byte for byte.
3. New chats are protected from the first message; existing chats upgrade in-band without pairing again;
   after the upgrade unprotected messages are refused; earlier messages stay classical and the app says so.
4. A partner on an old app: send classical, show "not quantum-protected yet", never block. New invitations
   are always post-quantum (an old app shows "Needs a newer Fuzzzy Ink"). A new app accepting an old
   invitation pairs classically and upgrades later.
5. Periodic re-key, per-message outer keys deleted after use, out-of-order window consistent with P§8.
6. Offline only, all cryptography in `rust/fuzzy_crypto_core`, pinned crates, no hand-written primitive.

---

## 2. Primitives and crates

| Use | Primitive | Crate and pin |
|---|---|---|
| Key encapsulation | **ML-KEM-768**, FIPS 203 (final, August 2024) | `libcrux-ml-kem = { version = "=0.0.13", default-features = false, features = ["mlkem768"] }` |
| Key derivation | **HKDF-SHA-512**, RFC 5869 | `hkdf = "=0.13.0"` with the crate's `sha2` 0.11 (already in `Cargo.lock` through vodozemac 0.11.2: no new package) |
| Outer encryption | XChaCha20-Poly1305 (the crate's existing AEAD) | `chacha20poly1305 =0.11.0`, unchanged |
| Hashes | SHA-512 (transcripts, safety versions 3 and 4), SHA-256 (pictures commitment, ciphertext hash) | `sha2`, unchanged |
| Randomness | OS CSPRNG | `getrandom` through `store::random_array`, unchanged |

**Why ML-KEM-768.** NIST security category 3, the parameter set Signal (PQXDH, the sparse post-quantum
ratchet), iMessage PQ3 and TLS hybrids use. ML-KEM-512 would save 384 + 320 bytes per exchange but sits at
category 1 with the thinnest margin; ML-KEM-1024 adds 384 + 480 bytes to blobs people paste by hand for no
attack it is known to stop. Sizes: encapsulation key 1184 bytes, ciphertext 1088, shared secret 32,
key-generation seed 64 (`d ‖ z`), encapsulation randomness 32.

**Why `libcrux-ml-kem` and not RustCrypto `ml-kem`.** Checked locally on 2026-12-21 with `cargo info`:

| | `libcrux-ml-kem` 0.0.13 | `ml-kem` 0.3.8 (RustCrypto) |
|---|---|---|
| Assurance | formally verified with hax and F\* (panic freedom, functional correctness against the FIPS 203 specification, secret independence of the portable code); the implementation libsignal ships | its README: "has never been independently audited" |
| Deterministic API | `generate_key_pair([u8; 64])`, `encapsulate(&pk, [u8; 32])` take the randomness as arguments, so vectors need no extra feature and the crate's own CSPRNG stays the only source | deterministic encapsulation only behind the `hazmat` feature |
| Key check | `mlkem768::validate_public_key(&pk) -> bool` (the FIPS 203 §7.2 modulus check) | `EncapsulationKey::new` |
| Wiping | private keys wiped on drop; intermediate values wiped; seeds passed by value wiped by the callee | `zeroize` feature |
| Rust | 1.88 (crate uses 1.98.1) | 1.89 |
| Licence | Apache-2.0 | Apache-2.0 OR MIT |

Features: `default-features = false` drops `std`, `rand`, the 512 and 1024 parameter sets; `mlkem768` only.
Not enabled: `kyber` (the unverified round-3 variant), `incremental`, `pqcp`, `codec`, `rand`. The build
script enables the NEON code on aarch64 and the AVX2 code on x86_64 behind a runtime CPU check; no
environment variable is set by this project.

**Advisories.** The local RustSec database (last commit 2026-12-20) holds no advisory for `libcrux-ml-kem`
or for `ml-kem`. It holds advisories for crates `libcrux-ml-kem` depends on, all patched below the versions
0.0.13 pins exactly: `libcrux-sha3` =0.0.13 (RUSTSEC-2026-0074, -0207, -0208 fixed in 0.0.10),
`libcrux-intrinsics` =0.0.11 (RUSTSEC-2025-0133, wrong results on aarch64, fixed in 0.0.4),
`libcrux-secrets` =0.0.9 (RUSTSEC-2026-0212, constant-time select on aarch64, fixed in 0.0.6). Two of the
three were aarch64 bugs, which is the phone and Mac platform: the builder MUST run `cargo audit` on the
lock file after adding the crate, and MUST run the FIPS 203 known-answer tests of §18.1 on an aarch64 and an
x86_64 target before release. This check was made against the advisory files, not by `cargo audit` on a lock
containing the crate (the spec task may not edit `Cargo.toml`).

**Constant time and rejection.** Decapsulation uses FIPS 203 implicit rejection: a ciphertext that does not
decapsulate yields a pseudo-random secret, never an error. This layer therefore never branches on a
decapsulation result; a wrong ciphertext surfaces only as an AEAD tag failure (`Corrupt`). An encapsulation
key received from a peer is checked with `validate_public_key` before use (`Corrupt` if it fails). A
ciphertext is checked for length only, which is all FIPS 203 §7.3 asks.

**Fallback if `libcrux-ml-kem` cannot be built for a shipping target:** `ml-kem = { version = "=0.3.8",
default-features = false, features = ["zeroize"] }` with `DecapsulationKey::from_seed`. Same bytes on the
wire (both implement FIPS 203); the choice is invisible to the protocol. Taking the fallback is an owner
decision, not a builder decision.

**New module.** All of this lives in a new file `src/pq.rs` (key schedule, chains, epoch state) plus
additions to `formats.rs`, `pairing.rs`, `messages.rs`, `files.rs`, `safety.rs`, `state.rs`. Nothing in
Dart.

---

## 3. Terms and constants

| Name | Value | Meaning |
|---|---|---|
| `KEM_EK_LEN` / `KEM_CT_LEN` / `KEM_SEED_LEN` / `KEM_SS_LEN` | 1184 / 1088 / 64 / 32 | ML-KEM-768 sizes |
| type bytes | `0x07`, `0x08`, `0x09`, `0x0A` | protected message, invitation, acceptance, protected file container |
| `INNER_VERSION_PQ` | `0x03` | inner header with flags (§5.5) |
| `COUNTER_CAP_FLAG` | `1 << 62` | set in the inner `counter` field by every post-quantum build (§7.1) |
| `COUNTER_SEQ_MASK` | `(1 << 62) − 1` | the real per-direction counter, called `seq` |
| `STATE_FORMAT_VERSION` | `2` | state body written by a post-quantum build (§12) |
| `PQ_WINDOW` | 64 | outer indexes kept behind the newest one, equal to the counter window of P§8.2 |
| `PQ_MAX_GAP` | 2000 | largest forward jump of an outer index, equal to Olm's `MAX_MESSAGE_GAP` |
| `PQ_MAX_RECV_EPOCHS` | 5 | receiving epochs kept per chat, equal to Olm's `MAX_RECEIVING_CHAINS` |
| `PQ_REKEY_AFTER_INVITER` / `PQ_REKEY_AFTER_ACCEPTER` | 50 / 60 | messages in an epoch before this device offers a re-key (§8.1) |
| `PQ_OFFER_RESEND` | 4 | a re-key offer rides on every 4th message until answered (§8.2) |
| domain strings | `FUZZZYINK_PQ_PAIRING_V1`, `FUZZZYINK_PQ_REKEY_V1`, `FUZZZYINK_PQ_EPOCH_V1`, `FUZZZYINK_PQ_STEP_V1`, `FUZZZYINK_SAFETY_NUMBER_V3`, `FUZZZYINK_SAFETY_PICTURES_V4`, `FUZZZYINK_PICTURES_COMMIT_V4` | ASCII, no terminator; a `0x00` byte follows where the formulas show one |

- **A** is the inviter, **B** the accepter, as in P§2. Direction byte `0x00` = A→B, `0x01` = B→A.
- An **epoch** is one set of outer keys, numbered from 1. Epoch 0 means "no outer layer" (a classical chat).
- An **offer** is an ML-KEM encapsulation key sent to the partner; an **answer** is the ciphertext made
  against it. The device that sent the offer is the **offerer**, the other the **answerer**.
- A chat is **born protected** when it was paired through `0x08`/`0x09`; it is **upgraded** when it was
  paired classically and later installed epoch 1 in-band.
- Conventions of P§0 apply: big-endian integers, `‖` concatenation, half-open offsets, "AEAD" is
  XChaCha20-Poly1305 with the 16-byte tag appended.

---

## 4. Key schedule

### 4.1 The KEM calls

```
kem_keygen(seed[64])        -> (ek[1184], dk)       libcrux_ml_kem::mlkem768::generate_key_pair(seed)
kem_encaps(ek[1184], m[32]) -> (ct[1088], ss[32])   mlkem768::encapsulate(&ek, m)       after validate_public_key(&ek)
kem_decaps(dk, ct[1088])    -> ss[32]               mlkem768::decapsulate(&dk, &ct)
```

`seed` and `m` are fresh `store::random_array()` outputs. The state stores the 64-byte **seed**, never the
2400-byte expanded key: `dk` is rebuilt from the seed for the one call that needs it and dropped (wiped by
the crate). `ss` lives in a `Zeroizing` buffer for the length of one derivation.

### 4.2 The KDF

One function for every derivation:

```
KDF(salt, ikm, info, L) = HKDF-SHA-512(salt, ikm, info) truncated to L bytes     (RFC 5869, extract then expand)
```

`Hkdf::<Sha512>::new(Some(salt), ikm).expand(info, &mut okm)`. Where a formula writes `salt = none` the call
passes `None` (RFC 5869: 64 zero bytes). SHA-512 is already the crate's transcript hash; 256-bit outputs keep
a 128-bit margin against Grover search.

### 4.3 Transcript hashes

Every epoch's keys are bound to a 64-byte transcript hash `th_e`.

**Pairing (epoch 1 of a chat born protected):**

```
I    = the 0x08 invitation, bytes 0 .. len−64      (everything the inviter signed, §5.1)
R    = the 0x09 acceptance, bytes 0 .. len−64      (everything the accepter signed, §5.2)
th_1 = SHA-512( "FUZZZYINK_PQ_PAIRING_V1" ‖ 0x00 ‖ u32(len I) ‖ I ‖ u32(len R) ‖ R )
```

`I` and `R` contain, in fixed positions: both type bytes, the chat id, A's Curve25519 identity key, A's
Ed25519 key, A's one-time key, the encapsulation key, the pictures commitment, B's Curve25519 and Ed25519
keys, the ciphertext and B's Olm pre-key message. The roles are fixed by position and the epoch by the
domain string. Both devices hold both byte strings at pairing time: A keeps its invitation
(`last_invitation`) and is handed the acceptance; B is handed the invitation and builds the acceptance.

**Upgrade and re-key (every other epoch):**

```
th_e = SHA-512( "FUZZZYINK_PQ_REKEY_V1" ‖ 0x00
                ‖ chat_id_len (1) ‖ chat_id
                ‖ A_ed25519 (32) ‖ A_curve25519 (32) ‖ B_ed25519 (32) ‖ B_curve25519 (32)
                ‖ offerer (1: 0x00 when A made the offer, 0x01 when B did)
                ‖ epoch (u32)
                ‖ th_{e−1} (64; 64 zero bytes when e = 1, the first epoch of an upgraded chat)
                ‖ kem_ek (1184) ‖ kem_ct (1088) )
```

A device reads its own Curve25519 key from its Olm account (`account.curve25519_key()`), the partner's from
`peer_curve25519`.

### 4.4 Epoch secrets

```
ms_e = KDF( salt = rk_{e−1}  (32 zero bytes when no epoch exists yet),
            ikm  = ss_e,
            info = "FUZZZYINK_PQ_EPOCH_V1" ‖ 0x00 ‖ th_e,
            L    = 96 )
rk_e      = ms_e[ 0..32]      root key: kept only as the salt of the next epoch
ck_e^AB,0 = ms_e[32..64]      first chain key, direction A→B
ck_e^BA,0 = ms_e[64..96]      first chain key, direction B→A
```

`ms_e` and `ss_e` are wiped at once. `rk_e` is a sibling of the chain keys, not their parent: a copy of the
state taken in the middle of an epoch holds `rk_e` and the *current* chain keys and cannot recompute an
earlier chain key or message key of that epoch.

### 4.5 Per-message keys

For one direction of one epoch, with the chain key `ck_n` standing at index `n`:

```
out      = KDF( salt = none, ikm = ck_n, info = "FUZZZYINK_PQ_STEP_V1", L = 88 )
ck_{n+1} = out[ 0..32]
mk_n     = out[32..64]      AEAD key of message n
nonce_n  = out[64..88]      AEAD nonce of message n
```

`ck_n` is overwritten by `ck_{n+1}`; `mk_n` and `nonce_n` are used for exactly one AEAD call and wiped. The
index `n` is a `u32` starting at 0 in every epoch and direction; a sender whose `n` would pass `u32::MAX` is
`Internal`.

### 4.6 The outer AEAD

```
sealed = AEAD( key = mk_n, nonce = nonce_n, aad = AAD, plaintext = olm_type (1) ‖ olm_body )
```

`olm_type ‖ olm_body` is exactly the payload of a classical `0x03` message (P§6.5). `AAD` is every byte of
the blob or container header from offset 0 through the end of the **slot header** (`flags ‖ epoch ‖ n ‖
[kem_ct]`): §5.3 for a message, §5.4 for a file. The type byte is inside the AAD, so a protected message
cannot be re-labelled as a file key or the reverse. Each `(mk_n, nonce_n)` pair seals one plaintext.

### 4.7 Why this is a true hybrid

Write a protected message as `C = AEAD_out(K_out, Olm(K_olm, m))`.

1. **`K_out` depends on ML-KEM only.** Its inputs are ML-KEM shared secrets, earlier root keys (which are
   themselves outputs of this schedule) and public transcript bytes. No Olm secret is an input; vodozemac
   exposes none and this layer asks for none.
2. **Nothing of `K_out` is ever inside an Olm plaintext or on the wire.** The inner header carries only
   public values of the outer layer: epoch, index, encapsulation keys, a ciphertext hash.
3. **X25519 and Ed25519 broken later, ML-KEM sound.** The recorder holds `C`. Without `K_out` the AEAD hides
   the Olm ciphertext, including Olm's ratchet keys, so there is nothing for the broken key agreement to be
   applied to. Recovering `K_out` needs an ML-KEM shared secret of that chat or a root key, which are only
   ever inside devices.
4. **ML-KEM broken, X25519 sound.** The attacker computes `K_out`, removes the outer layer and holds
   `Olm(K_olm, m)`: exactly today's classical blob. The outer layer is a keyed function of the Olm
   *ciphertext* alone, so removing it reveals nothing about `K_olm` or `m`. Olm's forward secrecy, replay
   rules and inner header checks are unchanged code and still apply.
5. **Integrity needs both.** A message is accepted only when the outer tag verifies, Olm's MAC verifies, and
   the Olm-authenticated inner header names the same epoch and index as the outer header (§9.2 check 8). An
   attacker who broke one layer cannot move, re-wrap or forge a message under the other.
6. **The key exchange is authenticated by both layers.** A re-key offer travels inside the Olm plaintext,
   inside the outer AEAD. An answer's ciphertext travels in the clear but its SHA-256 is inside the Olm
   plaintext of the same message (§5.5 `ANSWER`), and the keys derived from it must open that message. So an
   attacker who broke only ML-KEM cannot substitute a ciphertext and desynchronise the chat, and one who
   broke only Olm cannot inject an offer.
7. **Binding.** `th_e` covers both Ed25519 keys, both Curve25519 keys, the chat id, the encapsulation key,
   the ciphertext, the offerer's role, the epoch number and the previous transcript, and it is in the HKDF
   `info`. Keys agreed in one chat, role or epoch never equal keys of another, and an ML-KEM ciphertext
   re-encapsulated to another key cannot yield the same epoch keys (this covers the known binding gaps of
   KEMs used without their public key in the KDF).
8. **Continuity.** `rk_{e−1}` is the HKDF salt of `ms_e`. Under the usual dual-PRF assumption on HMAC, `ms_e`
   is secret if *either* `rk_{e−1}` or `ss_e` is. An active attacker who was not already inside the outer
   layer cannot complete a re-key; a passive attacker who copied the state loses access at the next re-key.

This is a cascade of two independently keyed layers plus a transcript binding, not a KDF combiner over two
shared secrets. A combiner would need a secret out of vodozemac, which it does not expose, and would make
the outer layer depend on Olm.

### 4.8 Deletion

| Secret | Deleted |
|---|---|
| `ss_e`, `ms_e`, the expanded decapsulation key | at the end of the call that used them |
| the offer's 64-byte seed | when the answer installs the epoch, or when the offer loses the tie-break (§8.3) |
| the inviter's pairing seed | when `complete_handshake` succeeds, or the invitation is regenerated, or the chat is deleted |
| `mk_n`, `nonce_n` | after the one AEAD call; a skipped key when it is used or leaves the window (§10) |
| a sending chain key | when the next epoch is installed |
| a receiving chain and its skipped keys | by the overlap rule of §8.5 |
| `rk_e` | replaced by `rk_{e+1}` |

Every deletion is part of the same atomic state write as the event that causes it (P§10.3,
save-before-return).

---

## 5. Wire formats

`P§6.1` (text envelope) and `P§6.2` (outer envelope) are unchanged. Type byte table after this change:
`01 02 03 04 05 06` as today, `07 08 09 0A` below, `10 11 20` storage only. `0x07`, `0x08`, `0x09` travel as
`Fuzz/` text; `0x0A` is a file, never text.

### 5.1 Invitation `0x08`

Vector: `invitation_pq`. Offsets assume the 36-byte chat id.

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 08` |
| 6 | 1 | `chat_id_len` | 1..=255 |
| 7..43 | 36 | `chat_id` | as P§6.3 |
| 43..75 | 32 | `a_curve25519` | A's Curve25519 identity key |
| 75..107 | 32 | `a_ed25519` | A's Ed25519 key, the signing key of this blob |
| 107..139 | 32 | `a_one_time_key` | the published one-time key |
| 139..1323 | 1184 | `kem_ek` | A's ML-KEM-768 encapsulation key; must pass `validate_public_key`, else `Corrupt` |
| 1323..1355 | 32 | `pictures_commit` | commitment version 4 (§11.2) |
| 1355..1419 | 64 | `sig` | Ed25519(`a_ed25519`) over bytes `0..1355` |

1419 bytes; 1892 base64url characters after `Fuzz/`; 1926 characters as an `https://ink.fuzzzycore.com/invite#…`
link. Trailing bytes are `Corrupt`. The type byte is inside the signed range, so `0x08` is its own signing
domain (as `0x06` is, P§6.3): removing the key and relabelling the blob breaks the signature.

### 5.2 Acceptance `0x09`

Vector: `acceptance_pq` (placeholder pre-key body as in the `acceptance` vector, real ciphertext, real
signature).

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 09` |
| 6 | 1 | `chat_id_len` | 1..=255 |
| 7..43 | 36 | `chat_id` | |
| 43..75 | 32 | `b_curve25519` | |
| 75..107 | 32 | `b_ed25519` | the signing key of this blob |
| 107..1195 | 1088 | `kem_ct` | ML-KEM-768 ciphertext against the invitation's `kem_ek` |
| 1195..1197 | 2 | `prekey_len` | `u16`, 1..=65535 |
| 1197..1197+n | n | `prekey_msg` | vodozemac `PreKeyMessage::to_bytes()`; its plaintext is the unchanged handshake inner header (version `0x01`, counter 0, 116 bytes), so `n = 282` |
| 1197+n.. | 64 | `sig` | Ed25519(`b_ed25519`) over every byte before it |

1543 bytes with `n = 282`; 2058 base64url characters; 2092 as an `/accept#` link.

### 5.3 Protected message `0x07`

Vectors: `message_protected`, `message_protected_answer`.

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 07` |
| 6 | 1 | `flags` | bit 0 `KEM_CT` = a ciphertext follows the index; bits 1..7 must be 0, else `Corrupt` |
| 7..11 | 4 | `epoch` | `u32`, ≥ 1; 0 is `Corrupt` |
| 11..15 | 4 | `n` | `u32`, the index of this message in its epoch and direction |
| 15..1103 | 1088 | `kem_ct` | only when `KEM_CT` is set: the answer that created `epoch` (§8.2) |
| h.. | ≥ 18 | `sealed` | §4.6; `h = 15`, or `1103` with a ciphertext. AAD = bytes `0..h` |

Bytes 6 up to `h` are the **slot header**. Fewer than 18 bytes of `sealed` (one type byte, one body byte, the
tag) is `Corrupt`. In the clear: the epoch number, the index, and whether a ciphertext is attached. Not in
the clear any more: Olm's ratchet key and chain index, which a classical `0x03` shows (§19.3).

### 5.4 Protected file container `0x0A`

Vector: `file_header_protected`. The chunks, their nonces, the `.part` rule and the jobs are P§9 unchanged;
only the header differs.

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0..6 | 6 | envelope | `FUZZ 01 0A` |
| 6..10 | 4 | `chunk_size` | as P§6.6 |
| 10..29 | 19 | `nonce_prefix` | random per file |
| 29 | 1 | `flags` | as §5.3 |
| 30..34 | 4 | `epoch` | as §5.3 |
| 34..38 | 4 | `n` | as §5.3 |
| 38..1126 | 1088 | `kem_ct` | only when `KEM_CT` is set |
| h..h+2 | 2 | `sealed_len` | `u16`, 18..=65535; `h = 38` or `1126` |
| h+2.. | `sealed_len` | `sealed` | §4.6 with AAD = bytes `0..h`; its plaintext is the Olm message whose inner header has content type `0x02` and the file-key body of P§7.3 |

`header_len = h + 2 + sealed_len`. The longest header read becomes 66 663 bytes (`1126 + 2 + 65 535`). The
chunk AAD stays "the exact header bytes as they appear in the file ‖ chunk index" (P§9.1), now over this
header, so the file key is bound to this container exactly as before. There is no `key_mode` byte: the type
byte says it. Password-mode files stay `0x04` with `key_mode 0x02`.

### 5.5 Inner header version `0x03`

The Olm plaintext of every protected message, and of a classical message that carries an upgrade offer.
Vectors: `inner_header_pq_text`, `inner_header_pq_reveal`, `inner_header_pq_offer`,
`inner_header_pq_answer`, `inner_header_classical_offer`.

| Offset | Size | Field | Rule |
|---|---|---|---|
| 0 | 1 | `inner_version` | `0x03` |
| 1..112 | 111 | as version 1 | `chat_id_len`, `chat_id`, `sender_ed25519`, `recipient_ed25519`, `direction`, `counter`, `content_type` (P§7.1); `content_type` `0x00` (handshake) is `Corrupt` in version 3 |
| 112 | 1 | `flags` | bit 0 `REVEAL`, bit 1 `SLOT`, bit 2 `OFFER`, bit 3 `ANSWER`; bits 4..7 must be 0 |
| | 32 | `pictures_secret` | iff `REVEAL`; same rule as inner version 2 (P§5.2, P§7.2 step 9a) |
| | 4 | `pq_epoch` | iff `SLOT`: must equal the outer `epoch` |
| | 4 | `pq_n` | iff `SLOT`: must equal the outer `n` |
| | 8 | `pq_since` | iff `SLOT`: the sender's `seq` of its first protected message in this chat (§7.4) |
| | 32 | `answer_ct_hash` | iff `ANSWER`: `SHA-256(kem_ct)` of the outer slot header |
| | 4 | `offer_epoch` | iff `OFFER`: the epoch this offer would create |
| | 1184 | `offer_ek` | iff `OFFER`: must pass `validate_public_key` |
| | 4 | `body_len` | `u32` |
| | | `body` | per content type |

The optional fields appear in exactly this order. Rules, each `Corrupt` when broken:

- `counter` must have `COUNTER_CAP_FLAG` set and bit 63 clear (§7.1).
- Inside a protected blob (`0x07`, `0x0A`): `SLOT` must be set; `ANSWER` must be set exactly when the outer
  `KEM_CT` flag is set.
- Inside a classical blob (`0x03`, `0x04` chat mode): `SLOT` and `ANSWER` must be clear, `OFFER` must be set
  and `offer_epoch` must be 1. A classical message with nothing to offer uses inner version 1 or 2 as today.
- Trailing bytes are `Corrupt`.

With a 36-byte chat id a protected text header without reveal or offer is 133 bytes before the body
(version 1: 116). The codec refuses an unknown inner version as `UnsupportedFormat`, remapped to `Corrupt`
by every caller, as today.

### 5.6 What an old build does with each new thing

Read from the 1.1.7 code, not assumed:

| New thing | Old build | Why |
|---|---|---|
| type `0x07`, `0x08`, `0x09`, `0x0A` | `NewerVersion`, "Needs a newer Fuzzzy Ink" | `BlobKind::from_byte` maps every unknown type to `NewerVersion` |
| inner version `0x03` | `Corrupt` | `InnerHeader::decode`, remapped by the callers |
| a new content type | `Corrupt` | `ContentType::from_byte` |
| a counter with bit 62 set | **accepted** | `counters::accept` takes any counter above the highest seen |

The first three rows mean an old build has no field in which it tolerates something new, so an upgrade offer
cannot be sent blind: it would make the partner's old app refuse the user's message. The last row is the one
thing an old build accepts, and it is Olm-authenticated. §7.1 builds on it.

---

## 6. New chats

```
A: create_invitation(chat_id)                         B: accept_invitation(chat_id, invitation 0x08)
   Olm account + one one-time key (as today)             verify signature, chat id            (P§4.1 order)
   seed = 64 random bytes; (ek, _) = kem_keygen(seed)    validate ek
   r = 32 random bytes; c = commit_v4(...)               (ct, ss) = kem_encaps(ek, 32 random bytes)
   0x08 { chat_id, A_curve, A_ed, A_otk, ek, c } + sig   Olm outbound session, handshake header (as today)
   state: Inviter, born, pairing_seed = seed       ───▶  0x09 { chat_id, B_curve, B_ed, ct, prekey } + sig
                                                         th_1 = pairing transcript; install epoch 1
A: complete_handshake(chat_id, acceptance 0x09)    ◀───  state: Accepter, born, epoch 1, send_counter 1
   verify signature, chat id
   the pending invitation must be 0x08
   Olm inbound session, handshake header checks (as today)
   ss = kem_decaps(kem_keygen(seed).dk, ct)
   th_1 = pairing transcript; install epoch 1; delete seed
```

- `create_invitation` always writes `0x08`. Regenerating draws a new account, a new `r` and a new seed.
- `accept_invitation` reads `0x01`, `0x06` and `0x08`. For `0x01`/`0x06` it does exactly what it does today
  and answers `0x02`; the chat is classical and upgrades in-band (§7). For `0x08` it answers `0x09`.
- `complete_handshake` pairs the type of the acceptance with the type of the pending invitation, after the
  signature and chat id checks and before any Olm work:

| Pending invitation | Acceptance | Result |
|---|---|---|
| `0x01` or `0x06` (made before the update) | `0x02` | classical chat, as today |
| `0x08` | `0x09` | protected chat |
| `0x08` | `0x02` | `Unprotected`, nothing written: no honest app answers `0x08` with `0x02` |
| `0x01` or `0x06` | `0x09` | `Corrupt`, nothing written: there is no key for that ciphertext |

- Both sides install epoch 1 with `th_1` of §4.3 and `rk_0` = 32 zero bytes. A's sending chain is
  `ck^AB`, B's is `ck^BA`. Both set `my_since = 0` and `peer_since = 0`: a classical message is never
  accepted in this chat (§7.4).
- B's first message (an Olm pre-key message, as today) is a `0x07`: epoch 1, `n = 0`.
- A wrong ciphertext is not detected at completion (implicit rejection, §2). It shows as `Corrupt` on the
  first message. The signature already covers `kem_ct`, so only someone who can forge Ed25519 can cause it.
- `check_acceptance` (P§4.5) reads `0x09` as well, with the same checks and no decapsulation.
- All of P§4.5 ("already used" cases) holds unchanged; the one-time key is still consumed only on success.

---

## 7. Existing chats: the in-band upgrade

### 7.1 The capability flag

Every post-quantum build sets bit 62 of the inner header's `counter` on every message it sends (never on the
handshake, whose counter stays 0). The per-direction counter the rules of P§7.2 and P§8.2 work on is

```
seq  = counter & COUNTER_SEQ_MASK          flag = (counter >> 62) & 1          bit 63 set -> Corrupt
```

The state's `send_counter`, `recv_highest` and `recv_seen_bitmap` hold `seq` values, exactly the numbers they
hold today; the flag is added when the header is built and removed when it is read. A device that accepts a
message with the flag set records `peer_capable = true` in the same write. The flag is inside the Olm
plaintext, so only the partner can set it and nobody on the channel can remove it.

What an old receiver does: it accepts the message (§5.6), and its `recv_highest` jumps above 2⁶². One side
effect, stated in §19.6: a message the new app's user created **before** updating and the old app's user
opens **after** a flagged one is `TooOld` on the old app. Messages opened in order are unaffected. When that
old app is later updated, the migration of §12.3 removes the flag from its stored `recv_highest`.

### 7.2 Offer and answer

Epoch 1 of an upgraded chat is created by the same offer/answer mechanism as every later epoch (§8.2). Only
the carrier of the offer differs, because there is no outer layer yet:

```
X (knows the partner is capable, epoch 0)             Y
  every classical message X sends now carries
  OFFER { offer_epoch = 1, ek }  in inner version 3  ───▶  Y accepts the message (classical rules), then:
  (seed kept in X's state)                                 (ct, ss) = kem_encaps(ek); th_1 (rekey form, offerer = X)
                                                           install epoch 1; answer = { 1, ct }
                                                           Y's messages are 0x07 from now on, each carrying ct
X opens Y's 0x07: decapsulates, installs epoch 1,    ◀───  until Y has accepted one protected message from X
deletes the seed; X's messages are 0x07 from now on  ───▶  Y drops the pending answer
```

- **Who offers.** Either side, as soon as `peer_capable` is true and its epoch is 0, on its next message.
  The offer rides on **every** classical message until the epoch is installed: the chat is unprotected while
  it waits, so speed counts more than size here.
- **Both offer at once.** The tie-break of §8.3: the inviter's offer wins.
- **The earliest possible protection.** After both apps are updated, the first message in each direction is
  still classical: the first one shows the flag, the reply carries the offer, the reply to that is protected.
  No design can do better without a blob the old app would refuse (§5.6).
- **Lost messages.** An offer that is never read is repeated on the next message. An answer that is never
  read is repeated on the next message. A device that never hears back keeps working: the offerer sends
  classical, the answerer sends protected messages the offerer can open (each carries the ciphertext).

### 7.3 The exact switch moments

| Event (one atomic state write each) | This device from then on |
|---|---|
| it accepts a message carrying a valid offer for `epoch + 1` (and does not ignore it by the tie-break) | sends only protected messages in the new epoch; still accepts classical messages from the partner |
| it accepts the first protected message from the partner (which installs the epoch if this device was the offerer) | sends only protected messages; records `peer_since`; refuses classical messages with `seq ≥ peer_since` |
| a chat is born protected | never sends or accepts a classical message |

A device never sends a classical message once its `epoch ≥ 1`; there is no code path back.

### 7.4 No downgrade, and stale classical messages

Every protected inner header carries `pq_since`: the sender's `seq` of its first protected message, fixed
when it installed epoch 1 (`my_since = send_counter` at that moment). The receiver stores the first value it
sees as `peer_since`; a later protected message with another value is `Corrupt`; `pq_since` greater than the
message's own `seq` is `Corrupt`.

A classical blob (`0x03`, or a `0x04` chat-mode container) arriving in a chat:

| Chat | Result |
|---|---|
| born protected | `Unprotected` before any Olm work; nothing written |
| `peer_since` known and the message's `seq ≥ peer_since` | `Unprotected` after the Olm and header checks; nothing written, the Olm key is not spent |
| `peer_since` known and `seq < peer_since` | accepted by today's rules: a message the partner created before it switched and that was still on its way |
| `peer_since` not known yet | accepted by today's rules |

A stale classical message is therefore readable exactly as long as today's rules would read it (63 counters
behind the newest, P§8.2) and never after the partner's switch point. It was created unprotected and the app
shows it as such (`blob_is_protected`, §16).

---

## 8. Re-key epochs

### 8.1 Trigger

Each device counts `since_epoch`: the protected messages it has sent or accepted since it installed its
current epoch. When it sends a message and all of these hold, it creates an offer for `epoch + 1`:

- `since_epoch ≥ PQ_REKEY_AFTER_INVITER` (50) for the inviter, `≥ PQ_REKEY_AFTER_ACCEPTER` (60) for the
  accepter (the two counts move together, so equal thresholds would make both sides offer at once every
  time);
- it has no offer outstanding and no answer pending;
- `epoch < u32::MAX`.

There is no clock in the rule: the core has none, and a device clock is not an input an attacker should be
able to steer.

### 8.2 Offer, answer, confirmation

```
offerer O (epoch e)                                   answerer N (epoch e)
  seed = 64 random bytes; ek = kem_keygen(seed).ek
  OFFER { e+1, ek } in the inner header of a
  protected message of epoch e                  ───▶  N accepts the message, then:
  repeated on every 4th message until answered          (ct, ss) = kem_encaps(ek, 32 random bytes)
                                                        th_{e+1}, ms_{e+1}; install epoch e+1
                                                        answer = { e+1, ct }
O opens a 0x07 of epoch e+1 with KEM_CT:        ◀───  every message N sends is epoch e+1 with
  ss = kem_decaps(seed, ct); th_{e+1}, ms_{e+1}         KEM_CT + ct in the slot header and
  the keys must open this message                       ANSWER + SHA-256(ct) in the inner header
  install epoch e+1; delete seed                ───▶  N accepts a message of epoch ≥ e+1 from O:
  O sends in epoch e+1 from now on                      drops the pending answer
```

- **Install** means, in one write: `epoch = e+1`; the sending chain becomes `ck_{e+1}` of this device's
  direction at `n = 0` (the old sending chain key is wiped); a receiving chain for `e+1` is added;
  `rk`, `th` are replaced; `since_epoch = 0`; `my_since` is set if it was empty; for `e+1 = 1`, `bind = th_1`.
- **An offer is one key.** A device never makes a second key for the same epoch: the seed stays until the
  epoch is installed or the offer loses the tie-break.
- **Receiving an offer for epoch `x`** (after the message carrying it passed every check):

| Case | Action |
|---|---|
| `x ≤ epoch` | ignore: a repeat of an offer already answered, or a stale one |
| `x = epoch + 1`, this device has its own offer out, and it is the **inviter** | ignore (§8.3) |
| `x = epoch + 1` otherwise | drop an own offer if there is one; encapsulate; install; set the pending answer |
| `x > epoch + 1` | the message is `Corrupt` (checked before the commit): an honest partner is never two epochs ahead |

- **Opening a message of an epoch not installed yet** needs all of: the outer `KEM_CT` flag, an own offer
  outstanding for exactly that epoch. Then the device decapsulates and derives the epoch on a copy; the epoch
  is installed only if the whole message passes §9.2. Otherwise `Corrupt` (§9.2 check 4).
- **A ciphertext on a message of an epoch already installed** is ignored (it is still authenticated: it is
  in the AAD and its hash is in the inner header).
- **Why the answerer switches at once and repeats the ciphertext.** Every message stays openable by itself,
  in any order, which is the property the app's hand-carried blobs depend on (P§8.3). The cost is 1088 bytes
  on each of the answerer's messages until the offerer writes back.

### 8.3 Simultaneous offers

Both devices may have an offer out for the same epoch. The **inviter's offer wins**:

- The accepter, on accepting the inviter's offer while holding its own for that epoch, wipes its own seed
  and answers.
- The inviter, on accepting the accepter's offer while holding its own for that epoch, ignores it.

No other interleaving exists: a device with an offer out never answers (inviter) or always answers
(accepter); a device that answered has that epoch installed and treats every offer for it as stale; a device
never offers while its answer is pending, so the partner is never more than one epoch behind when an offer
is made. Test: `pq::tests::rekey::simultaneous_offers_inviter_wins`.

### 8.4 What a re-key heals

Someone who copied a device's state (and can open it, P§14.3) holds the current outer chain keys and `rk_e`.
After the next completed offer/answer the new keys depend on a shared secret that never left the two
devices' memories: the copy cannot derive `ms_{e+1}`. This holds whichever side was copied, as long as the
attacker only listens. It needs one message in each direction after the trigger; a one-sided monologue
cannot re-key (the same limit Olm's own ratchet has, P§17.14). An attacker who copied the state and also
*replaces* messages can stay in the middle, as with any ratchet.

### 8.5 Overlap: how long an old epoch can still be opened

A device keeps one sending chain (the newest epoch) and several receiving chains. After every accepted
message it prunes, in this order:

1. a receiving chain of epoch `x` is dropped when the receiving chains of all newer epochs together have
   advanced by at least `PQ_WINDOW` (64) indexes (`Σ next ≥ 64`, §10);
2. if more than `PQ_MAX_RECV_EPOCHS` (5) remain, the oldest are dropped.

Rule 1 loses nothing: the partner numbers its messages with one counter across epochs, so once 64 newer
messages were accepted, any message of epoch `x` is more than 63 counters behind and P§8.2 would answer
`TooOld` anyway. Rule 2 loses nothing in practice: each epoch change needs the partner to send after
receiving, which moves Olm to a new chain, and Olm keeps 5 chains. A message of a dropped epoch is `TooOld`.

### 8.6 Limits

`epoch` and `n` are `u32`. With a re-key every 50 to 60 messages neither is reachable; a sender at
`n = u32::MAX` answers `Internal` and a device at `epoch = u32::MAX` stops offering.

---

## 9. Sending and receiving

### 9.1 Sending (`encrypt_payload`, for text and for a file key)

1. The chat must have a session and a peer key (`Internal` otherwise). `seq = send_counter`.
2. `epoch = 0`: build a classical message exactly as today, with `counter = seq | COUNTER_CAP_FLAG`. If
   `peer_capable`, create the offer if there is none (seed in state) and use inner version 3 with `OFFER`
   (and `REVEAL` for an inviter with a pictures secret); otherwise inner version 1 or 2.
3. `epoch ≥ 1`: decide the offer (§8.1, §8.2 resend rule), take `(mk, nonce)` for the sending chain's `n`,
   build inner version 3 with `SLOT` (`pq_epoch`, `pq_n = n`, `pq_since = my_since`), `REVEAL` as today's
   rule, `OFFER` if decided, `ANSWER` if an answer is pending; Olm-encrypt; seal with §4.6.
4. Commit: `send_counter = seq + 1`, the ratcheted session, the advanced chain, `since_epoch + 1`, a new or
   stepped offer. The state file is written before the blob is returned (P§7.2). A counter and an outer
   index are never reused.

### 9.2 Receiving a protected message: the ordered check list

One implementation serves `0x07` and the `0x0A` header. The checks stop at the first failure. **Nothing in
the state changes unless every check passes**; every derivation runs on copies.

| # | Check | Failure |
|---|---|---|
| 1 | Text envelope, outer envelope, type `0x07` (file: container envelope, type `0x0A`, the structural check of P§9.2 step 3 first) | `UnsupportedFormat` / `NewerVersion` / `Corrupt` as today |
| 2 | Slot header: known flags, `epoch ≥ 1`, lengths | `Corrupt` |
| 3 | The chat has a session; it has an epoch installed or an own offer out | `Internal` (no session, as today) / `Corrupt` |
| 4 | A receiving chain for `epoch` exists; or `epoch > our epoch`, `KEM_CT` is set and our offer is for exactly this epoch (then decapsulate and derive, on a copy); or `epoch ≤ our epoch` with no chain | chain found or derived: continue / `Corrupt` / `TooOld` |
| 5 | The outer index window accepts `n` (§10) | `Replay` / `TooOld` |
| 6 | The outer AEAD opens with AAD = the received header bytes | `Corrupt` |
| 7 | `olm_type` known, body parses, **Olm decrypt** on a copy of the session | `Corrupt`; `Replay` / `TooOld` / `Corrupt` as P§7.2 step 3 |
| 8 | Inner header: version 3 with `SLOT`; chat id (`WrongChat`); both identity keys in constant time (`WrongChat`); the peer's direction; counter flag set; `pq_epoch` and `pq_n` equal the outer ones; `pq_since ≤ seq` and equal to a stored `peer_since`; `ANSWER` present exactly with `KEM_CT` and its hash equal to `SHA-256(kem_ct)`; the expected content type; the body parses; the reveal rule of P§7.2 step 9a; an offer's key valid and its epoch not above (the epoch after this message) + 1 | `Corrupt` unless named |
| 9 | The per-direction counter window accepts `seq` (P§8.2) | `Replay` / `TooOld` |
| 10 | Commit in one write: the Olm session, the counter window, the reveal outcome, the receiving chain, a newly installed epoch (and the deleted seed), `peer_since`, `peer_capable`, a dropped pending answer, `since_epoch + 1`, the pruning of §8.5, then the offer of §8.2 if the message carried one | `Io` |

A blob of another chat dies at check 4 or 6. A genuine replay is `Replay` at check 5.

### 9.3 Receiving a classical message in a build that knows the layer

Today's list (P§7.2) with these additions:

- before step 2: a chat born protected answers `Unprotected`;
- step 4 accepts inner versions 1, 2 and 3; for version 3 the rules of §5.5 for a classical blob;
- every counter is split into `seq` and the flag (§7.1); a version 1 or 2 header may have the flag or not;
- after step 7: `peer_since` known and `seq ≥ peer_since` is `Unprotected`;
- step 10 uses `seq`;
- step 11 also records `peer_capable` when the flag was set and then applies an offer (§8.2 table).

### 9.4 Error mapping

Existing variants keep their meaning. One new payload-free variant:

| Variant | Text | Meaning |
|---|---|---|
| `Unprotected` | `unprotected` | a classical message, file or acceptance arrived where only protected ones are accepted (§6, §7.4) |

Justification: it is the one refusal the owner asked for by name ("refuse any unprotected message"), the
app must be able to say why, and folding it into `Corrupt` would hide a downgrade attempt among damaged
blobs. `CoreError` has 15 variants after this; `CryptoCoreFailureType` in Dart gains `unprotected` in the
same commit (repo rule).

### 9.5 Files

`prepare_file_send` builds a `0x0A` container when the chat's epoch is ≥ 1 and a `0x04` chat-mode container
otherwise; the file key, the name rules and the chunks are P§9 unchanged. `prepare_file_receive` reads both
types and applies §9.2 or §9.3 to the embedded message. A kept file (P§9.6) is unaffected: the kept key is
the file key under the history key, and reopening only needs the header bytes for the chunk AAD.

### 9.6 Recognising without opening (peek)

`peek_pasted` answers `Message` for `0x03` and `0x07`, `peek_file` answers `ChatFile` for `0x04` chat mode
and `0x0A`. For a protected blob the chat is found by running checks 2 to 6 of §9.2 on copies for each chat
id the app passes: a chat matches when the outer AEAD opens. Nothing is written and no Olm step runs. A
protected message that was already opened cannot be attributed by the core (its key is gone and the outer
header names no chat): the answer is `Message` with no chat, and the app looks the blob's text up in its own
message rows, which keep the text of every opened blob (P§10.5), to say "Already opened".

---

## 10. The outer index window

Per receiving chain: `ck` standing at index `next`, and `skipped`, a map from index to `(mk ‖ nonce)` (56
bytes) for indexes below `next` that were derived and not yet used.

```
recv_slot(chain, n):
  if n >= chain.next:
      if n − chain.next > PQ_MAX_GAP                      -> TooOld
      for i in chain.next ..= n:
          (ck, mk_i, nonce_i) = step(ck)
          if i == n: use (mk_i, nonce_i)
          else if n − i < PQ_WINDOW: skipped[i] = (mk_i, nonce_i)     // keep only the last 63 before n
          else: wipe
      chain.next = n + 1
      drop every skipped[i] with n − i >= PQ_WINDOW
  else:
      if chain.next − 1 − n >= PQ_WINDOW                  -> TooOld
      if skipped has n: use and remove it
      else                                                -> Replay
```

The window is the counter window of P§8.2 applied to the outer index, so the outer layer never refuses a
message the inner rules would accept, and holds a key no longer than they would. At most 63 skipped keys per
chain, 5 chains.

---

## 11. The safety check

### 11.1 Version 3: the safety number of a protected chat

```
low, high = sort_lexicographic(A_ed25519, B_ed25519)                              // as P§5.1
digest    = SHA-512( "FUZZZYINK_SAFETY_NUMBER_V3" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ low ‖ high ‖ bind )
```

then the 12 groups of P§5.1. `bind` is the 64-byte `th_1` of the chat: the pairing transcript for a chat
born protected, the upgrade transcript for an upgraded chat. `safety_number` answers version 3 when the
state holds `bind`, version 1 otherwise. The version is shown under the digits as today; two devices that
show different versions have not both installed epoch 1 yet (the app says "send each other a message, then
compare").

### 11.2 Version 4: the safety pictures of a chat born protected

```
ctx    = SHA-256( a_curve25519 ‖ a_ed25519 ‖ a_one_time_key ‖ kem_ek )           // 32 + 32 + 32 + 1184 bytes
c      = SHA-256( "FUZZZYINK_PICTURES_COMMIT_V4" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ ctx ‖ r )   // in the 0x08 invitation
digest = SHA-512( "FUZZZYINK_SAFETY_PICTURES_V4" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ low ‖ high ‖ bind ‖ r )
picture[i] = digest[i]   for i in 0..4
```

`ctx` is fixed-length input, so the two-step hash is unambiguous. The accepter computes `ctx` from the
invitation it accepted and keeps it (`commit_ctx`, §12.1) to check every reveal: `c(chat_id, ctx, r) == c`.
The commit, the reveal on every A→B message (now the `REVEAL` flag of inner version 3), the four statuses,
the sticky mismatch and `mark_verified_by_pictures` are P§5.2 unchanged. `safety_pictures` answers version 4
for a chat born protected and version 2 otherwise. An upgraded chat keeps its version 2 pictures: §11.5.

### 11.3 A live quantum attacker at pairing time

Assume an attacker who, **while two people pair**, can compute private keys from Ed25519 and X25519 public
keys. Two things follow.

*He does not need to replace the identity keys.* He recovers A's signing key from the invitation, swaps
`kem_ek` for his own, re-signs with A's key; he does the same to B's acceptance with a ciphertext of his own.
Every Ed25519 and Curve25519 key both devices see is the honest one. A safety check over the identity keys
alone (versions 1 and 2) shows the same result on both sides. This is why versions 3 and 4 exist: `bind`
covers `kem_ek`, `kem_ct` and every other signed byte of both blobs, so A's `bind` (her own invitation, the
attacker's acceptance) differs from B's (the attacker's invitation, his own acceptance).

*The pictures keep their one-guess property.* The argument of P§5.2 never used the hardness of X25519 or
Ed25519; it used the order of events and the hash. With version 4:

1. The attacker must fix the acceptance A will complete with (call it `R'`) before A reveals `r`: A sends
   `r` only inside messages, and she can send only after completing with one acceptance.
2. A's pictures are `f(H(I, R'), r)` with `r` uniformly random and unknown to the attacker at that moment:
   hiding it is a preimage problem on SHA-256 with a 256-bit secret, about 2¹²⁸ quantum work.
3. B's pictures are `f(H(I', R), r_B)`. If the attacker kept A's commitment but changed any committed field
   (`a_curve25519`, `a_ed25519`, `a_one_time_key`, `kem_ek`, the chat id), A's `r` does not open it for B
   and B lands on `CommitMismatch`, the danger screen. If he made his own commitment he knows `r_B`, which
   does not help him predict A's pictures.
4. The two results agree with probability 2⁻³², once per pairing, whatever his computing power.

*The number.* Version 3 is 199 bits of a digest over inputs the attacker partly chooses on both legs, as in
P§5.1: about 2¹⁰⁰ classical work to make both phones show the same digits. Known quantum collision
algorithms lower the query count towards 2⁶⁶ only with a quantum memory of similar size, which is not
considered buildable; the figure is stated because the attacker in this section is quantum. The pictures do
not have this caveat.

Until the two people compare, the pairing is unauthenticated, as today (P§17.1).

### 11.4 Why no post-quantum signature (ML-DSA)

The Ed25519 signatures on the pairing blobs are **self-signatures**: each blob is signed by the key inside
it. They prove the blob was not altered by someone without that key; they never proved who made it. The
safety check does that, and it is a hash comparison over a human channel, which a quantum computer does not
weaken beyond §11.3. Adding ML-DSA-65 would add a 1952-byte key and a 3309-byte signature to each pairing
blob (an invitation of about 6.7 kB, 9000 characters) and would still prove nothing about identity.

After pairing nothing relies on a signature: messages are authenticated by the Olm MAC and the outer AEAD,
and every later key exchange is authenticated by the outer keys already in place (§4.7 points 6 and 8). An
attacker who gains the ability to forge Ed25519 *after* a chat is protected can do nothing with it.

Decision: no ML-DSA. The safety versions 3 and 4 carry the authentication.

### 11.5 Upgraded chats: the honest residual and the optional re-check

The offer and answer of an upgraded chat's epoch 1 travel inside classical Olm only. Against a recorder who
breaks X25519 **later** that is enough: ML-KEM needs no secrecy for its public key or ciphertext, and
authentication cannot be broken backwards in time. Against an attacker who could break X25519 **at the
moment of the upgrade** it is not: he could read the Olm messages, swap the key and the ciphertext, and sit
in the middle of the outer layer. No such attacker is known to exist today.

Re-check, optional: once both devices hold epoch 1 the safety number is version 3 and covers the upgrade's
key and ciphertext. Two people who compare it after the upgrade have ruled the attack out. The state records
it (`verified_pq`, §12.1); a check made before the upgrade stays valid for what it covered (the identity
keys) and the app can offer "Compare again to confirm the quantum protection".

The pictures are not offered for this re-check: an upgraded chat's `r` was revealed long ago, so an attacker
could search for a key and ciphertext that give the same four pictures (2³² tries). Only the full number is
sound here. A fresh commit-and-reveal round inside the upgrade would restore pictures at the cost of a
second protocol; it is left out and can be added as pictures version 5 if the owner wants it.

---

## 12. Local state

### 12.1 New fields

`ChatState` gains one field, written last, and the body version becomes 2:

```rust
#[serde(default, skip_serializing_if = "Option::is_none")]
pub pq: Option<PqState>,

pub struct PqState {                       // ZeroizeOnDrop; neither Debug nor Clone
    pub born: bool,                        // paired through 0x08/0x09
    pub peer_capable: bool,                // a flagged counter was accepted (§7.1)
    pub epoch: u32,                        // newest installed epoch, 0 = none
    pub rk: Option<[u8; 32]>,              // root key of `epoch`
    pub th: Option<Vec<u8>>,               // 64: transcript hash of `epoch`
    pub bind: Option<Vec<u8>>,             // 64: th_1, for safety versions 3 and 4
    pub send: Option<PqSendChain>,         // { epoch: u32, ck: [u8; 32], n: u32 }
    pub recv: Vec<PqRecvChain>,            // ascending epoch; { epoch, ck, next: u32, skipped: Vec<(u32, Vec<u8>)> } (56-byte entries)
    pub since_epoch: u32,                  // §8.1
    pub my_since: Option<u64>,             // §7.4
    pub peer_since: Option<u64>,           // §7.4
    pub pairing_seed: Option<Vec<u8>>,     // 64: inviter, until the 0x09 acceptance completes
    pub commit_ctx: Option<[u8; 32]>,      // accepter of a 0x08 invitation: `ctx` of §11.2
    pub offer: Option<PqOffer>,            // { epoch: u32, seed: Vec<u8> (64), skip: u8 }
    pub answer: Option<PqAnswer>,          // { epoch: u32, ct: Vec<u8> (1088) }
    pub verified_pq: bool,                 // the check was made on safety version 3 or 4
}
```

Fields are serialised in this order by the same compact serde JSON as today, byte strings as JSON arrays of
numbers like `history_key`. Strings longer than 32 bytes are `Vec<u8>` because serde has no array
implementation above 32; each length is checked on load (`Corrupt` if wrong). Invariants checked on load,
`Corrupt` when broken: `epoch ≥ 1` exactly when `rk`, `th`, `bind`, `send`, `my_since` are present and
`send.epoch == epoch`; `recv` strictly ascending, at most 5, every epoch `≤ epoch`; `offer.epoch == epoch + 1`;
`answer.epoch == epoch`; `pairing_seed` only for an inviter without a session; `commit_ctx` only for an
accepter of a chat born protected.

`verified_pq`: `mark_verified(true)` sets it when `bind` is present; `mark_verified(false)` clears it;
`mark_verified_by_pictures` sets it for a chat born protected; a late pictures mismatch that withdraws a
pictures check clears it too.

### 12.2 Version rule

- A post-quantum build writes `format_version = 2` and a present `pq` in **every** state file it writes.
- It reads version 1 (migration below) and version 2. Version 2 without `pq`, or any other version, is
  `Corrupt` / `UnsupportedFormat` as today.
- An old build that meets version 2 answers `UnsupportedFormat` (its existing check). That is intended and is
  the reason for the bump: `ChatState` is not `deny_unknown_fields`, so without it an older build would load
  the file, silently drop `pq` on its next write and continue the chat unprotected. Going back to an older
  app is therefore not supported once a chat was written by this build; the app stores do not allow it, a
  desktop user could try.
- P§12: "state body version is bumped only when its own layout changes". It changes.

### 12.3 Migration on first load

In `open_state`, after the body parsed, for `format_version == 1`:

```
pq = PqState { everything false / 0 / None / empty }
if send_counter & !COUNTER_SEQ_MASK != 0                       -> Corrupt   (no old build ever wrote one)
if recv_highest & COUNTER_CAP_FLAG != 0:                        // an old build accepted flagged counters
    recv_highest &= COUNTER_SEQ_MASK;  pq.peer_capable = true   // the bitmap stays: it is relative to the highest
if recv_highest >> 63 != 0                                      -> Corrupt
state.pq = Some(pq);  state.format_version = 2
```

The result is a pure function of the bytes on disk. It is written with the chat's next mutation, by the
normal atomic write; read-only calls see the migrated view and write nothing. A chat never opened again
stays a version 1 file. No file is rewritten at unlock.

### 12.4 Where the KEM secrets are

Only in the sealed state file (`0x20` under the store key, P§10.3) and, during one call, in wiped buffers:
the 64-byte seeds (`pairing_seed`, `offer.seed`), `rk`, the chain keys, the skipped keys. A shared secret,
`ms` and an expanded decapsulation key are never stored. Nothing of this crosses the bridge (§16). The state
grows by about 0.3 kB at rest, up to about 20 kB with five full receiving chains, plus 1.1 kB while an
answer is pending; the exactly-sized serialisation of `serialize_exact` already handles it.

---

## 13. What does not change, and why it is already safe

Checked in the code on this branch, not taken from the documents.

| Thing | What the code does | Quantum view |
|---|---|---|
| Master key, store key, vault key wraps (`0x10`, `0x20`; `master.rs`, `store.rs`, `vault.rs`) | random 32-byte keys, XChaCha20-Poly1305, Argon2id for passwords | symmetric only; Grover leaves about 128 bits for a 256-bit key; a password is as strong as it was |
| Argon2id (`store::derive_kek`, the only entry) | m 64 MiB, t 4, p 1 | memory-hard; no known quantum shortcut beyond the square root on the password space |
| State files, history seals, kept file keys, app settings (`0x20`) | AEAD under random keys | symmetric only |
| Password-sealed text `0x05`, password-mode files `0x04` key mode 2, archive export | Argon2id key, AEAD, STREAM chunks | symmetric only |
| File chunks of chat files | AEAD under a random file key | symmetric; the file key's transport is what this layer protects |
| Recovery key and its wrap of the master key (`0x10`, AAD `master-key-recovery`) | Argon2id over 20 random bytes | symmetric only; 152 random bits leave about 76 bits against Grover, each trial an Argon2id run at 64 MiB |
| Safety number 1, pictures 2 | hashes over public keys | unchanged for classical chats; §11 for the rest |

**One exception found in the code: the recovery box `0x11`** (`master.rs`, `seal_to_lock`). The key of a
vault that has its own password is sealed to an **X25519** public key derived from the recovery key. It is
never on the wire, so it is not a record-now-decrypt-later target for a network observer. But someone who
holds the device's secure storage **and** the master password (which opens the store key, which opens the
sealed lock) holds both public keys of that box, and a quantum computer then gives the vault key without the
vault password or the recovery key. That weakens exactly the property the vault's own password exists for
(P§17.16). It is out of scope of the message layer and is listed for the owner (§19.8).

---

## 14. Compatibility matrix

"Old" is any build before this layer (1.1.7 and earlier). "New" is a build with it.

**Pairing**

| Inviter | Accepter | Invitation | Result |
|---|---|---|---|
| old | old | `0x01` / `0x06` | classical, unchanged |
| old | new | `0x01` / `0x06` | classical pairing (`0x02`); the new side flags its counters and shows "not quantum-protected yet"; upgrades when the inviter updates |
| new | old | `0x08` | the old app answers "Needs a newer Fuzzzy Ink"; no chat |
| new | new | `0x08` | protected from the first message (`0x09`) |
| new, invitation made before its update (`0x06` pending) | old or new | `0x06` | classical pairing; in-band upgrade once both are new |

**An existing chat**

| Chat state | Text | File | Accepts from the partner |
|---|---|---|---|
| classical, partner old | `0x03`, inner 1/2, flagged counter | `0x04` chat mode | `0x03`, `0x04` |
| classical, partner known capable (offer going out) | `0x03`, inner 3 with `OFFER` | `0x04` chat mode, inner 3 with `OFFER` | `0x03`, `0x04`, and the `0x07`/`0x0A` that answers the offer |
| answered, partner not yet confirmed | `0x07` with `KEM_CT` | `0x0A` with `KEM_CT` | `0x07`, `0x0A`, and classical ones (the partner has not switched) |
| upgraded, `peer_since` known | `0x07` | `0x0A` | `0x07`, `0x0A`; classical only with `seq < peer_since` |
| born protected | `0x07` | `0x0A` | `0x07`, `0x0A` only |

**Every blob type**

| Type | Old build reads | New build reads | New build writes |
|---|---|---|---|
| `0x01`, `0x06` invitation | yes | yes | never (tests only) |
| `0x02` acceptance | yes | yes, for a `0x01`/`0x06` invitation | when it accepted `0x01`/`0x06` |
| `0x03` message | yes | yes, under §7.4 | while the chat's epoch is 0 |
| `0x04` chat-mode container | yes | yes, under §7.4 | while the chat's epoch is 0 |
| `0x04` password mode, `0x05`, `0x10`, `0x11`, `0x20` | yes | yes, unchanged | unchanged |
| `0x07`, `0x08`, `0x09`, `0x0A` | `NewerVersion` | yes | yes |
| history seals, kept files, vault items, archives made by an old build | yes | yes, byte for byte | unchanged |
| state file version 1 | yes | yes (migrated in memory) | never |
| state file version 2 | `UnsupportedFormat` | yes | always |

---

## 15. Sizes, links and QR codes

Text sizes are base64url characters after `Fuzz/`; "link" adds the 34 or 35 characters of
`https://ink.fuzzzycore.com/<kind>#`. Message figures are for the 5-byte text `hello`, B→A, a normal Olm
message with a one-byte chain index; a pre-key message and A's reveal add to both columns alike.

| Blob | Today | With the layer |
|---|---|---|
| invitation | 235 bytes, 314 chars, link 348 | **1419 bytes, 1892 chars, link 1926** |
| acceptance | 455 bytes, 607 chars, link 641 | **1543 bytes, 2058 chars, link 2092** |
| message | about 183 bytes, 244 chars | about 224 bytes, 299 chars (+9 header, +16 tag, +16 Olm padding) |
| message carrying the upgrade offer (classical) | | about 1367 bytes, 1823 chars |
| message carrying an answer | | about 1344 bytes, 1792 chars |
| message carrying a re-key offer | | about 1408 bytes, 1878 chars |
| chat file header | 33 + Olm message | 40 + sealed message (+1088 with an answer) |

**QR codes.** The app draws a QR code of the *link*, error correction level L, and offers it only when the
link is at most 1200 characters (`SealedShareContent.maxQrCodeLinkLength`, "a QR code this long still scans
from a phone screen"; that is QR version 25, 117 modules a side). The new invitation link needs version 32
(1952-byte capacity, 145 modules) and the acceptance link version 34 (2188 bytes, 153 modules). On a phone
screen that is about 2.5 logical pixels per module: not reliable.

Decision: **the QR code is not offered for the new invitation and acceptance.** No code change is needed for
that: the existing rule already disables the tile above 1200 characters. The fallback is what the share
sheet already offers for anything long: the link, the text, or a `.fuzz` file (AirDrop, Nearby Share, a
messenger). Links stay far below the parser's 8192-character limit. Ordinary protected messages keep their
QR code (a 299-character blob is a 334-character link); the few messages that carry key material do not.
Raising the limit, or a two-part QR code for pairing in person, is an owner question (receipt).

---

## 16. The bridge: new and changed `api/` functions

No key, seed, shared secret or chain value crosses the bridge. `CryptoCore` stays the only handle involved.

**New**

```rust
// api/pq.rs
pub enum PqChatState {
    PartnerNotReady,   // epoch 0 and the partner never showed the flag: "not quantum-protected yet"
    Upgrading,         // epoch 0, the partner is capable, the offer is going out
    Protected,         // epoch >= 1, or a pending invitation that is 0x08
}
pub struct PqStatus {
    pub state: PqChatState,
    pub from_start: bool,        // born protected
    pub refuses_classical: bool, // born, or peer_since known (§7.4)
    pub epoch: u32,
    pub checked: bool,           // verified_pq
}
impl CryptoCore {
    pub fn pq_status(&self, chat_id: String) -> Result<PqStatus, CoreError>;     // UnknownChat as elsewhere
}

// api/formats.rs
#[frb(sync)] pub fn invitation_is_protected(text: String) -> Result<bool, CoreError>;  // 0x08 true; 0x01/0x06 false; else UnsupportedFormat
#[frb(sync)] pub fn blob_is_protected(text: String) -> Result<bool, CoreError>;        // 0x07 true; 0x03 false; else UnsupportedFormat
pub fn file_is_protected(input: String) -> Result<bool, CoreError>;                    // 0x0A true; 0x04 false; reads 6 bytes; Io / UnsupportedFormat
```

The two synchronous functions read a type byte and touch no key, like `blob_type_of`.

**Unchanged signatures, new behaviour**

| Function | Change |
|---|---|
| `create_invitation` | writes `0x08` |
| `accept_invitation` | reads `0x01`, `0x06`, `0x08`; answers `0x02` or `0x09` |
| `complete_handshake`, `check_acceptance` | read `0x02` and `0x09`; the pairing table of §6 |
| `encrypt_text`, `prepare_file_send` | §9.1 |
| `decrypt_text`, `prepare_file_receive` | §9.2, §9.3; may answer `Unprotected` |
| `peek_pasted`, `peek_file` | §9.6 |
| `blob_type_of`, `invitation_carries_pictures`, `peek_chat_id` | know the new type bytes (`0x08` carries pictures) |
| `safety_number` | version 1 or 3 (§11.1) |
| `safety_pictures` | version 2 or 4 (§11.2) |
| `mark_verified`, `mark_verified_by_pictures` | also maintain `verified_pq` (§12.1) |

`CoreError::Unprotected` is added (§9.4).

---

## 17. Pseudocode

Types are those of the crate; `?` propagates an error; "copy" means a value the state is not changed by
until `commit`.

### 17.1 Schedule

```
fn step(ck) -> (ck', mk, nonce):
    out = KDF(none, ck, "FUZZZYINK_PQ_STEP_V1", 88)
    return (out[0..32], out[32..64], out[64..88])

fn th_pairing(I, R) -> [u8; 64]:
    SHA-512("FUZZZYINK_PQ_PAIRING_V1" ‖ 00 ‖ u32(len I) ‖ I ‖ u32(len R) ‖ R)

fn th_rekey(state, offerer_dir, epoch, th_prev, ek, ct) -> [u8; 64]:
    (a_ed, a_curve, b_ed, b_curve) = keys ordered by role (ours from the account, the peer's from the state)
    SHA-512("FUZZZYINK_PQ_REKEY_V1" ‖ 00 ‖ u8(len chat_id) ‖ chat_id ‖ a_ed ‖ a_curve ‖ b_ed ‖ b_curve
            ‖ offerer_dir ‖ u32(epoch) ‖ (th_prev or 64×00) ‖ ek ‖ ct)

fn derive_epoch(role, rk_prev, ss, th, epoch) -> Epoch:
    ms = KDF(rk_prev or 32×00, ss, "FUZZZYINK_PQ_EPOCH_V1" ‖ 00 ‖ th, 96);  wipe ss
    (ck_ab, ck_ba) = (ms[32..64], ms[64..96])
    Epoch { epoch, rk: ms[0..32], th,
            send_ck: role == Inviter ? ck_ab : ck_ba,
            recv_ck: role == Inviter ? ck_ba : ck_ab }

fn install(state, E):
    pq.epoch = E.epoch;  pq.rk = E.rk;  pq.th = E.th
    if E.epoch == 1: pq.bind = E.th                             // set once, never replaced
    pq.send = { E.epoch, E.send_ck, n: 0 }                       // the old sending key is wiped
    pq.recv.push({ E.epoch, E.recv_ck, next: 0, skipped: [] })   // unless install was reached from a message
                                                                 // that already advanced a copy of this chain: then push that copy
    pq.offer = None;  pq.pairing_seed = None;  pq.since_epoch = 0
    if pq.my_since is None: pq.my_since = state.send_counter
```

### 17.2 Pairing

```
fn create_invitation(chat_id):
    (account, otk) = account_with_one_time_key()
    seed = random(64);  (ek, _) = kem_keygen(seed)
    r = random(32);  c = commit_v4(chat_id, SHA-256(account.curve ‖ account.ed ‖ otk ‖ ek), r)
    blob = 0x08 { chat_id, curve, ed, otk, ek, c } signed
    state = ChatState::new(Inviter, ...);  state.last_invitation = blob;  state.pictures_secret = r
    state.pq = { born: true, pairing_seed: seed, .. }

fn accept_invitation(chat_id, inv):                 // inv verified: signature, chat id
    if inv is 0x01 or 0x06: today's code; state.pq = { born: false, .. };  return 0x02
    validate_public_key(inv.kem_ek) or Corrupt
    account, session, handshake header, prekey_msg  as today
    (ct, ss) = kem_encaps(inv.kem_ek, random(32))
    blob = 0x09 { chat_id, b_curve, b_ed, ct, prekey_msg } signed
    th = th_pairing(signed part of the received invitation, signed part of blob)
    state as today (send_counter 1, pictures_commit = inv.pictures_commit, ...)
    state.pq = { born: true, peer_capable: true, peer_since: 0, my_since: 0,
                 commit_ctx: SHA-256(inv.a_curve25519 ‖ inv.a_ed25519 ‖ inv.a_one_time_key ‖ inv.kem_ek), .. }
    install(state, derive_epoch(Accepter, None, ss, th, 1))

fn complete_handshake(state, acc):                  // acc verified: signature, chat id
    role == Inviter and session None, else InvitationAlreadyUsed
    pending = type byte of state.last_invitation
    (pending, acc.type) not in the table of §6 -> Unprotected / Corrupt
    Olm inbound session and handshake header checks  as today
    if acc is 0x09:
        (_, dk) = kem_keygen(pq.pairing_seed);  ss = kem_decaps(dk, acc.kem_ct)
        th = th_pairing(signed part of last_invitation, signed part of the received acceptance)
        pq.peer_capable = true;  pq.peer_since = 0;  pq.my_since = 0
        install(state, derive_epoch(Inviter, None, ss, th, 1))
    commit as today
```

### 17.3 Sending

```
fn encrypt_payload(state, content_type, body) -> Sealed:
    session, peer_ed  or Internal;   seq = state.send_counter  (must be < 2^62 − 1, else Internal)
    reveal = role == Inviter ? state.pictures_secret : None
    if pq.epoch == 0:
        offer = None
        if pq.peer_capable:
            if pq.offer is None: pq.offer = { epoch: 1, seed: random(64), skip: 0 }
            offer = (1, kem_keygen(pq.offer.seed).ek)
        header = offer ? V3{ flags: OFFER | REVEAL?, offer } : V1 or V2 as today
        header.counter = seq | COUNTER_CAP_FLAG
        out = Classical(session.encrypt(header))
    else:
        offer = None
        if pq.offer is Some(o):
            if o.skip == 0: offer = (o.epoch, ek(o.seed));  o.skip = PQ_OFFER_RESEND − 1
            else: o.skip −= 1
        else if pq.answer is None and pq.epoch < u32::MAX
                and pq.since_epoch >= (role == Inviter ? 50 : 60):
            pq.offer = { epoch: pq.epoch + 1, seed: random(64), skip: PQ_OFFER_RESEND − 1 }
            offer = (pq.epoch + 1, ek(pq.offer.seed))
        n = pq.send.n  (must be < u32::MAX, else Internal)
        (ck', mk, nonce) = step(pq.send.ck)
        ct = pq.answer ? pq.answer.ct : None
        header = V3{ flags: SLOT | REVEAL? | OFFER? | ANSWER?, pq_epoch: pq.epoch, pq_n: n,
                     pq_since: pq.my_since, answer_ct_hash: SHA-256(ct), offer, counter: seq | COUNTER_CAP_FLAG }
        olm = session.encrypt(header)
        out = Protected{ slot: (flags: KEM_CT?, pq.epoch, n, ct), mk, nonce, olm }
              // the caller seals: AEAD(mk, nonce, aad = its header bytes through the slot, olm_type ‖ olm_body)
        pq.send.ck = ck';  pq.send.n = n + 1;  pq.since_epoch += 1 (saturating)
    state.send_counter = seq + 1;  state.session = session.pickle()
```

### 17.4 Receiving

```
fn decrypt_protected(state, slot, aad, sealed, expected_type, parse_body) -> T:
    session or Internal;  pq = copy of state.pq
    if pq.epoch == 0 and pq.offer is None                                   -> Corrupt
    installing = None
    chain = copy of pq.recv[epoch == slot.epoch]
    if chain is None:
        if slot.epoch <= pq.epoch                                           -> TooOld
        if not (slot.kem_ct present and pq.offer is Some(o) and o.epoch == slot.epoch) -> Corrupt
        (ek, dk) = kem_keygen(o.seed);  ss = kem_decaps(dk, slot.kem_ct)
        th = th_rekey(state, our direction, slot.epoch, pq.th, ek, slot.kem_ct)
        installing = derive_epoch(role, pq.rk, ss, th, slot.epoch)
        chain = { slot.epoch, installing.recv_ck, next: 0, skipped: [] }
    (mk, nonce) = recv_slot(chain, slot.n)?                                 // Replay / TooOld
    pt = AEAD-open(mk, nonce, aad, sealed)  or Corrupt                      // olm_type ‖ olm_body
    plaintext = Olm decrypt on a session copy                               // as P§7.2 steps 2, 3
    h = InnerHeader::decode(plaintext) or Corrupt
    h.version == 3 and SLOT, else Corrupt
    chat id, identity keys (WrongChat);  direction (Corrupt)
    flag set and bit 63 clear, else Corrupt;  seq = h.counter & MASK
    h.pq_epoch == slot.epoch and h.pq_n == slot.n, else Corrupt
    h.pq_since <= seq and (pq.peer_since is None or == h.pq_since), else Corrupt
    ANSWER iff slot.kem_ct;  h.answer_ct_hash == SHA-256(slot.kem_ct), else Corrupt
    content type (Corrupt);  reveal rule (Corrupt);  value = parse_body(h.body)?
    epoch_after = installing ? slot.epoch : pq.epoch
    if OFFER: validate_public_key(h.offer_ek) or Corrupt;  h.offer_epoch <= epoch_after + 1, else Corrupt
    (highest, bitmap) = counters::accept(state.recv_highest, state.recv_seen_bitmap, seq)?
    // commit
    state.session, recv_highest, recv_seen_bitmap, reveal outcome  as today
    if installing: install(state, installing) with `chain` as its receiving chain    // deletes the seed
    else: store chain back
    pq.peer_since = h.pq_since;  pq.peer_capable = true
    if pq.answer is Some(a) and slot.epoch >= a.epoch: pq.answer = None
    pq.since_epoch += 1 (saturating);  prune(pq)
    if OFFER: apply_offer(state, h.offer_epoch, h.offer_ek)
    return value

fn decrypt_classical(state, olm_type, olm_body, expected_type, parse_body) -> T:
    if pq.born                                                              -> Unprotected
    P§7.2 steps 2..9a unchanged, with: versions 1, 2, 3 accepted; for 3 the classical rules of §5.5;
        bit 63 of the counter -> Corrupt;  seq and flag split
    if pq.peer_since is Some(s) and seq >= s                                -> Unprotected
    counter window on seq;  commit as today
    if flag: pq.peer_capable = true
    if OFFER: apply_offer(state, 1, h.offer_ek)

fn apply_offer(state, x, ek):                       // after the commit of the carrying message, same write
    if x <= pq.epoch: return
    if pq.offer is Some and role == Inviter: return                         // our offer wins
    pq.offer = None                                                         // wipes an accepter's own seed
    (ct, ss) = kem_encaps(ek, random(32))
    th = th_rekey(state, peer direction, x, pq.th, ek, ct)
    install(state, derive_epoch(role, pq.rk, ss, th, x))
    pq.answer = { epoch: x, ct }

fn prune(pq):
    newest first: for each receiving chain x older than the newest,
        if sum(next of every chain newer than x) >= PQ_WINDOW: drop x (wipe)
    while len(pq.recv) > PQ_MAX_RECV_EPOCHS: drop the oldest
```

### 17.5 Files, peek, safety

```
fn wrap_file_key(state, name, setup):
    body = file_key ‖ u16(len name) ‖ name
    match encrypt_payload(state, FileKeyEnvelope, body):
        Classical(m)  -> 0x04 chat-mode header as today
        Protected(p)  -> head = FUZZ 01 0A ‖ chunk_size ‖ nonce_prefix ‖ p.slot
                         sealed = AEAD(p.mk, p.nonce, aad = head, olm_type ‖ olm_body)
                         header = head ‖ u16(len sealed) ‖ sealed

fn unwrap_file_key(state, header):
    0x04 chat mode -> decrypt_classical(..., FileKeyEnvelope, parse file-key body)
    0x0A           -> decrypt_protected(slot, aad = header[0..h], sealed, FileKeyEnvelope, parse file-key body)

fn is_for_chat_protected(state, slot, aad, sealed) -> bool:          // read-only, copies only
    steps of decrypt_protected up to and including the AEAD-open; true iff it opens

fn safety_number(state):
    peer key or UnknownChat
    pq.bind present -> version 3 over (chat_id, low, high, bind);  else version 1 as today

fn safety_pictures(state):
    today's status logic;  when Ready: pq.born -> version 4 over (chat_id, low, high, bind, r);  else version 2
    // the reveal check of a born chat's accepter: commit_v4(chat_id, pq.commit_ctx, r) == state.pictures_commit;
    // every other chat keeps the version 2 check of today
```

---

## 18. Vectors and tests the builder must add

### 18.1 Vectors (`documents/security/vectors/`, generated through production paths, checked by `cargo test`)

Fixed inputs: the A and B accounts of the existing vectors; chat id `6f1e9b2c-…`; KEM seed `a1×64`;
encapsulation randomness `b2×32`; `r = 77×32`; re-key seed `c3×64`, re-key randomness `d4×32`.

| Vector | Pins |
|---|---|
| `mlkem768_kat` | `seed -> ek`, `(ek, m) -> (ct, ss)`, `decaps -> ss`, checked against the NIST ACVP ML-KEM-768 vectors for keyGen and encapDecap (at least one of each, stored with their source id) |
| `invitation_pq` | §5.1, 1419 bytes, real signature |
| `acceptance_pq` | §5.2 with the placeholder pre-key body, real ciphertext and signature |
| `pq_transcript_pairing`, `pq_transcript_rekey` | §4.3, inputs and the 64-byte results |
| `pq_epoch_secrets` | §4.4: `rk`, both chain keys, from fixed `rk_prev`, `ss`, `th` |
| `pq_chain_steps` | §4.5: `mk`, `nonce` for `n = 0, 1, 2` |
| `inner_header_pq_text`, `_pq_reveal`, `_pq_offer`, `_pq_answer`, `inner_header_classical_offer` | §5.5 |
| `message_protected`, `message_protected_answer` | §5.3 with a placeholder Olm body (as the `message` vector), real AEAD |
| `file_header_protected` | §5.4 |
| `safety_number_v3`, `safety_pictures_v4` | §11, including the commitment |
| `state_file_pq` (+ `.body.json`) | §12: a chat born protected, freshly accepted |

Every existing vector stays byte-identical. `state_file` (a version 1 body) is now built by a test-only
legacy constructor and additionally asserted to **load** and migrate. Each new vector is re-derived once
with an independent implementation (Python `hashlib`, `cryptography` HKDF, `pycryptodome` XChaCha20-Poly1305,
and a second ML-KEM implementation), as Appendix A of `PROTOCOL.md` requires.

### 18.2 Tests

Positive
- `pq::tests::pairing::new_chat_is_protected_from_the_first_message`
- `pq::tests::pairing::accepter_writes_before_the_inviter_completes`
- `pq::tests::upgrade::two_updated_devices_upgrade_in_three_messages`
- `pq::tests::upgrade::either_side_can_offer`
- `pq::tests::rekey::epoch_changes_after_the_threshold`
- `pq::tests::rekey::a_copied_state_stops_reading_after_a_rekey`
- `api::files::tests::pq::file_roundtrip_in_a_protected_chat`, `::kept_file_reopens`
- `api::formats::tests::pq::peek_finds_the_chat_of_a_protected_message_without_writing`

Negative and tamper
- `pq::tests::tamper::every_byte_of_a_protected_message` (each byte flipped: never accepted, state file byte-identical)
- `pq::tests::tamper::slot_header_epoch_index_flags`, `::kem_ct_swapped`, `::answer_hash_mismatch`
- `pq::tests::tamper::inner_slot_differs_from_outer` (re-wrapped under another index or epoch)
- `pq::tests::tamper::invalid_encapsulation_key_is_corrupt` (invitation and offer)
- `pq::tests::tamper::relabelled_types` (`0x08` as `0x06`, `0x09` as `0x02`, `0x07` as `0x03`, `0x0A` as `0x04`)
- `pq::tests::cross_chat::a_protected_blob_of_another_chat_is_corrupt`
- `formats::tests::pq::inner_v3_flag_rules` (every forbidden flag combination of §5.5)

Downgrade
- `pq::tests::downgrade::classical_message_in_a_born_chat_is_unprotected`
- `pq::tests::downgrade::classical_message_after_the_switch_point_is_unprotected`
- `pq::tests::downgrade::stale_classical_message_before_the_switch_point_opens`
- `pq::tests::downgrade::classical_acceptance_for_a_pq_invitation_is_unprotected`
- `pq::tests::downgrade::a_protected_device_never_emits_a_classical_blob`
- `pq::tests::downgrade::changed_pq_since_is_corrupt`
- `store::tests::pq::an_old_build_cannot_load_a_version_2_state` (asserts the version byte and that the 1.1.7 check refuses it)

Replay and order
- `pq::tests::replay::same_blob_twice_is_replay` (outer window), `::after_the_window_is_too_old`
- `pq::tests::order::sixty_three_behind_opens_sixty_four_does_not`
- `pq::tests::order::gap_over_two_thousand_is_too_old`
- `pq::tests::order::a_rejected_message_spends_no_outer_key_and_no_olm_key`

Tie-break, loss, overlap
- `pq::tests::rekey::simultaneous_offers_inviter_wins` (re-key and the epoch 1 upgrade)
- `pq::tests::rekey::lost_offer_is_repeated`, `::lost_answer_is_repeated`
- `pq::tests::rekey::answer_arrives_out_of_order` (index 3 of the new epoch opened first)
- `pq::tests::overlap::old_epoch_message_opens_until_64_newer`, `::dropped_epoch_is_too_old`
- `pq::tests::overlap::at_most_five_receiving_epochs`

Old-blob and old-state regression
- `vectors::committed_vectors_match` unchanged for all 27 existing vectors
- `store::tests::pq::published_1_1_7_states_load_and_migrate` (the `vectors/published_1_1_7` fixtures)
- `store::tests::pq::migration_strips_a_flag_an_old_build_stored`
- `counters::tests::an_old_window_accepts_a_flagged_counter` (the 1.1.7 `accept` function, unchanged, on `1 << 62 | n`)
- `pq::tests::compat::new_accepter_with_an_old_invitation_pairs_classically`
- `pq::tests::compat::classical_chat_with_an_old_partner_keeps_working` (a new device against the 1.1.7 message code path: inner version 1/2 only, no offer ever sent)
- `api::formats::tests::pq::old_types_still_peek_and_decode`

Safety
- `safety::tests::v3::differs_when_the_kem_key_or_ciphertext_is_swapped`
- `safety::tests::v4::commit_binds_the_kem_key`, `::one_guess_flow_with_a_substituted_key`
- `safety::tests::v3::upgraded_chat_switches_from_version_1_to_3`

---

## 19. Threat model delta and honest limits

For a reader who has not seen the app. Two people each run an app with no network access. They pair by
exchanging two text blobs, then send messages and files as blobs over any channel they like. An attacker
may record, change, replay, reorder or drop anything on that channel, now and forever.

**What the layer adds**

1. *Record now, decrypt later.* A recorder who one day breaks X25519 and Ed25519 learns nothing from a
   protected message or file: he would also need to break ML-KEM-768 (§4.7). This moves the residual risk
   "harvest-now-decrypt-later" (`THREAT_MODEL.md` §4.6, R22) from undefended to defended for protected
   messages.
2. *A broken ML-KEM costs nothing.* If ML-KEM falls and X25519 stands, every message is exactly as safe as
   it is today.
3. *A stronger outer check.* A protected blob carries a 16-byte tag over everything; Olm's 8-byte MAC
   (P§17.6) is now a second line, not the only one.
4. *Less in the clear.* Olm's per-chain ratchet key, a 32-byte value that links the messages of one chain,
   is no longer visible.
5. *Healing.* A copied device state stops opening new messages after the next re-key (§8.4), in addition to
   Olm's own healing.

**What it does not do**

1. **Messages sent before a chat was protected stay classical.** A recording of them can be opened by a
   future quantum computer, together with the first message in each direction after both apps were updated
   (§7.2). The app marks them.
2. **An upgraded chat's first key exchange is authenticated by classical cryptography only.** Safe against
   later decryption; not against an attacker who can break X25519 at the moment of the upgrade. Comparing the
   version 3 number afterwards closes it (§11.5). Chats born protected do not have this limit once the
   safety check was done.
3. **Metadata.** A protected blob shows a small epoch number, a message index, whether it carries key
   material, and its size. Message counts per epoch are visible to the channel; who talks to whom is
   whatever the channel shows. Local metadata is unchanged (P§10.5).
4. **Until the safety check, pairing is unauthenticated,** as today. Versions 3 and 4 make the check hold
   against an attacker who can forge Ed25519; they do not make people do it. The number's bound against a
   quantum collision search is stated in §11.3.
5. **Healing needs both people to write.** A re-key starts after 50 to 60 messages and completes with one
   message in each direction. Until then a copied state reads on, at the outer layer; a silent partner means
   no re-key.
6. **One ordering edge with a partner on an old app:** a message created before the sender's update and
   opened by the old app after a newer one is `TooOld` there (§7.1). Opened in order, nothing is lost.
7. **An attacker who can drop messages can delay the upgrade** of an existing chat by dropping the messages
   that carry the offer or the answer. The device that is still unprotected shows it.
8. **The vault's recovery box uses X25519** (§13). Local only; relevant to someone who has the device, the
   master password and a quantum computer.
9. **Implementation risk.** `libcrux-ml-kem` is formally verified but young (version 0.0.13), and its
   helper crates had aarch64 bugs in 2025 and 2026, all fixed in the pinned versions (§2). The known-answer
   tests of §18.1 on both architectures are a release condition.
10. **Bigger blobs.** Pairing blobs are about 1.9 and 2.1 thousand characters and lose their QR code (§15);
    a few messages around each re-key grow by 1.5 to 1.6 thousand characters.
11. **Unchanged limits:** local history is outside forward secrecy (P§17.3); no deniability claim; one
    device per person; no groups; a compromised operating system is out of scope.
12. **No going back to an older app** for a chat this build has written (§12.2).

Rows to add to `THREAT_MODEL.md` when the layer ships: T22 becomes "mitigated for protected messages";
new rows for the downgrade attempt (§7.4, mitigated), the live quantum attacker at pairing (§11.3, mitigated
by the safety check), the live quantum attacker at upgrade (§11.5, residual), the recovery box (§13,
residual).

---

## 20. Discrepancies found

Between the documents and the code on this branch. The code is the truth in each.

1. `PROTOCOL.md` §0 says `CoreError` has 14 variants, §13 says 13. The code has 14 (`error.rs`);
   `repo_facts.md` lists 13 Dart names and omits `newerVersion`, which the Dart enum has.
2. `PROTOCOL.md` §2 names blob types `0x01`–`0x05`; the code and §6.2 also have `0x06`.
3. `PROTOCOL.md` §15 and its line references name vodozemac 0.10.0, sha2 0.11.0, zeroize 1.9.0,
   ed25519-dalek 2.2.0, x25519-dalek 2.0.1, curve25519-dalek 4.1.3, and say `hkdf` is gone from the lock.
   The working tree's `Cargo.lock` (the update in progress) has vodozemac 0.11.2, sha2 0.11.3, zeroize 1.9.2,
   ed25519-dalek 3.0.0, x25519-dalek 3.0.0, curve25519-dalek 5.1.0, and `hkdf` 0.13.0 as a dependency of
   vodozemac. Olm's limits (40 keys, gap 2000, 5 chains) are the same in 0.11.2 (`receiver_chain.rs` lines
   31 and 50, `session/mod.rs` line 55, not 53).
4. `PROTOCOL.md` status line names the branch `agent/chat-harden-rust-crypto-core`.
5. `repo_facts.md` names the feature folder `lib/src/fuzzzy_seal/`; the code has `lib/src/fuzzzy_ink/`.
6. `THREAT_MODEL.md` §4.6 says the symmetric layers are not threatened and lists no local asymmetric use;
   the recovery box (`master.rs`) is X25519 (§13).
7. Not a contradiction but a property the documents do not state and this design depends on: an old build
   refuses every unknown inner version and content type as `Corrupt` and tolerates no unknown field, while
   its counter window accepts any larger counter (§5.6); and `ChatState` tolerates unknown JSON fields, so
   an older build would silently drop new state (§12.2).
8. The task brief assumed the upgrade offer could ride in "new inner-header kinds or versions" sent to any
   partner. The code shows an old app would refuse such a message outright (point 7), so the offer is sent
   only after the capability flag was seen.

---

## 21. Edits to `PROTOCOL.md` when this is implemented

§1 and §17.12 (the "no post-quantum" statements), §2 and §6.2 (type bytes), §3 (key table: KEM seed, root
key, chain keys), §4 and §6.3/§6.4 (pointers to `0x08`/`0x09`), §5 (versions 3 and 4), §7.1/§7.2 (inner
version 3, the counter flag, `Unprotected`), §8 (the outer window), §9 (`0x0A`), §10.3 (state version 2,
`pq`), §12 (this is type-byte and inner-version growth, not an envelope bump; the state body version is
bumped), §13 (nothing new crosses the bridge), §14 (outer forward secrecy and healing), §15 (the two
crates), Appendix A, B (15 variants), C (the constants of §3 here).
