# Fuzzzy Ink: the post-quantum layer, specification version 1

**Status:** normative design for the builder, revision 2 (after the independent review of 2026-12-21; §22
maps every finding to its resolution). It extends `PROTOCOL.md` (format version 1) and changes none of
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
- **Re-key:** about every 10 messages a fresh ML-KEM exchange replaces the outer keys (§8). Between re-keys a
  hash chain gives one key per message, deleted after use (§4.5); each message also carries a fresh random
  nonce, so a restored older state cannot repeat a key and nonce pair (§4.6).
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
| Wiping | private keys wiped on drop; intermediate values wiped; the callee wipes **its own** copy of a seed passed by value; the caller's copy and the returned shared secret (a plain `[u8; 32]`) are the caller's to wipe (§4.1) | `zeroize` feature |
| Rust | 1.88 (crate uses 1.98.1) | 1.89 |
| Licence | Apache-2.0 | Apache-2.0 OR MIT |

Features: `default-features = false` drops `std`, `rand`, the 512 and 1024 parameter sets; `mlkem768` only.
Not enabled: `kyber` (the unverified round-3 variant), `incremental`, `pqcp`, `codec`, `rand`. The build
script turns the NEON code on for every aarch64 build (no runtime check; NEON is mandatory there) and the
AVX2 code on for x86_64 behind a runtime CPU check. It honours the environment variables
`LIBCRUX_DISABLE_SIMD128`, `LIBCRUX_DISABLE_SIMD256`, `LIBCRUX_ENABLE_SIMD128`, `LIBCRUX_ENABLE_SIMD256`:
CI and release builds MUST leave all four unset (a CI step asserts it). Which SHA-3 code runs is decided by
the helper crates themselves, so the known-answer tests of §18.1 run on aarch64, on x86_64, once with both
`LIBCRUX_DISABLE_*` variables set (the portable path), and on armeabi-v7a if Android ships it.

**Advisories.** The local RustSec database (last commit 2026-12-20) holds no advisory for `libcrux-ml-kem`
or for `ml-kem`. It holds advisories for crates `libcrux-ml-kem` depends on, all patched below the versions
0.0.13 pins exactly: `libcrux-sha3` =0.0.13 (RUSTSEC-2026-0074 fixed in 0.0.8; -0207 and -0208 fixed in 0.0.10),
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

**Fallback** (coordinator default, owner may change): allowed **only if `libcrux-ml-kem` fails to build on a
shipping platform**, never for convenience. Then: `ml-kem = { version = "=0.3.8", default-features = false,
features = ["zeroize", "hazmat"] }` with `DecapsulationKey::from_seed` and
`EncapsulationKey::encapsulate_deterministic`. `hazmat` is required: the deterministic encapsulation the
production path uses (randomness drawn by this crate's own CSPRNG and passed in, §4.1) exists only behind
it, and without it the vectors of §18.1 could not go through the production path. Same bytes on the wire
(both implement FIPS 203); the choice is invisible to the protocol. The builder records the failing
platform and the build error in the receipt when taking it.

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
| `PQ_SUBCHAIN_LEN` | 1024 | outer indexes per sub-chain (§4.5) |
| `PQ_MAX_SUBCHAIN_JUMP` | 1024 | whole sub-chains one received message may jump (§10): about a million indexes |
| `PQ_MAX_RECV_EPOCHS` | 5 | receiving epochs kept per chat, equal to Olm's `MAX_RECEIVING_CHAINS` |
| `PQ_REKEY_AFTER_INVITER` / `PQ_REKEY_AFTER_ACCEPTER` | 10 / 12 | messages in an epoch before this device offers a re-key (§8.1; owner decision of 2026-12-23, 50 / 60 before) |
| `PQ_NONCE_LEN` | 24 | the random outer nonce carried in every slot header (§4.6) |
| `PQ_OFFER_RESEND` | 4 | a re-key offer rides on every 4th message until answered (§8.2) |
| `PQ_MAX_ANSWERED_KEYS` | 4 | keys of one epoch an answerer holds a derivation for, counting only answers it sent, until the offerer is heard on that epoch (§4.6) |
| domain strings | `FUZZZYINK_PQ_PAIRING_V1`, `FUZZZYINK_PQ_REKEY_V1`, `FUZZZYINK_PQ_EPOCH_V1`, `FUZZZYINK_PQ_STEP_V1`, `FUZZZYINK_PQ_SUBSEED_V1`, `FUZZZYINK_PQ_SUBCHAIN_V1`, `FUZZZYINK_SAFETY_NUMBER_V3`, `FUZZZYINK_SAFETY_PICTURES_V4`, `FUZZZYINK_PICTURES_COMMIT_V4` | ASCII, no terminator; a `0x00` byte follows where the formulas show one |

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
the crate).

Wiping, exactly (read in `libcrux-ml-kem-0.0.13/src/mlkem768.rs` and `types.rs`): `generate_key_pair` and
`encapsulate` take their randomness **by value** and wipe that copy only; a `[u8; N]` is `Copy`, so the
caller's bytes stay where they were. The returned shared secret is a plain `[u8; 32]` with no wiping. So:

- `seed` and `m` are held in `Zeroizing<[u8; N]>` and passed as `*seed` / `*m` (one transient copy, wiped by
  the callee);
- the shared secret is moved into `Zeroizing<[u8; 32]>` in the same statement as the call
  (`let ss = Zeroizing::new(decapsulate(..))`; for `encapsulate`, destructure and wrap on the next line with
  nothing in between);
- `hkdf` 0.13's `Hkdf` object holds the pseudo-random key (as sensitive as `ms`) and does not wipe it: it is
  created, used for one `expand` and dropped inside one small function (`pq::kdf`), never stored or returned.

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
out      = KDF( salt = none, ikm = ck_n, info = "FUZZZYINK_PQ_STEP_V1", L = 64 )
ck_{n+1} = out[ 0..32]
mk_n     = out[32..64]      AEAD key of message n
```

`ck_n` is overwritten by `ck_{n+1}`; `mk_n` is used for exactly one AEAD call and wiped. The
index `n` is a `u32` starting at 0 in every epoch and direction; a sender whose `n` would pass `u32::MAX` is
`Internal`.

**Sub-chains** (security analysis round 1). The indexes of one direction of one epoch are cut into sub-chains
of `PQ_SUBCHAIN_LEN` (1024). Sub-chain 0 starts at `ck_0` as above; every later one starts at a head drawn
from a second, forward-only chain of seeds:

```
seed_1            = KDF( salt = none, ikm = ck_0,   info = "FUZZZYINK_PQ_SUBSEED_V1",  L = 32 )   // when the chain is made
out               = KDF( salt = none, ikm = seed_s, info = "FUZZZYINK_PQ_SUBCHAIN_V1", L = 64 )
ck_{s·1024}       = out[ 0..32]      head of sub-chain s (replaces the step result at that index)
seed_{s+1}        = out[32..64]
```

Within a sub-chain, keys step exactly as above, so the keys of indexes 0 to 1023 are unchanged. A chain stores
`ck` at its position and the seed of the **next** sub-chain (`seed` in `PqSendChain` and `PqRecvChain`); on
reaching an index that starts a sub-chain it moves to the head and the following seed at once, so the old seed
is gone. Why: before, the only way to the key of index `n` was `n − next` steps from the receiver's position,
so a receiver more than 2000 behind (`PQ_MAX_GAP`, a work bound on input that is not yet authenticated) could
never catch up in that epoch, while the sender's index only grew; with an offer or an answer out, the epoch
then never changed and that direction stopped for good, even where Olm itself had recovered. Now a receiver
jumps a whole sub-chain in one step (§10). Forward secrecy is kept: a copy of the state holds `ck` and the
next seed, from which only later keys follow; `seed_1` is drawn from `ck_0`, which is overwritten at the first
step. Vector `pq_subchains`.

### 4.6 The outer AEAD

```
nonce  = 24 bytes from the OS CSPRNG, drawn per message, carried in the slot header
sealed = AEAD( key = mk_n, nonce = nonce, aad = AAD, plaintext = olm_type (1) ‖ olm_body )
```

`olm_type ‖ olm_body` is exactly the payload of a classical `0x03` message (P§6.5). `AAD` is every byte of
the blob or container header from offset 0 through the end of the **slot header** (`flags ‖ epoch ‖ n ‖
nonce ‖ [kem_ct]`): §5.3 for a message, §5.4 for a file. The type byte is inside the AAD, so a protected
message cannot be re-labelled as a file key or the reverse.

**Why the nonce is random and not derived** (review finding S3). In normal operation each `mk_n` seals one
plaintext and any fixed nonce would do. But a state file can be put back: a desktop restore, a Finder or
Time Machine copy, a virtual machine snapshot (phones exclude the app from backups, `THREAT_MODEL.md` §2.8).
The device then sends again from an older chain position and reuses `mk_n` for a different plaintext. With a
derived nonce that would repeat a key and nonce pair: the XOR of two Olm ciphertexts would leak and the
Poly1305 key would repeat, making that index forgeable, in exactly the situation where Olm also reuses its
keys and the outer layer should be the one standing. With a fresh 192-bit random nonce per message the pair
never repeats (XChaCha20-Poly1305 derives its stream and its one-time Poly1305 key from key and nonce
together), so a rolled-back sender leaks nothing at the outer layer. Cost: 24 bytes per message. What a
rollback still does: the receiver has already used those indexes and answers `Replay` until the sender has
passed them, as Olm does today.

**A rollback across an own re-key offer** (security analysis rounds 1 and 2). A device whose state is put
back to before it sent an offer for epoch `x` has lost that offer's seed; at its next send it draws a new seed
for the same `x`. The partner had answered the first offer (installed `x`, its answer still out) and, without
a rule for it, would ignore an offer for an epoch it has. The rolled-back device could then never open the
partner's messages (they carry the first answer), and since the partner never offers while its answer is
pending, re-keying would stop for good, with Olm alone recovering. So the answerer keeps, **from its answer
until it has accepted the offerer's first message on epoch `x`** (the commit that drops the pending answer,
§8.2) or installs the next epoch, a record `answered = { x, SHA-256(ek), rk_{x−1}, th_{x−1}, aside }`, and
answers an authenticated offer for exactly its current epoch `x` with **another** key again: it encapsulates
to the new key and derives `x` from the same `rk_{x−1}`, `th_{x−1}`.

One message cannot tell the answerer which key the offerer still holds: a message the offerer wrote *before*
the restore can arrive after one written after it, and it carries the lost key. So nothing is thrown away
while the question is open (round 2; the first repair replaced the epoch outright, and a late message with
the first key then switched the answerer to a key nobody holds, for good):

- The derivation the new answer replaces (its `rk`, `th`, both chains exactly as they stand, the ciphertext,
  the key's hash) is **set aside** in `answered.aside`, not wiped — if its answer was sent, that is, if this
  device sent at least one message under it (its sending chain has moved off index 0). An answer that never
  left the device reached nobody, so nobody can hold its derivation: it is wiped instead, in use or aside
  (security analysis round 3; an offer for its key later is answered afresh). So only answers that went out
  take a place. At most `PQ_MAX_ANSWERED_KEYS` = 4 of those are held for one epoch (one in use, three
  aside); when four are held a further key is not answered. None of the four is ever replaced by a newer
  one: the offerer may have installed any of them and then offers no more, so dropping it would stop both
  directions with nothing left to repair them.
- An offer naming a key whose derivation is aside **brings that derivation back as it stood**: no new
  encapsulation, the same ciphertext, no outer index used twice. The one in use goes aside.
- **The offerer's first message on epoch `x` settles it.** It is tried on the receiving chain in use and
  then on the ones aside (§9.2 check 6); the derivation that opens it — and passes every later check — is
  the one the offerer installed. In that commit it becomes the one in use, and the pending answer, the record
  and everything aside are wiped. From then on an offer for `x` is ignored, whatever key it carries: the
  switch is one-way.
- For `x = 1` the number (`bind`) is the transcript of the derivation in use; whenever that changes, a quantum
  check made on another number is withdrawn.

Messages the answerer sent under a derivation the offerer does not hold stay unreadable to the offerer, which
never had (or no longer has) that seed. While the answer is out the answerer follows the newest offered key,
which converges as long as the offerer is still offering; once the offerer has installed, its first message
decides.

What this means against someone who holds a **copy of the offerer's state from before its offer** and can get
a message opened by the answerer (an authenticated offer needs the Olm session and the previous outer chain,
so nobody else can cause any of this): such a copy can make the answerer derive the epoch for a key of its
own, and then reads the outer layer of what the answerer sends — it regains the epoch, it does not merely
disrupt the chat. Before the offerer has been heard on the new epoch this cannot be told apart from an honest
restore and is not prevented; it ends when the honest offerer's next offer or first message on the epoch
arrives (the answerer goes back to the derivation kept for the honest key, or answers the honest key afresh
if that answer had never been sent, and the copy is out again), with two exceptions. (1) The copy's own
message on the epoch is accepted first: the copy holds the epoch and the honest device is locked out until
the chat is paired again. (2) The copy gets **four** own offers opened and the answerer sends at least one
message after each, all before the answerer has sent a message under its answer to the honest key: the four
places are taken, the honest offerer's next offer is not answered, the answerer's direction stops and the
copy follows the outer layer of what the answerer sends without writing on the epoch itself; the chat is
paired again (round 3; offers alone, with nothing sent between them, take no place). An honest offer that
the answerer has opened and answered, but has not yet written a message under, does not protect: that answer
reached nobody, so the copy's first offer wipes it. An answer the answerer has written to keeps its place and
the honest offer brings it back. Both need a copy from the **same** epoch as the offer: an offer is accepted
only for the epoch after the one its message is written on (§8.2, §9.2 check 8), so a copy from an earlier
epoch cannot offer at all. After the offerer has been heard on the epoch no offer changes it (before round 2
the record lived for the whole epoch, so the copy could take the epoch over at any time). Olm alone gives the
same attacker the same window for (1).

What this does not cover: a rollback past a whole round trip of Olm (the rolled-back device then starts an
Olm chain from an outdated ratchet key, and Olm itself fails both ways), which includes every rollback of the
offerer to before its offer once the answerer has heard it on the new epoch — nothing is lost by dropping the
record there; a rollback of the **answering** device across its answer (§19 limit 14); more than four keys
of one epoch whose answers were sent. Those chats are paired again, as a classical chat would be. Tests: `pq::tests::rollback::*`,
`pq::tests::reanswer::*`. The nonce is in the AAD only as a matter of form: it is an AEAD
input and any change to it fails the tag.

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
   layer cannot complete a re-key; a passive attacker who copied the state loses access at the next re-key
   (§8.4). Against a copy that can also get messages opened, the re-key is complete for the answerer only
   when it has accepted the offerer's first message on the new epoch (§4.6).

This is a cascade of two independently keyed layers plus a transcript binding, not a KDF combiner over two
shared secrets. A combiner would need a secret out of vodozemac, which it does not expose, and would make
the outer layer depend on Olm.

### 4.8 Deletion

| Secret | Deleted |
|---|---|
| `ss_e`, `ms_e`, the expanded decapsulation key | at the end of the call that used them |
| the offer's 64-byte seed | when the answer installs the epoch, or when the offer loses the tie-break (§8.3) |
| the inviter's pairing seed | when `complete_handshake` succeeds, or the invitation is regenerated, or the chat is deleted |
| `mk_n` | after the one AEAD call; a skipped key when it is used or leaves the window (§10) |
| a sending chain key | when the next epoch is installed |
| a receiving chain and its skipped keys | by the overlap rule of §8.5 |
| `rk_e` | replaced by `rk_{e+1}` |
| `rk_{e−1}` and `th_{e−1}` of an epoch this device answered, and every derivation of that epoch set aside (`answered`, §4.6) | when a message of the offerer on that epoch is accepted (with the pending answer), or the next epoch is installed |

Every deletion is part of the same atomic state write as the event that causes it (P§10.3,
save-before-return).

**Working copies** (review finding M4). `PqState` is neither `Debug` nor `Clone`. The receive path works on
a copy made by `PqState::try_clone_zeroizing(&self) -> Result<PqState, CoreError>`: built **field by field**
(arrays copied, each `Vec<u8>` cloned into an exactly sized buffer), never through a `serde_json` round trip
of the struct (which grows buffers and leaves unwiped pieces of keys on the heap, the pitfall
`state::serialize_exact` exists for). The copy is a `ZeroizeOnDrop` value, so it is wiped on every exit,
error paths included. On success the copy **replaces** `state.pq` (the old value is dropped and wiped); on
any failure `state.pq` was never touched.

**No growing buffers holding keys** (security analysis round 1). A `Vec` that grows frees its old buffer
without wiping it, and `Zeroize` on a `Vec` reaches only its current buffer. So every list that holds key
material is created at its largest size and never grows: `recv` with room for 6 chains (5 kept, one being
installed before the prune), each `skipped` with room for 64 keys (the window; keys leaving the window are
dropped before new ones are added), in new states, in working copies and when a state file is parsed. Parsing
uses bounded deserialisers (`pq::secret_serde`) for `recv`, `skipped`, `pairing_seed` and `offer.seed` that
fill a buffer reserved at its final size and refuse longer input (`Corrupt`), instead of serde's default,
which starts at capacity 0 and doubles. The store's state cache holds boxed states, so a resize of the map
moves pointers only. Tests: `pq::tests::memory::*` record every heap block freed during a load, a receive
and a cache fill and close (a test allocator copies each block before the system allocator gets it back) and
search them for the seeds, chain keys, skipped keys and history keys.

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
| 15..39 | 24 | `nonce` | random per message (§4.6) |
| 39..1127 | 1088 | `kem_ct` | only when `KEM_CT` is set: the answer that created `epoch` (§8.2) |
| h.. | ≥ 18 | `sealed` | §4.6; `h = 39`, or `1127` with a ciphertext. AAD = bytes `0..h` |

Bytes 6 up to `h` are the **slot header**. Fewer than 18 bytes of `sealed` (one type byte, one body byte, the
tag) is `Corrupt`. In the clear: the epoch number, the index, a random nonce, and whether a ciphertext is attached. Not in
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
| 38..62 | 24 | `nonce` | as §5.3 |
| 62..1150 | 1088 | `kem_ct` | only when `KEM_CT` is set |
| h..h+2 | 2 | `sealed_len` | `u16`, 18..=65535; `h = 62` or `1150` |
| h+2.. | `sealed_len` | `sealed` | §4.6 with AAD = bytes `0..h`; its plaintext is the Olm message whose inner header has content type `0x02` and the file-key body of P§7.3 |

`header_len = h + 2 + sealed_len`. The longest header read becomes 66 687 bytes (`1150 + 2 + 65 535`). The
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
opens **after** a flagged one is `TooOld` on the old app. Messages opened in order are unaffected.

The side effect cannot be avoided with a flag in the counter (any value the old window reads as newer than
every unflagged one pushes the unflagged ones out of it), and the old decoder tolerates no other new field;
the only other carrier would be the user's own text, which would then show in the old app. **But the refused
message is not lost.** The old app ran its Olm step on a copy and wrote nothing, so the message's Olm key is
still in its state. When that app is updated, the migration of §12.3 removes the flag from its stored
`recv_highest`, and the message opens if it is within 63 counters of the newest one accepted and within
Olm's 40 keys per chain. Neither app keeps the refused blob: the published app cannot be changed and stores
nothing about a message it refused, and its words for `TooOld` stay "Too old to open. Ask {name} to lock it
again." So the message opens after the update only if the person still has the original text or `.fuzz` file
in the channel it arrived through, and opens it again there. The release notes say so. Test:
`store::tests::pq::a_pre_update_message_refused_by_the_old_app_opens_after_it_updates`.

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

Between the first and the second row the device's own messages are protected and the partner's may still
arrive classical, for as long as the partner has not opened an answer (forever, if someone drops them). The
status the app shows for that stretch is `SendingProtected`, never `Protected` (§16).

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

Each device counts `since_epoch`, exactly: **protected messages it sent, plus protected messages it accepted
whose outer epoch equals its current epoch.** A classical message (a stale one accepted under §7.4) does not
count; a protected message of an older epoch does not count; `install` sets it to 0, and the message that
caused the install (the one carrying the answer, or the one carrying the offer) is not counted in the new
epoch. The count saturates at `u32::MAX`. When the device sends a message and all of these hold, it creates
an offer for `epoch + 1`:

- `since_epoch ≥ PQ_REKEY_AFTER_INVITER` (10) for the inviter, `≥ PQ_REKEY_AFTER_ACCEPTER` (12) for the
  accepter (the two counts move together, so equal thresholds would make both sides offer at once every
  time; two apart, they cross only when the accepter writes past 12 before the inviter's offer reaches it,
  which §8.3 settles);
- it has no offer outstanding and no answer pending;
- `epoch < u32::MAX`.

There is no clock in the rule: the core has none, and a device clock is not an input an attacker should be
able to steer.

**The thresholds are the owner's decision of 2026-12-23** ("50 encrypted messages are too much"); they were
50 / 60 before. The trade-off, written out: against an attacker with a quantum computer Olm's own healing
counts for nothing, so this re-key is the only healing, and a copied state now reads at most about a dozen
further messages instead of fifty to sixty. The price is size. A message that carries an offer or an answer
is about 1.4 kB instead of about 0.26 kB (§15), an offer rides on one message (and every 4th until
answered), and the answerer repeats its 1088-byte ciphertext on every message until the offerer writes back
(§8.2), so the cost depends on how the two take turns. Measured on 100 messages of the text `hello`
(`pq::tests::measure::rekey_cost_per_100_messages`; without any re-key they are 26.4 kB together):

| How the two write | Re-keys in 100 messages | Messages carrying key material | Extra, 10 / 12 | Extra, 50 / 60 |
|---|---|---|---|---|
| strictly taking turns | 8 | 16 | 18.4 kB (184 bytes a message on average) | 2.3 kB |
| three in a row each | 8 | 30 | 34.1 kB (341 a message) | 4.5 kB |
| eight in a row each | 6 | 50 | 56.4 kB (564 a message) | 11.3 kB |

As `Fuzz/` text that is 24.6, 45.5 and 75.2 thousand characters more per 100 messages. A message that
carries key material is too long for a QR code (§15), so between one message in six and one in two is
shared as a link, text or file only. The blobs that carry key material are visibly larger, so someone
watching the channel sees when a re-key runs at any threshold (§19.3).

**Re-checked for 10 / 12** (nothing else in the layer depended on the old numbers):

- *Simultaneous offers* (§8.3) were rare with thresholds ten apart and are ordinary with two: when both
  write five messages before either reads, both have an offer out in about one round in three. The
  inviter's offer wins as before, every message opens, and the two are on one epoch again within a message
  each way (`pq::tests::rekey::crossing_messages_at_the_real_thresholds_converge`).
- *Overlap* (§8.5): five epochs can now pass inside the 64-counter window, so the five-epoch rule could in
  principle be the first limit. It is not: Olm drops the message's chain first, with the layer still holding
  its epoch (`pq::tests::overlap::a_late_message_is_lost_to_olms_five_chains_before_the_five_epoch_rule`).
- *The four held answers* (§4.6) and the resend of an offer on every 4th message count keys and messages of
  one epoch, not messages between re-keys; unchanged.
- *Sub-chains* (§4.5): `n` starts at 0 in every epoch, so a shorter epoch only makes a jump over a
  sub-chain rarer; unchanged.
- *Counters* (§8.6): `epoch` is a `u32` and now grows five times faster; at one re-key per ten messages it
  is still about 43 thousand million messages away, and a device at the top stops offering instead of
  wrapping. `since_epoch` saturates. The per-direction message counter is not touched by a re-key.
- *State size* (§12.4): the worst case counts five receiving chains whatever the threshold; unchanged.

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
  O sends in epoch e+1 from now on                      drops the pending answer and `answered`
```

- **Install** is always followed by the pruning of §8.5 in the same write (§17.1). It means, in one write:
  `epoch = e+1`; the sending chain becomes `ck_{e+1}` of this device's
  direction at `n = 0` (the old sending chain key is wiped); a receiving chain for `e+1` is added;
  `rk`, `th` are replaced; `since_epoch = 0`; `my_since` is set if it was empty; for `e+1 = 1`, `bind = th_1`.
- **An offer is one key.** A device never makes a second key for the same epoch: the seed stays until the
  epoch is installed or the offer loses the tie-break.
- **Receiving an offer for epoch `x`** (after the message carrying it passed every check):

| Case | Action |
|---|---|
| `x = epoch`, this device's answer for `x` is still out (`answered` and the pending answer exist), and the key is another than the one in use: its derivation is aside | bring that derivation back as it stood, set the one in use aside (§4.6) |
| the same, a key not seen before | wipe every derivation of `x` whose answer was never sent; then, if fewer than 4 are held, set the one in use aside (if it is still there) and answer again (§4.6): the partner lost its seed |
| `x ≤ epoch` otherwise | ignore: a repeat of the offer in use, a new key while four sent answers are held, an offer for an epoch the partner was already heard on, or a stale one |
| `x = epoch + 1`, this device has its own offer out, and it is the **inviter** | ignore (§8.3) |
| `x = epoch + 1` otherwise | drop an own offer if there is one; encapsulate; install; set the pending answer |
| `x > epoch + 1` | the message is `Corrupt` (checked before the commit): an honest partner is never two epochs ahead |

Before any of these, in the checks of the carrying message (§9.2 check 8): **`x` is exactly the epoch of the
carrying message plus one**, else the message is `Corrupt`. A device writing on epoch `e` only ever offers
`e + 1` (§8.1), so an offer for any other epoch is not an honest one; without this rule a copy of the
partner's state from an earlier epoch, still able to write on that epoch's chains, could offer the partner's
*next* epoch (security analysis round 3). A classical message carries only the offer for epoch 1 (§5.5).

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
(accepter); a device that answered has that epoch installed and, once it has heard the offerer on it, treats
every offer for it as stale (until then §4.6 applies, which never makes it an offerer); a device
never offers while its answer is pending, so the partner is never more than one epoch behind when an offer
is made. Test: `pq::tests::rekey::simultaneous_offers_inviter_wins`.

### 8.4 What a re-key heals

Someone who copied a device's state (and can open it, P§14.3) holds the current outer chain keys, `rk_e`, and
**any seed that was in the state at that moment**. Healing completes at the first re-key whose **offer was
created after the copy was taken**: its shared secret never left the two devices' memories, and the copy
cannot derive that epoch's `ms`. This holds whichever side was copied, as long as the attacker only listens.

A copy that contains an outstanding offer also reads the epoch that offer creates: the answer's ciphertext
travels in the clear (§5.3), the copy holds the seed, so the copier decapsulates like the device does. The
same holds for a copy of an inviter's state taken while its invitation is pending (`pairing_seed`): epoch 1
of that chat is readable to the copier. An offer can wait a long time (an upgrade offer until the partner
writes back), so "the next re-key heals" is true only when no offer was out at the time of the copy;
otherwise it is the one after. Tests: `pq::tests::rekey::a_copied_state_stops_reading_after_the_next_fresh_rekey`,
`pq::tests::rekey::a_copy_with_an_outstanding_offer_reads_one_more_epoch`. It needs one message in each direction after the trigger; a one-sided monologue
cannot re-key (the same limit Olm's own ratchet has, P§17.14). An attacker who copied the state and also
*replaces* messages can stay in the middle, as with any ratchet.

A copier who can also get **one message opened** by the partner is between the two: with a copy of the
offerer's state from before its offer it can have the epoch derived for a key of its own while the answer is
still out, and then follows the outer layer (not Olm, once Olm has moved on) until the honest offerer is heard
again, or for good if its own message on the epoch is accepted first, or if four of its offers were each
answered and written to before the answerer has written a message under its answer to the honest key (an
honest offer answered but not yet written to does not protect, §4.6). For the answerer, healing against
such a copier completes when it has accepted the offerer's first message on the new epoch; from then on the
epoch's key cannot be changed. Tests: `pq::tests::reanswer::an_old_copy_*`.

### 8.5 Overlap: how long an old epoch can still be opened

A device keeps one sending chain (the newest epoch) and several receiving chains. Pruning is the **last
step** of every accepted message's commit, after an offer carried by that message was applied (which may
have added a chain), and of every `install`. So no state is ever written with more than five receiving
chains, which is also the load invariant of §12.1 (review finding M1: with the order reversed, a chat where
one side writes about once per epoch would write six chains and be refused at the next unlock). It prunes in
this order:

1. a receiving chain of epoch `x` is dropped when the receiving chains of all newer epochs together have
   advanced by at least `PQ_WINDOW` (64) indexes (`Σ next ≥ 64`, §10);
2. if more than `PQ_MAX_RECV_EPOCHS` (5) remain, the oldest are dropped.

Rule 1 loses nothing: the partner numbers its messages with one counter across epochs, so once 64 newer
messages were accepted, any message of epoch `x` is more than 63 counters behind and P§8.2 would answer
`TooOld` anyway. Rule 2 loses nothing in practice: each epoch change needs the partner to send after
receiving, which moves Olm to a new chain, and Olm keeps 5 chains. With a re-key every 10 to 12 messages
rule 2 can come before rule 1, but not before Olm's own limit (§8.1, re-check; pinned by a test). A message of a dropped epoch is `TooOld`.

### 8.6 Limits

`epoch` and `n` are `u32`. With a re-key every 10 to 12 messages neither is reachable (`epoch` after about
43 thousand million messages); a sender at
`n = u32::MAX` answers `Internal` and a device at `epoch = u32::MAX` stops offering.

---

## 9. Sending and receiving

### 9.1 Sending (`encrypt_payload`, for text and for a file key)

1. The chat must have a session and a peer key (`Internal` otherwise). `seq = send_counter`.
2. `epoch = 0`: build a classical message exactly as today, with `counter = seq | COUNTER_CAP_FLAG`. If
   `peer_capable`, create the offer if there is none (seed in state) and use inner version 3 with `OFFER`
   (and `REVEAL` for an inviter with a pictures secret); otherwise inner version 1 or 2.
3. `epoch ≥ 1`: decide the offer (§8.1, §8.2 resend rule), take `mk` for the sending chain's `n`, draw a
   random 24-byte `nonce`,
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
| 6 | The outer AEAD opens with AAD = the received header bytes. If checks 5 or 6 fail on the chain in use, the message is of the epoch this device answered, and derivations of that epoch are set aside (§4.6): checks 5 and 6 on each of their receiving chains; the first that opens is used from here on (on the working copy) | the first chain's error (`Replay` / `TooOld` / `Corrupt`) |
| 7 | `olm_type` known, body parses, **Olm decrypt** on a copy of the session | `Corrupt`; `Replay` / `TooOld` / `Corrupt` as P§7.2 step 3 |
| 8 | Inner header: version 3 with `SLOT`; chat id (`WrongChat`); both identity keys in constant time (`WrongChat`); the peer's direction; counter flag set; `pq_epoch` and `pq_n` equal the outer ones; `pq_since ≤ seq` and equal to a stored `peer_since`; `ANSWER` present exactly with `KEM_CT` and its hash equal to `SHA-256(kem_ct)`; the expected content type; the body parses; the reveal rule of P§7.2 step 9a; an offer's key valid, its epoch equal to `slot.epoch + 1` and not above (the epoch after this message) + 1 | `Corrupt` unless named |
| 9 | The per-direction counter window accepts `seq` (P§8.2) | `Replay` / `TooOld` |
| 10 | Commit in one write: the Olm session, the counter window, the reveal outcome, the receiving chain, a newly installed epoch (and the deleted seed), `peer_since`, `peer_capable`, a dropped pending answer and `answered` record (with a derivation chosen in check 6 now the one in use, §4.6), `since_epoch` (§8.1), then the offer of §8.2 if the message carried one, and **last** the pruning of §8.5 | `Io` |

A blob of another chat dies at check 4 or 6. A genuine replay is `Replay` at check 5.

Checks 4 and 5 answer `TooOld` and `Replay` from the clear header, before anything is authenticated: a blob
whose header was altered in transit can read "too old" or "already opened" instead of `Corrupt`. Olm has the
same property today (its chain index is in the clear). Nothing is accepted or written in either case; the
texts the app shows for these two errors must not promise that the blob was genuine.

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
id the app passes: a chat matches when the outer AEAD opens. Nothing is written and no Olm step runs.

**Already opened** (security analysis round 1). An opened protected blob's key is gone and its outer header
names no chat, so checks 2 to 6 can no longer place it. Each chat therefore keeps `opened`, the fingerprints
of the last 64 protected blobs it accepted:

```
fingerprint = SHA-256( "FUZZZYINK_PQ_OPENED_V1" ‖ 0x00 ‖ u32(len aad) ‖ aad ‖ sealed )[0..16]
```

(`aad` = the header through the slot, `sealed` = the sealed part with its tag), added in the commit of every
accepted protected message or file header. Peek answers the first chat whose outer layer opens, or else the
first chat that holds the blob's fingerprint: the receive there answers `Replay` (or `TooOld`), which the app
shows as "already opened". Only bytes that passed every check are ever remembered, so a match is
authenticated by that earlier acceptance; a changed header or tag does not match.

**Unplaced** (security analysis round 1). When no chat is named, `Peek.unplaced` carries what the clear
header alone said for the given chats: `Replay` if any chat has that index already used, else `TooOld` if
any has it too old (an epoch dropped, behind the window, more than `PQ_MAX_SUBCHAIN_JUMP` sub-chains ahead),
else none. This is never authenticated: any well-formed protected blob, another person's included, can read
so (a fresh chat's small indexes are "used" in every chat that has read as many). The app therefore uses it
only to choose neutral wording ("too old or already opened here, or not for this phone") instead of
"damaged", and keeps "damaged" for `unplaced` none and for blobs that do not decode (§9.2: the texts must not
promise that the blob was genuine). The app's own history-row lookup for texts stays as it was.

---

## 10. The outer index window

Per receiving chain: `ck` standing at index `next`, and `skipped`, a map from index to `mk` (32 bytes) for
indexes below `next` that were derived and not yet used. The nonce comes from the message's slot header.

```
recv_slot(chain, n):
  if n >= chain.next:
      low   = max(chain.next, n + 1 − PQ_WINDOW)                     // the first index whose key is kept
      jumps = low / PQ_SUBCHAIN_LEN − chain.next / PQ_SUBCHAIN_LEN
      if jumps > PQ_MAX_SUBCHAIN_JUMP                     -> TooOld
      drop (wipe) every skipped[i] with n − i >= PQ_WINDOW
      repeat jumps times: (ck, seed) = (head, next seed) of seed  // whole sub-chains, one step each
      position = jumps > 0 ? low − low mod PQ_SUBCHAIN_LEN : chain.next
      while position < low: step ck, wipe the key              // at most 1023 steps
      for i in position ..= n:
          (ck, mk_i) = step(ck);  at a sub-chain start move to its head
          if i == n: use mk_i  else: skipped[i] = mk_i             // only the last 63 before n
      chain.next = n + 1
  else:
      if chain.next − 1 − n >= PQ_WINDOW                  -> TooOld
      if skipped has n: use and remove it
      else                                                -> Replay
```

The window is the counter window of P§8.2 applied to the outer index, so the outer layer never refuses a
message the inner rules would accept, and holds a key no longer than they would. At most 63 skipped keys per
chain, 5 chains. The work for one received header, before anything is authenticated, is at most
`PQ_MAX_SUBCHAIN_JUMP + PQ_SUBCHAIN_LEN + PQ_WINDOW` (about 2 100) KDF steps, as before about 2 000. A run of
more than about a million lost messages in one epoch (more than 1024 sub-chains) still stops that direction;
the chat is then paired again. Olm keeps its own gap of 2000 per Olm chain, which it gets past once the
sender's Olm ratchet moves on (after a reply). Tests: `pq::tests::gap::*`, `pq::tests::order::*`.

---

## 11. The safety check

### 11.1 Version 3: the safety number of a protected chat

```
low, high = sort_lexicographic(A_ed25519, B_ed25519)                              // as P§5.1
digest    = SHA-512( "FUZZZYINK_SAFETY_NUMBER_V3" ‖ 0x00 ‖ chat_id ‖ 0x00 ‖ low ‖ high ‖ bind )
```

then the 12 groups of P§5.1. `bind` is the 64-byte `th_1` of the chat: the pairing transcript for a chat
born protected, the upgrade transcript for an upgraded chat. `safety_number` answers version 3 when the
state holds `bind`, version 1 otherwise. The version is shown under the digits as today.

**When the two phones show different versions** the app must not simply say "send a message and compare
again" (review finding S2). A live quantum attacker can turn A's `0x08` invitation into a re-signed `0x06`
towards B and answer A with a `0x09` of his own in B's name: A then has a chat born protected (version 3 at
once), B a classical chat (version 1) that the attacker never lets upgrade. The rule, by what this device
knows:

| This device's chat | Text under the digits |
|---|---|
| born protected (`from_start`) | "Your partner's phone must also show version 3. If it shows version 1, do not mark this chat as checked: someone may be in between. Remove the chat and pair again." |
| upgraded, version 3 | "If your partner's phone still shows version 1, it has not finished the upgrade: exchange a message each way and compare again. Mark it checked only when both show version 3 and the same digits." |
| classical, version 1 | as today; if the partner's phone shows version 3, "your partner's phone is ahead: update Fuzzzy Ink, or exchange a message each way, then compare again" |

In every case a check counts only when both phones show the **same version** and the same digits; the core
enforces its half through the `version` argument of `mark_verified` (§12.1). The pictures already resist the
attack above (B's pictures are version 2 under the attacker's own `r` and match A's version 4 pictures with
probability 2⁻³²); the pictures screen shows its version next to the pictures all the same, with the same
"both must show the same version" line.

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
it (`verified_pq`, §12.1), and only when the digits compared were the version 3 ones (`mark_verified` is
told the version on the screen, §12.1). A check made before the upgrade stays valid for what it covered (the
identity keys). Coordinator default, owner may change: the app offers "Compare the new number to confirm the
quantum protection" **once**, when the chat first shows version 3, as a dismissible note; it does not
repeat it. The offer stays reachable from the chat's safety screen.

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
    pub send: Option<PqSendChain>,         // { epoch: u32, ck: [u8; 32], n: u32, seed: [u8; 32] }
    pub recv: Vec<PqRecvChain>,            // ascending epoch; { epoch, ck, next: u32, skipped: Vec<(u32, [u8; 32])>, seed: [u8; 32] }
    pub since_epoch: u32,                  // §8.1
    pub my_since: Option<u64>,             // §7.4
    pub peer_since: Option<u64>,           // §7.4
    pub pairing_seed: Option<Vec<u8>>,     // 64: inviter, until the 0x09 acceptance completes
    pub commit_ctx: Option<[u8; 32]>,      // accepter of a 0x08 invitation: `ctx` of §11.2
    pub offer: Option<PqOffer>,            // { epoch: u32, seed: Vec<u8> (64), skip: u8 }
    pub answer: Option<PqAnswer>,          // { epoch: u32, ct: Vec<u8> (1088) }
    pub verified_pq: bool,                 // the check was made on safety version 3 or 4
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub answered: Option<PqAnswered>,      // { epoch, ek_hash: [u8; 32], rk_prev: Option<[u8; 32]>, th_prev: Option<Vec<u8>>,
                                           //   aside: Vec<PqAside> (omitted while empty) } (§4.6)
                                           // PqAside { ek_hash: [u8; 32], rk: [u8; 32], th: Vec<u8> (64), send: PqSendChain,
                                           //           recv: PqRecvChain, ct: Vec<u8> (1088) }
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub opened: Vec<[u8; 16]>,             // fingerprints of the last 64 accepted protected blobs (§9.6)
}
```

Fields are serialised in this order by the same compact serde JSON as today, byte strings as JSON arrays of
numbers like `history_key`. Strings longer than 32 bytes are `Vec<u8>` because serde has no array
implementation above 32; each length is checked on load (`Corrupt` if wrong). Invariants checked on load,
`Corrupt` when broken: `epoch ≥ 1` exactly when `rk`, `th`, `bind`, `send`, `my_since` are present and
`send.epoch == epoch`; `recv` strictly ascending, at most 5, every epoch `≤ epoch`; `offer.epoch == epoch + 1`;
`answer.epoch == epoch`; `answered.epoch == epoch`, with `rk_prev` and a 64-byte `th_prev` present exactly when
`answered.epoch ≥ 2`; at most 3 `answered.aside` (the code keeps there only derivations whose answer was sent, §4.6), none without a pending answer, each with a 64-byte `th`, a
1088-byte `ct`, both chains of `answered.epoch` and a key hash that differs from the one in use and from the
others; at most 64 `opened`; `pairing_seed` only for an inviter without a session; `commit_ctx` only for an
accepter of a chat born protected.

`verified_pq` and the version the user compared (review finding M3). `mark_verified` takes the version that
was on the screen: `mark_verified(chat_id, verified, version: u8)`.

- `version` must be the chat's current number version (3 when `bind` is present, else 1) or 1. Anything
  else is `Internal`, nothing written.
- `verified = true`, `version == 3` (so `bind` is present): `verified = true`, `verified_pq = true`.
- `verified = true`, `version == 1`: `verified = true`; `verified_pq` is left as it was. This is the case of
  a screen opened on version 1 digits while a pasted message installed epoch 1 underneath it: the check
  counts for the identity keys only and never sets the quantum check.
- `verified = false` (any valid `version`, the "Different" answer included): both flags cleared.
- `mark_verified_by_pictures` keeps its signature: it sets `verified_pq` for a chat born protected (the
  version 4 inputs are fixed at pairing and cannot change under the screen) and not otherwise.
- A late pictures mismatch that withdraws a pictures check clears `verified_pq` too. A check made with the
  full number stays, `verified_pq` with it (the published 1.1.7 rule, P§5.2: the number covers both keys
  fully and is the stronger check). So a negative result never leaves a stale quantum-checked mark.
  Test: `safety::tests::v4::a_negative_result_clears_the_quantum_check` (coordinator ruling 2026-12-21).

Test: `safety::tests::v3::a_check_made_on_version_1_digits_never_sets_the_quantum_check`.

### 12.2 Version rule

- A post-quantum build writes `format_version = 2` and a present `pq` in **every** state file it writes.
- It reads version 1 (migration below) and version 2. Version 2 without `pq`, or any other version, is
  `Corrupt` / `UnsupportedFormat` as today.
- An old build that meets version 2 answers `UnsupportedFormat` (its existing check). That is intended and is
  the reason for the bump: `ChatState` is not `deny_unknown_fields`, so without it an older build would load
  the file, silently drop `pq` on its next write and continue the chat unprotected. Going back to an older
  app is therefore **unsupported** for every chat this build has written (coordinator default, owner may
  change); the app stores do not allow it, a desktop user could try, and would find those chats unreadable
  in the older build until the newer one is installed again. This goes into the release notes, not only
  here.
- P§12: "state body version is bumped only when its own layout changes". It changes.

### 12.3 Migration on first load

In `open_state`, after the body parsed, for `format_version == 1`:

```
pq = PqState { everything false / 0 / None / empty }
if recv_highest >> 63 != 0:                                     // only a dishonest 1.1.x partner sends bit 63
    recv_highest = COUNTER_SEQ_MASK;  recv_seen_bitmap = 1      // the window stays shut, as 1.1.7 left it
else if recv_highest & COUNTER_CAP_FLAG != 0:                   // an old build accepted flagged counters
    recv_highest &= COUNTER_SEQ_MASK;  pq.peer_capable = true   // the bitmap is kept as it is (see below)
send_counter is kept as written                                 // no old build reached 2^62; sending would answer Internal
state.pq = Some(pq);  state.format_version = 2
```

The migration is **total**: every `recv_highest` and `send_counter` a 1.1.x build could have stored loads
(security analysis round 1). 1.1.7 took any larger counter whole, so an Olm-authenticated partner could make
it store a value with bit 63 set; 1.1.7 then answered "too old" to every honest message of that chat. The
migration keeps exactly that (the window at the highest value this build can hold, nothing taken as a sign of
a capable partner) instead of refusing the file, which would have locked the chat's history and kept files
too. Bit 63 is tested before the flag, so a value with both bits set never passes as a small counter.

History seals and kept-file seals need only the chat's `history_key`. The store reads it from the sealed body
without the Olm pickles, the post-quantum state or this migration (`store::open_history_key`), so no
invariant of the rest of a state file can make a chat's history unreadable.

The bitmap is kept unchanged **on purpose**. When the old build accepted its first flagged counter the jump
was 64 or more, so it reset the bitmap to `1`; after the flag is removed, the bits of the earlier unflagged
counters that are again within 63 of the highest read "not seen", although some were opened. The counter
window alone would therefore accept a replay of those until it moves on; Olm does not (its key is gone:
`Replay`), so nothing is accepted twice. The builder MUST NOT "repair" this by marking those bits seen: that
would refuse the recoverable messages of §7.1.

The result is a pure function of the bytes on disk. It is written with the chat's next mutation, by the
normal atomic write; read-only calls see the migrated view and write nothing. A chat never opened again
stays a version 1 file. No file is rewritten at unlock.

### 12.4 Where the KEM secrets are

Only in the sealed state file (`0x20` under the store key, P§10.3) and, during one call, in wiped buffers:
the 64-byte seeds (`pairing_seed`, `offer.seed`), `rk`, the chain keys, the skipped keys. A shared secret,
`ms` and an expanded decapsulation key are never stored. Nothing of this crosses the bridge (§16). Size:
byte strings are JSON arrays of decimal numbers, about 3.5 characters per byte. At rest the state grows by
about 1 kB. Worst case: five receiving chains with 63 skipped 32-byte keys each are about 35 kB, a pending
answer about 4 kB, an outstanding seed about 0.3 kB, so about 40 kB on top of Olm's own worst case (above
30 KiB): plan for 70 to 80 kB, rewritten on every message. The exactly-sized serialisation of
`serialize_exact` already handles it.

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
(P§17.16). Coordinator default, owner may change: it stays as it is in this project and is fixed in a later one; it is
recorded as a limitation (§19.8).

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
| message | about 183 bytes, 244 chars | about 248 bytes, 331 chars (+9 header, +24 nonce, +16 tag, +16 Olm padding) |
| message carrying the upgrade offer (classical) | | about 1367 bytes, 1823 chars |
| message carrying an answer | | about 1368 bytes, 1824 chars |
| message carrying a re-key offer | | about 1432 bytes, 1910 chars |
| chat file header | 33 + Olm message | 64 + sealed message (+1088 with an answer) |

**QR codes.** The app draws a QR code of the *link*, error correction level L, and offers it only when the
link is at most 1200 characters (`SealedShareContent.maxQrCodeLinkLength`, "a QR code this long still scans
from a phone screen"; that is QR version 25, 117 modules a side). The new invitation link needs version 32
(1952-byte capacity, 145 modules) and the acceptance link version 34 (2188 bytes, 153 modules). On a phone
screen that is about 2.5 logical pixels per module: not reliable.

Decision (coordinator default, owner may change): **the QR code is not offered for the new invitation and
acceptance for now; a two-part QR code for pairing in person is a later project.** No code change is needed for
that: the existing rule already disables the tile above 1200 characters. The fallback is what the share
sheet already offers for anything long: the link, the text, or a `.fuzz` file (AirDrop, Nearby Share, a
messenger). Links stay far below the parser's 8192-character limit. Ordinary protected messages keep their
QR code (a 331-character blob is a 366-character link); the messages that carry key material do not (with a
re-key every 10 to 12 messages, between one message in six and one in two, §8.1).

---

## 16. The bridge: new and changed `api/` functions

No key, seed, shared secret or chain value crosses the bridge. `CryptoCore` stays the only handle involved.

**New**

```rust
// api/pq.rs
pub enum PqChatState {
    PartnerNotReady,   // epoch 0 and the partner never showed the flag: "not quantum-protected yet"
    Upgrading,         // epoch 0, the partner is capable, the offer is going out
    SendingProtected,  // epoch >= 1, not born, peer_since unknown: "your messages are protected;
                       // your partner's are not yet" (classical messages from the partner are still accepted)
    Protected,         // born (a pending 0x08 invitation included), or epoch >= 1 with peer_since known
}
pub struct PqStatus {
    pub state: PqChatState,
    pub from_start: bool,        // born protected
    pub refuses_classical: bool, // born, or peer_since known (§7.4); true exactly when state == Protected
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

The two synchronous functions read a type byte and touch no key, like `blob_type_of`. The app shows
"protected" for a chat only on `Protected`; `SendingProtected` has its own text (review finding S1). Test:
`pq::tests::status::answerer_reports_sending_protected_until_the_partner_switches`.

**Changed signature**

```rust
// api/safety.rs — was mark_verified(&mut self, chat_id: String, verified: bool)
impl CryptoCore {
    pub fn mark_verified(&mut self, chat_id: String, verified: bool, version: u8) -> Result<(), CoreError>;
}
```

`version` is the `SafetyNumber.version` the app showed when the user tapped; rules in §12.1. The Dart wrapper
in `CryptoCoreService` and every caller pass the version of the `SafetyNumber` object the screen was built
from, never a freshly fetched one.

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
| `mark_verified_by_pictures` | also maintains `verified_pq` (§12.1) |

`CoreError::Unprotected` is added (§9.4).

---

## 17. Pseudocode

Types are those of the crate; `?` propagates an error; "copy" means a value the state is not changed by
until `commit`.

### 17.1 Schedule

```
fn step(ck) -> (ck', mk):
    out = KDF(none, ck, "FUZZZYINK_PQ_STEP_V1", 64)
    return (out[0..32], out[32..64])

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

fn install(pq, send_counter, E, recv_chain: Option<PqRecvChain>):
    // recv_chain = Some(chain): the receiving chain of E already advanced by the message that caused the
    //              install (the offerer opening the answer): that chain is stored, E.recv_ck is not used again.
    // recv_chain = None: a fresh chain at index 0 (the answerer, and both sides at pairing).
    pq.epoch = E.epoch;  pq.rk = E.rk;  pq.th = E.th
    if E.epoch == 1: pq.bind = E.th                             // set once, never replaced
    pq.send = { E.epoch, E.send_ck, n: 0 }                       // the old sending key is wiped
    pq.recv.push(recv_chain or { E.epoch, E.recv_ck, next: 0, skipped: [] })
    pq.offer = None;  pq.pairing_seed = None;  pq.since_epoch = 0
    if pq.my_since is None: pq.my_since = send_counter
    prune(pq)                                                    // always, in the same write (§8.5)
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
    install(pq, state.send_counter, derive_epoch(Accepter, None, ss, th, 1), None)

fn complete_handshake(state, acc):                  // acc verified: signature, chat id
    role == Inviter and session None, else InvitationAlreadyUsed
    pending = type byte of state.last_invitation
    (pending, acc.type) not in the table of §6 -> Unprotected / Corrupt
    Olm inbound session and handshake header checks  as today
    if acc is 0x09:
        (_, dk) = kem_keygen(pq.pairing_seed);  ss = kem_decaps(dk, acc.kem_ct)
        th = th_pairing(signed part of last_invitation, signed part of the received acceptance)
        pq.peer_capable = true;  pq.peer_since = 0;  pq.my_since = 0
        install(pq, 0, derive_epoch(Inviter, None, ss, th, 1), None)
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
                and pq.since_epoch >= (role == Inviter ? 10 : 12):
            pq.offer = { epoch: pq.epoch + 1, seed: random(64), skip: PQ_OFFER_RESEND − 1 }
            offer = (pq.epoch + 1, ek(pq.offer.seed))
        n = pq.send.n  (must be < u32::MAX, else Internal)
        (ck', mk) = step(pq.send.ck);  nonce = random(24)
        ct = pq.answer ? pq.answer.ct : None
        header = V3{ flags: SLOT | REVEAL? | OFFER? | ANSWER?, pq_epoch: pq.epoch, pq_n: n,
                     pq_since: pq.my_since, answer_ct_hash: SHA-256(ct), offer, counter: seq | COUNTER_CAP_FLAG }
        olm = session.encrypt(header)
        out = Protected{ slot: (flags: KEM_CT?, pq.epoch, n, nonce, ct), mk, olm }
              // the caller seals: AEAD(mk, slot.nonce, aad = its header bytes through the slot, olm_type ‖ olm_body)
        pq.send.ck = ck';  pq.send.n = n + 1;  pq.since_epoch += 1 (saturating)
    state.send_counter = seq + 1;  state.session = session.pickle()
```

### 17.4 Receiving

```
fn decrypt_protected(state, slot, aad, sealed, expected_type, parse_body) -> T:
    session or Internal;  pq = state.pq.try_clone_zeroizing()?              // §4.8; wiped on every exit
    if pq.epoch == 0 and pq.offer is None                                   -> Corrupt
    installing = None
    chain = pq.recv[epoch == slot.epoch]                                    // inside the working copy
    if chain is None:
        if slot.epoch <= pq.epoch                                           -> TooOld
        if not (slot.kem_ct present and pq.offer is Some(o) and o.epoch == slot.epoch) -> Corrupt
        (ek, dk) = kem_keygen(o.seed);  ss = kem_decaps(dk, slot.kem_ct)
        th = th_rekey(state, our direction, slot.epoch, pq.th, ek, slot.kem_ct)
        installing = derive_epoch(role, pq.rk, ss, th, slot.epoch)
        chain = { slot.epoch, installing.recv_ck, next: 0, skipped: [] }
    mk = recv_slot(chain, slot.n)?                                          // Replay / TooOld
    pt = AEAD-open(mk, slot.nonce, aad, sealed)  or Corrupt                 // olm_type ‖ olm_body
    if that failed and not installing and pq.answered is Some(a) and a.epoch == slot.epoch:   // §4.6
        for d in a.aside: if recv_slot(d.recv, slot.n) and AEAD-open succeed:
            use_aside(pq, d);  pt = the opened bytes;  break                // the key the partner holds
        none opened -> the first error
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
    if OFFER: validate_public_key(h.offer_ek) or Corrupt
              h.offer_epoch == slot.epoch + 1 and h.offer_epoch <= epoch_after + 1, else Corrupt
    (highest, bitmap) = counters::accept(state.recv_highest, state.recv_seen_bitmap, seq)?
    // commit
    state.session, recv_highest, recv_seen_bitmap, reveal outcome  as today
    if installing: install(pq, state.send_counter, installing, Some(chain))   // deletes the seed; since_epoch = 0
    else if slot.epoch == pq.epoch: pq.since_epoch += 1 (saturating)          // §8.1: current epoch only
    pq.peer_since = h.pq_since;  pq.peer_capable = true;  remember fingerprint(aad, sealed) in pq.opened (§9.6)
    if pq.answer is Some(a) and slot.epoch >= a.epoch: pq.answer = None
    if pq.answered is Some(a) and slot.epoch >= a.epoch: pq.answered = None   // settled: wipes everything aside
    if OFFER: apply_offer(pq, state, h.offer_epoch, h.offer_ek)               // may install (and prune)
    prune(pq)                                                                 // last
    state.pq = pq                                                             // the old value is wiped
    return value

fn decrypt_classical(state, olm_type, olm_body, expected_type, parse_body) -> T:
    if pq.born                                                              -> Unprotected
    P§7.2 steps 2..9a unchanged, with: versions 1, 2, 3 accepted; for 3 the classical rules of §5.5;
        bit 63 of the counter -> Corrupt;  seq and flag split
    if pq.peer_since is Some(s) and seq >= s                                -> Unprotected
    counter window on seq;  commit as today                                 // since_epoch is not touched
    if flag: pq.peer_capable = true
    if OFFER: apply_offer(pq, state, 1, h.offer_ek)

fn apply_offer(pq, state, x, ek):                   // after the commit of the carrying message, same write
    if x == pq.epoch and pq.answered is Some(a) and a.epoch == x and pq.answer is Some:   // §4.6
        h = SHA-256(ek)
        if h == a.ek_hash: return                                           // the offer repeated
        if a.aside has d with d.ek_hash == h: use_aside(pq, d)              // as it stood, nothing new
        else:
            a.aside.retain(d => d.send.n != 0)                              // an answer never sent: wiped
            if pq.send.n == 0: drop_in_use(pq)                              // the same, for the one in use
            else if len(a.aside) + 1 < PQ_MAX_ANSWERED_KEYS: set_aside(pq)
            else: return                                                    // four sent answers are held
            answer(pq, state, x, ek, a.rk_prev, a.th_prev)                  // keeps a.aside
        if x == 1 and pq.bind != pq.th: pq.bind = pq.th;  pq.verified_pq = false
        return
    if x <= pq.epoch: return
    if pq.offer is Some and role == Inviter: return                         // our offer wins
    pq.offer = None                                                         // wipes an accepter's own seed
    answer(pq, state, x, ek, pq.rk, pq.th)

fn answer(pq, state, x, ek, rk_prev, th_prev):
    (ct, ss) = kem_encaps(ek, random(32))
    th = th_rekey(state, peer direction, x, th_prev, ek, ct)
    install(pq, state.send_counter, derive_epoch(role, rk_prev, ss, th, x), None)   // prunes; clears answered
    pq.answer = { epoch: x, ct }
    pq.answered = { x, SHA-256(ek), rk_prev, th_prev, aside: carried over or empty }

fn set_aside(pq):       // the derivation in use of the answered epoch leaves the state
    pq.answered.aside.push({ pq.answered.ek_hash, pq.rk, pq.th, pq.send, pq.recv[epoch == x], pq.answer.ct })
fn use_aside(pq, d):    // and another one takes its place, unchanged
    remove d from aside;  set_aside(pq)
    pq.rk, pq.th, pq.send, pq.recv[x], pq.answer.ct, pq.answered.ek_hash = d's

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
                         sealed = AEAD(p.mk, p.slot.nonce, aad = head, olm_type ‖ olm_body)
                         header = head ‖ u16(len sealed) ‖ sealed

fn unwrap_file_key(state, header):
    0x04 chat mode -> decrypt_classical(..., FileKeyEnvelope, parse file-key body)
    0x0A           -> decrypt_protected(slot, aad = header[0..h], sealed, FileKeyEnvelope, parse file-key body)

fn placement_protected(state, slot, aad, sealed) -> Placement:      // read-only, copies only
    fingerprint(aad, sealed) in pq.opened                -> AlreadyOpened
    steps of decrypt_protected up to and including the AEAD-open:
        opens -> Opens;  TooOld / Replay before it -> Refused(that);  anything else -> NotHere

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
encapsulation randomness `b2×32`; `r = 77×32`; re-key seed `c3×64`, re-key randomness `d4×32`; outer nonce
`e5×24` (injected through a `*_with` hook, like the other random inputs).

| Vector | Pins |
|---|---|
| `mlkem768_kat` | `seed -> ek`, `(ek, m) -> (ct, ss)`, `decaps -> ss`, checked against the NIST ACVP ML-KEM-768 vectors for keyGen and encapDecap (at least one of each, stored with their source id) |
| `invitation_pq` | §5.1, 1419 bytes, real signature |
| `acceptance_pq` | §5.2 with the placeholder pre-key body, real ciphertext and signature |
| `pq_transcript_pairing`, `pq_transcript_rekey` | §4.3, inputs and the 64-byte results |
| `pq_epoch_secrets` | §4.4: `rk`, both chain keys, from fixed `rk_prev`, `ss`, `th` |
| `pq_chain_steps` | §4.5: `ck`, `mk` for `n = 0, 1, 2` |
| `pq_subchains` | §4.5: `seed_1`, `head_1`, `seed_2`, `head_2`, `seed_3`, and `mk` at 1023, 1024, 2047, 2048 (checked independently in Python) |
| `inner_header_pq_text`, `_pq_reveal`, `_pq_offer`, `_pq_answer`, `inner_header_classical_offer` | §5.5 |
| `message_protected`, `message_protected_answer` | §5.3 with a placeholder Olm body (as the `message` vector), real AEAD |
| `file_header_protected` | §5.4 |
| `safety_number_v3`, `safety_pictures_v4` | §11, including the commitment |
| `state_file_pq` (+ `.body.json`) | §12: a chat born protected whose `0x08` invitation is pending (inviter, `born`, the pairing seed, `r`). Built as the inviter, not a freshly accepted accepter, because an accepter's state holds an Olm session vodozemac creates with its own randomness, which no vector can pin (the same reason `state_file` is a pending inviter; coordinator ruling 2026-12-21). The freshly accepted case is covered by the test `store::tests::pq::a_freshly_accepted_protected_chat_saves_reloads_and_keeps_working` |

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
- `pq::tests::rekey::a_copied_state_stops_reading_after_the_next_fresh_rekey` (the copy is taken with no offer out)
- `pq::tests::rekey::a_copy_with_an_outstanding_offer_reads_one_more_epoch` (and stops at the one after; also for a pending `pairing_seed`)
- `pq::tests::rekey::since_epoch_counts_only_current_epoch_protected_messages`
- `pq::tests::status::answerer_reports_sending_protected_until_the_partner_switches`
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
- `pq::tests::overlap::lopsided_chat_never_writes_more_than_five_chains` (one side sends one message per epoch for 8 epochs; the state is reloaded from disk after every step)

State restore
- `pq::tests::restore::a_rolled_back_sender_never_repeats_a_key_and_nonce_pair` (send, restore the earlier state file, send again: same index, different nonce, different ciphertext)
- `pq::tests::restore::every_message_draws_a_fresh_nonce`
- `pq::tests::copy::working_copy_is_field_by_field_and_leaves_state_untouched_on_error`

Old-blob and old-state regression
- `vectors::committed_vectors_match` unchanged for all 27 existing vectors
- `store::tests::pq::published_1_1_7_states_load_and_migrate` (the `vectors/published_1_1_7` fixtures)
- `store::tests::pq::migration_strips_a_flag_an_old_build_stored` (and keeps the bitmap unchanged)
- `store::tests::pq::a_pre_update_message_refused_by_the_old_app_opens_after_it_updates`
- `counters::tests::an_old_window_accepts_a_flagged_counter` (the 1.1.7 `accept` function, unchanged, on `1 << 62 | n`)
- `pq::tests::compat::new_accepter_with_an_old_invitation_pairs_classically`
- `pq::tests::compat::classical_chat_with_an_old_partner_keeps_working` (a new device against the 1.1.7 message code path: inner version 1/2 only, no offer ever sent)
- `api::formats::tests::pq::old_types_still_peek_and_decode`

Safety
- `safety::tests::v3::differs_when_the_kem_key_or_ciphertext_is_swapped`
- `safety::tests::v4::commit_binds_the_kem_key`, `::one_guess_flow_with_a_substituted_key`
- `safety::tests::v3::upgraded_chat_switches_from_version_1_to_3`
- `safety::tests::v3::a_check_made_on_version_1_digits_never_sets_the_quantum_check`
- `safety::tests::v3::mark_verified_refuses_a_version_the_chat_does_not_have`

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
5. *Healing.* A copied device state stops opening new messages at the first re-key whose offer was created
   after the copy (§8.4), in addition to Olm's own healing.
6. *A restored state repeats nothing at the outer layer.* Every message has a fresh random nonce (§4.6).

**What it does not do**

1. **Messages sent before a chat was protected stay classical.** A recording of them can be opened by a
   future quantum computer, together with the first message in each direction after both apps were updated
   (§7.2). The app marks them.
2. **An upgraded chat's first key exchange is authenticated by classical cryptography only.** Safe against
   later decryption; not against an attacker who can break X25519 at the moment of the upgrade. Comparing the
   version 3 number afterwards closes it (§11.5). Chats born protected do not have this limit once the
   safety check was done.
3. **Metadata.** A protected blob shows a small epoch number, a message index, whether it carries key
   material, and its size. Message counts per epoch, and the moment a re-key runs (those blobs are about
   1.2 kB larger; with a re-key every 10 to 12 messages that is one blob in six or more), are visible to the
   channel; who talks to whom is
   whatever the channel shows. Local metadata is unchanged (P§10.5).
4. **Until the safety check, pairing is unauthenticated,** as today. Versions 3 and 4 make the check hold
   against an attacker who can forge Ed25519; they do not make people do it. The number's bound against a
   quantum collision search is stated in §11.3. A check counts only when both phones show the same version:
   a phone whose chat was created protected next to a partner's phone showing version 1 is a warning sign,
   not a reason to wait (§11.1).
5. **Healing needs both people to write, and is slow in a quiet chat.** A re-key starts after 10 to 12
   messages and completes with one message in each direction. Until then a copied state reads on, at the
   outer layer; a silent partner means no re-key. Healing completes at the first re-key whose offer was
   created after the copy was taken; a copy that contains an outstanding offer (or a pending invitation's
   seed) also reads the epoch that offer creates (§8.4).
6. **One ordering edge with a partner on an old app:** a message created before the sender's update and
   opened by the old app after a newer one is `TooOld` there (§7.1). Opened in order, nothing is lost; and
   the refused message is readable again once the partner updates, within the usual windows, if the partner
   still has the original text or `.fuzz` file to open again: no app keeps a refused message.
7. **An attacker who can drop messages can delay the upgrade** of an existing chat by dropping the messages
   that carry the offer or the answer. The device that is still unprotected shows it.
8. **The vault's recovery box uses X25519** (§13). Local only; relevant to someone who has the device, the
   master password and a quantum computer. Left for a later project (coordinator default).
9. **Implementation risk.** `libcrux-ml-kem` is formally verified but young (version 0.0.13), and its
   helper crates had aarch64 bugs in 2025 and 2026, all fixed in the pinned versions (§2). The known-answer
   tests of §18.1 on both architectures are a release condition.
10. **Bigger blobs.** Pairing blobs are about 1.9 and 2.1 thousand characters and lose their QR code (§15);
    the messages around each re-key grow by 1.5 to 1.6 thousand characters and lose their QR code: at least
    two in every dozen, measured in §8.1.
11. **Unchanged limits:** local history is outside forward secrecy (P§17.3); no deniability claim; one
    device per person; no groups; a compromised operating system is out of scope.
12. **No going back to an older app** for a chat this build has written (§12.2): unsupported, and said in
    the release notes.
13. **A forged capability flag is a denial of service.** Someone who holds an old partner's Olm state (a
    stolen state, or a live X25519 breaker) can forge a flagged message; the new device then attaches
    offers the real old app refuses as `Corrupt`. Such an attacker could already forge messages.
14. **A rolled-back state file** answers `Replay` for the indexes it repeats, as Olm does today, and the outer
    layer leaks nothing then (§4.6). A rollback of the **offering** device across its own re-key offer is
    repaired while its partner's answer is still out: the partner answers the new offer again and keeps the
    earlier answer until the device is heard on the new epoch (§4.6; one message in each direction can be lost
    on the way). Not repaired, and paired again: (a) a rollback of the **answering** device across its answer,
    after the offerer installed from it. The offerer wiped its seed when it installed and offers that epoch
    no more, so nothing brings the two back in step. Two cases. Put back to before it opened the offer and
    not shown it again, the device stays on the old epoch: it cannot open the offerer's messages of the new
    epoch (they carry no answer). Whether its own messages still open depends on where its classical ratchet
    stood when it was put back. If its last step was a receive, its first message after the restore starts
    a ratchet step from a key the offerer has moved past: the classical layer itself is broken by the
    restore and neither direction opens. If its last step was a send, its own messages keep opening on the
    offerer's old chain for as long as that chain is kept (§8.5). Put back and shown the offer again (the
    same message, which its restored state has not opened), it encapsulates a second time; the two sides
    then hold different keys for the epoch and neither direction opens. In both cases the messages that do
    not open read as damaged (`Corrupt`): the core has no error of its own for "out of step, pair again".
    A classical chat survives this restore only when the lost message did not start a new ratchet step
    (the answer went out on a sending chain the device had already started and the offerer had not yet
    read); otherwise it loses the same directions. Repairing it would need the offerer to keep its seed
    and the previous root key after installing, which is the record §4.6 keeps as short as it can, on the side
    where no confirmation ends it. (b) More than four keys for one epoch whose answers were sent (four restores
    of the offerer inside one unanswered re-key, each answered and written to). (c) A rollback past a whole Olm
    round trip, which breaks Olm itself in both directions, as in a classical chat. Tests:
    `pq::tests::reanswer::restoring_the_answerer_across_its_answer_stops_the_offerers_direction`,
    `::an_answerer_restored_and_shown_the_offer_again_answers_a_key_nobody_else_holds`,
    `::a_restore_across_the_confirmation_is_beyond_repair_in_olm_too`.
15. **`TooOld` and `Replay` can come from an altered clear header** before anything is authenticated
    (§9.2), as with Olm today.
16. **A copy of a device's state from before its re-key offer, used actively,** can take the epoch that offer
    creates while the partner's answer is still out, and keeps it if its message on the new epoch reaches the
    partner before the device's own (§4.6, §8.4). It needs the copied state and one message opened by the
    partner; Olm alone gives the same attacker the same window. The same copy can instead stop the partner's
    direction for good without writing on the epoch: four own offers opened by the partner, the partner
    sending after each, all before the partner has sent a message under its answer to the device's own key;
    the device's next offer is then not answered
    (test `pq::tests::reanswer::four_sent_answers_to_a_same_epoch_copy_are_the_documented_limit`). An offer
    of the device that the partner has opened and answered, but not yet written a message under, does not
    protect: the copy's first offer wipes that answer
    (`::a_real_offer_answered_but_not_written_to_does_not_protect`). Offers
    with nothing sent between them take no place
    (`::injected_offers_do_not_lock_the_real_offerer_out`), and a copy from an earlier epoch cannot offer at
    all (`::an_offer_for_an_epoch_its_message_is_not_written_on_is_refused`). In either case the chat is
    paired again. After the partner has heard the device on the new epoch, the copy is out for good. A
    holder of such a copy has a simpler way to stop one direction, which this layer does not change
    (`THREAT_MODEL.md` R46).
17. **States saved by earlier builds of this branch.** Between its first build and this one the branch
    changed the state body without changing the version number (the chain `seed` of the sub-chains, security
    analysis round 1; the record of a damaged file's key, `damaged[].wait` in place of `age`, round 3;
    otherwise only optional fields). A protected chat saved by a build from before the sub-chains, and any
    chat that held a damaged file's key when a build from before round 3 saved it, does not load in this one
    (it reads as damaged), and a build from before the sub-chains disagrees with this one from outer index
    1024 of an epoch on. No build of this branch was ever published: the newest tag is
    `v1.1.7+10`, which has no post-quantum state, and its states take the migration of §12.3 (the
    published-state fixture tests). So nothing a user has is affected and no compatibility code exists for
    it. Release condition: no device carries a chat saved by an earlier build of this branch (testers remove
    those chats, or the app's data, before installing the release).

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
bumped; and one explicit exception sentence: "bit 62 of the inner `counter` became the capability flag in
the post-quantum layer; this narrows the meaning of a field without an envelope bump because every version-1
decoder accepts the flagged value as a larger counter, `PQ_LAYER.md` §7.1"), §13 (nothing new crosses the bridge), §14 (outer forward secrecy and healing), §15 (the two
crates), Appendix A, B (15 variants), C (the constants of §3 here).

---

## 22. Review responses

The independent review of 2026-12-21 (`receipts/pq-spec-review.md` in the task folder) against revision 1
(commit 7152aacd). Every finding and its resolution.

**Coordinator decisions on the owner questions** (each marked in place "coordinator default, owner may
change"): re-key after 50 (inviter) / 60 (accepter) messages (§8.1; changed by the owner to 10 / 12 on
2026-12-23); the pairing blobs lose the QR option
for now, a two-part QR is a later project (§15); the vault's recovery box stays X25519 for a later project
and is a recorded limitation (§13, §19.8); upgraded chats offer the new number check once, without nagging
(§11.5); going back to an older app is unsupported for chats the new app touched (§12.2); RustCrypto
`ml-kem` only if `libcrux-ml-kem` fails to build on a shipping platform (§2).

| Finding | Resolution | Where |
|---|---|---|
| **M1** six receiving chains written, state refused at next unlock | Accepted. Pruning is the last step of every commit, after an applied offer, and of every `install`; load invariant stays at 5; test added | §8.5, §9.2 check 10, §17.1, §17.4, §18.2 |
| **M2** healing claim false while an offer is outstanding | Accepted. Claim reworded to "the first re-key whose offer was created after the copy"; the pending invitation seed named too; test split in two | §8.4, §19 (adds 5, limits 5), §18.2 |
| M2 optional: replace an offer that waited 32 messages | **Not taken.** It needs an offer id on the wire and gives up "one key per epoch", which the tie-break and the stale-offer rules rest on (§8.2, §8.3). The exposure it would shorten needs a state copy taken while an offer is out, and the corrected §8.4 now states it. Can be added later as a new inner flag without touching existing layouts | §8.4 |
| **M3** `mark_verified(true)` could set the quantum check for digits never compared | Accepted. New signature `mark_verified(chat_id, verified, version: u8)` written out; `verified_pq` only for `version == 3`; a version the chat does not have is `Internal`; two tests | §12.1, §16, §11.5, §18.2 |
| **M4a** how to copy the non-Clone post-quantum state | Accepted. `PqState::try_clone_zeroizing`, field by field, wiped on every exit, replaces `state.pq` on success | §4.8, §17.4, §18.2 |
| **M4b** "keep the advanced chain" was a comment | Accepted. `install(pq, send_counter, E, recv_chain: Option<PqRecvChain>)`, used by all four callers | §17.1, §17.2, §17.4 |
| **M4c** what counts towards the re-key trigger | Accepted, with the reviewer's sentence made exact | §8.1, §17.4, §18.2 |
| **M4d** fallback crate lacks deterministic encapsulation | Accepted. `hazmat` added to the fallback line with the reason | §2 |
| **S1** "Protected" shown while classical messages still arrive | Accepted. New status `SendingProtected`; `Protected` only when classical messages are refused; test | §7.3, §16, §18.2 |
| **S2** version-mismatch advice could hide a live pairing attack | Accepted. Three texts by what the device knows; a chat created protected treats a partner on version 1 as a warning; pictures screen shows its version | §11.1, §19 limit 4 |
| **S3** deterministic outer nonce repeats after a state restore | Accepted, defence designed: a random 24-byte nonce per message in the slot header; chain step yields the key only. Layouts of `0x07` and `0x0A`, the window entries (32 bytes), sizes and vectors updated; two tests | §4.5, §4.6, §5.3, §5.4, §10, §15, §17, §18 |
| **S4** ML-KEM wiping claims partly wrong | Accepted. Caller keeps seeds in `Zeroizing`, wraps the shared secret at once, keeps the `Hkdf` object inside one function | §2, §4.1 |
| **S5** the old-app "too old" case is recoverable | Accepted. Stated; no app keeps such blobs, so it is recoverable only from the original text or file the person still has; core test added | §7.1, §19 limit 6, §18.2 |
| **S6** migration: the bitmap is not fully relative to the highest | Accepted. Stated, with the instruction not to "repair" it | §12.3 |
| **S7** healing latency and visible re-key | Accepted as text; thresholds stayed 50/60 by coordinator decision (10/12 since the owner's decision of 2026-12-23), trade-off written out | §8.1, §19 limit 3 and 5 |
| **S8** state size underestimated | Accepted and recomputed for 32-byte window entries (the nonce is no longer stored): about 40 kB added, 70 to 80 kB in all, worst case | §12.4 |
| Note 3: key confirmation in the `0x09` acceptance | **Not taken** (the reviewer marked it optional). The signature already covers the ciphertext, so only a signer can cause the silent failure, and a confirmation value would be one more secret-derived field on a pairing blob for no attacker it stops | §6 |
| Note 4: forged capability flag | Accepted, one line | §19 limit 13 |
| Note 9: `Replay` / `TooOld` before authentication | Accepted, stated | §9.2, §19 limit 15 |
| Note 10: crate fact corrections (NEON unconditional, environment variables, RUSTSEC-2026-0074 patched in 0.0.8, portable path) | Accepted | §2 |
| Note 11: `PROTOCOL.md` §12 and the counter flag | Accepted, exception sentence specified | §21 |
| Note 13: rollback cost belongs in the release notes | Accepted | §12.2, §19 limit 12 |
| Notes 1, 2, 5, 6, 7, 8, 12 | Confirmations; no change. Note 7's tighter bound for the number (a second preimage, not a collision) is not claimed: §11.3 keeps the conservative figure | |
