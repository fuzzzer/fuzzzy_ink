//! The post-quantum layer (documents/security/PQ_LAYER.md): ML-KEM-768 key
//! exchanges, the outer key schedule, the per-chat epoch state and the outer
//! index window. Every protected message is `AEAD(outer key, Olm message)`;
//! the outer keys come from ML-KEM shared secrets only (§4.7), so nothing of
//! Olm enters them and nothing of them enters Olm.
//!
//! Pure functions and state; no I/O. The message, file and pairing code calls
//! in here; persistence stays the API layer's (`with_state_mut`, save on `Ok`).

use hkdf::Hkdf;
use libcrux_ml_kem::mlkem768;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256, Sha512};
use subtle::ConstantTimeEq;
use zeroize::{Zeroize, ZeroizeOnDrop, Zeroizing};

use crate::error::CoreError;
use crate::formats::{OlmType, KEM_CT_LEN, KEM_EK_LEN, PQ_NONCE_LEN};
use crate::state::Role;
use crate::store;

/// ML-KEM-768 key-generation seed `d ‖ z` (FIPS 203).
pub const KEM_SEED_LEN: usize = 64;
/// ML-KEM shared secret length.
pub const KEM_SS_LEN: usize = 32;
/// Length of a transcript hash `th_e` (SHA-512).
pub const TH_LEN: usize = 64;
/// Outer indexes kept behind the newest one (= the counter window, P§8.2).
pub const PQ_WINDOW: u32 = 64;
/// Outer indexes per sub-chain (§4.5): a receiver can jump over whole
/// sub-chains in one step each, so a long run of lost messages never leaves
/// it behind for good.
pub const PQ_SUBCHAIN_LEN: u32 = 1024;
/// Largest number of whole sub-chains one received message may jump (§10):
/// about a million indexes, at most about 2 100 KDF steps per message.
pub const PQ_MAX_SUBCHAIN_JUMP: u32 = 1024;
/// Receiving epochs kept per chat (= Olm's `MAX_RECEIVING_CHAINS`).
pub const PQ_MAX_RECV_EPOCHS: usize = 5;
/// Messages in an epoch before the inviter offers a re-key (§8.1).
pub const PQ_REKEY_AFTER_INVITER: u32 = 10;
/// Messages in an epoch before the accepter offers a re-key (§8.1).
pub const PQ_REKEY_AFTER_ACCEPTER: u32 = 12;
/// A re-key offer rides on every 4th message until answered (§8.2).
pub const PQ_OFFER_RESEND: u8 = 4;
/// Keys of one epoch an answerer holds a derivation for at once (§8.2): the
/// one in use and the ones set aside. Only answers that were sent count (one
/// never sent is dropped, not kept); with this many held a further key is
/// not answered.
pub const PQ_MAX_ANSWERED_KEYS: usize = 4;

const DOMAIN_PAIRING: &[u8] = b"FUZZZYINK_PQ_PAIRING_V1";
const DOMAIN_REKEY: &[u8] = b"FUZZZYINK_PQ_REKEY_V1";
const DOMAIN_EPOCH: &[u8] = b"FUZZZYINK_PQ_EPOCH_V1";
const DOMAIN_STEP: &[u8] = b"FUZZZYINK_PQ_STEP_V1";
const DOMAIN_SUBSEED: &[u8] = b"FUZZZYINK_PQ_SUBSEED_V1";
const DOMAIN_SUBCHAIN: &[u8] = b"FUZZZYINK_PQ_SUBCHAIN_V1";

pub(crate) type Secret32 = Zeroizing<[u8; 32]>;

// ---------------------------------------------------------------------------
// ML-KEM-768 (§4.1)
// ---------------------------------------------------------------------------

/// A fresh 64-byte key-generation seed from the OS CSPRNG.
pub(crate) fn new_seed() -> Result<Zeroizing<Vec<u8>>, CoreError> {
    let seed: Zeroizing<[u8; KEM_SEED_LEN]> = Zeroizing::new(store::random_array()?);
    Ok(Zeroizing::new(seed.to_vec()))
}

fn seed_array(seed: &[u8]) -> Result<Zeroizing<[u8; KEM_SEED_LEN]>, CoreError> {
    let mut out = Zeroizing::new([0u8; KEM_SEED_LEN]);
    if seed.len() != KEM_SEED_LEN {
        return Err(CoreError::Internal);
    }
    out.copy_from_slice(seed);
    Ok(out)
}

/// `kem_keygen(seed).ek`: the encapsulation key of a stored seed. The key pair
/// (and its expanded private key, wiped by the crate on drop) lives only here.
pub(crate) fn kem_ek(seed: &[u8]) -> Result<Vec<u8>, CoreError> {
    let seed = seed_array(seed)?;
    let pair = mlkem768::generate_key_pair(*seed);
    Ok(pair.pk().to_vec())
}

/// FIPS 203 §7.2 modulus check of a received encapsulation key: `Corrupt`
/// unless it is [`KEM_EK_LEN`] bytes and valid.
pub(crate) fn kem_validate(ek: &[u8]) -> Result<mlkem768::MlKem768PublicKey, CoreError> {
    let key = mlkem768::MlKem768PublicKey::try_from(ek).map_err(|_| CoreError::Corrupt)?;
    if !mlkem768::validate_public_key(&key) {
        return Err(CoreError::Corrupt);
    }
    Ok(key)
}

/// `kem_encaps(ek, m)` after [`kem_validate`]; `m` is the 32-byte
/// encapsulation randomness (fresh from the CSPRNG in production).
pub(crate) fn kem_encaps_with(
    ek: &[u8],
    m: &Zeroizing<[u8; 32]>,
) -> Result<(Vec<u8>, Secret32), CoreError> {
    let key = kem_validate(ek)?;
    let (ct, ss) = mlkem768::encapsulate(&key, **m);
    let ss = Zeroizing::new(ss);
    Ok((ct.as_slice().to_vec(), ss))
}

/// [`kem_encaps_with`] with fresh randomness.
pub(crate) fn kem_encaps(ek: &[u8]) -> Result<(Vec<u8>, Secret32), CoreError> {
    let m = Zeroizing::new(store::random_array()?);
    kem_encaps_with(ek, &m)
}

/// `kem_decaps(kem_keygen(seed).dk, ct)`. Implicit rejection: a wrong
/// ciphertext yields a pseudo-random secret, never an error (§2); only the
/// length is checked.
pub(crate) fn kem_decaps(seed: &[u8], ct: &[u8]) -> Result<Secret32, CoreError> {
    if ct.len() != KEM_CT_LEN {
        return Err(CoreError::Corrupt);
    }
    let ct = mlkem768::MlKem768Ciphertext::try_from(ct).map_err(|_| CoreError::Corrupt)?;
    let seed = seed_array(seed)?;
    let pair = mlkem768::generate_key_pair(*seed);
    let ss = Zeroizing::new(mlkem768::decapsulate(pair.private_key(), &ct));
    Ok(ss)
}

// ---------------------------------------------------------------------------
// KDF, transcripts, epoch secrets, chain steps (§4.2 – §4.5)
// ---------------------------------------------------------------------------

/// `HKDF-SHA-512(salt, ikm, info)` truncated to `N` bytes. The `Hkdf` object
/// holds the pseudo-random key and does not wipe it, so it never leaves this
/// function (§4.1).
fn kdf<const N: usize>(
    salt: Option<&[u8]>,
    ikm: &[u8],
    info: &[u8],
) -> Result<Zeroizing<[u8; N]>, CoreError> {
    let hkdf = Hkdf::<Sha512>::new(salt, ikm);
    let mut okm = Zeroizing::new([0u8; N]);
    hkdf.expand(info, &mut *okm)
        .map_err(|_| CoreError::Internal)?;
    Ok(okm)
}

/// `step(ck) -> (ck', mk)` (§4.5).
pub(crate) fn step(ck: &[u8; 32]) -> Result<(Secret32, Secret32), CoreError> {
    let out = kdf::<64>(None, ck, DOMAIN_STEP)?;
    let mut next = Zeroizing::new([0u8; 32]);
    let mut mk = Zeroizing::new([0u8; 32]);
    next.copy_from_slice(&out[..32]);
    mk.copy_from_slice(&out[32..]);
    Ok((next, mk))
}

/// `seed_1 = KDF(none, ck_0, "FUZZZYINK_PQ_SUBSEED_V1", 32)`: the seed of a
/// chain's sub-chain 1, drawn from its first chain key when the chain is
/// made (§4.5).
pub(crate) fn first_subchain_seed(ck_0: &[u8; 32]) -> Result<Secret32, CoreError> {
    kdf::<32>(None, ck_0, DOMAIN_SUBSEED)
}

/// `(head_s, seed_{s+1}) = KDF(none, seed_s, "FUZZZYINK_PQ_SUBCHAIN_V1", 64)`:
/// the chain key at index `s · PQ_SUBCHAIN_LEN` and the next seed (§4.5).
pub(crate) fn next_subchain(seed: &[u8; 32]) -> Result<(Secret32, Secret32), CoreError> {
    let out = kdf::<64>(None, seed, DOMAIN_SUBCHAIN)?;
    let mut head = Zeroizing::new([0u8; 32]);
    let mut next = Zeroizing::new([0u8; 32]);
    head.copy_from_slice(&out[..32]);
    next.copy_from_slice(&out[32..]);
    Ok((head, next))
}

/// `th_1` of a chat born protected (§4.3): `I` and `R` are the signed parts
/// (everything before the 64-byte signature) of the `0x08` invitation and the
/// `0x09` acceptance.
pub(crate) fn th_pairing(invitation: &[u8], acceptance: &[u8]) -> Result<[u8; TH_LEN], CoreError> {
    let len_i = u32::try_from(invitation.len()).map_err(|_| CoreError::Internal)?;
    let len_r = u32::try_from(acceptance.len()).map_err(|_| CoreError::Internal)?;
    let mut hasher = Sha512::new();
    hasher.update(DOMAIN_PAIRING);
    hasher.update([0u8]);
    hasher.update(len_i.to_be_bytes());
    hasher.update(invitation);
    hasher.update(len_r.to_be_bytes());
    hasher.update(acceptance);
    Ok(hasher.finalize().into())
}

/// The four identity keys ordered by role, and the chat id: the fixed part of
/// every re-key transcript.
pub(crate) struct ChatIds<'a> {
    pub chat_id: &'a str,
    pub a_ed25519: [u8; 32],
    pub a_curve25519: [u8; 32],
    pub b_ed25519: [u8; 32],
    pub b_curve25519: [u8; 32],
}

/// `th_e` of an upgrade or re-key (§4.3). `offerer` is `0x00` when A made the
/// offer, `0x01` when B did; `th_prev` is `None` (64 zero bytes) for epoch 1
/// of an upgraded chat.
pub(crate) fn th_rekey(
    ids: &ChatIds<'_>,
    offerer: u8,
    epoch: u32,
    th_prev: Option<&[u8]>,
    ek: &[u8],
    ct: &[u8],
) -> Result<[u8; TH_LEN], CoreError> {
    let chat_id_len = u8::try_from(ids.chat_id.len()).map_err(|_| CoreError::Internal)?;
    if ek.len() != KEM_EK_LEN || ct.len() != KEM_CT_LEN {
        return Err(CoreError::Internal);
    }
    let zeros = [0u8; TH_LEN];
    let th_prev = th_prev.unwrap_or(&zeros);
    if th_prev.len() != TH_LEN {
        return Err(CoreError::Internal);
    }
    let mut hasher = Sha512::new();
    hasher.update(DOMAIN_REKEY);
    hasher.update([0u8]);
    hasher.update([chat_id_len]);
    hasher.update(ids.chat_id.as_bytes());
    hasher.update(ids.a_ed25519);
    hasher.update(ids.a_curve25519);
    hasher.update(ids.b_ed25519);
    hasher.update(ids.b_curve25519);
    hasher.update([offerer]);
    hasher.update(epoch.to_be_bytes());
    hasher.update(th_prev);
    hasher.update(ek);
    hasher.update(ct);
    Ok(hasher.finalize().into())
}

/// One derived epoch: its root key, transcript and the two first chain keys
/// already sorted into this device's sending and receiving direction.
pub(crate) struct Epoch {
    pub epoch: u32,
    pub rk: Secret32,
    pub th: [u8; TH_LEN],
    pub send_ck: Secret32,
    pub recv_ck: Secret32,
    pub send_seed: Secret32,
    pub recv_seed: Secret32,
}

/// The raw output of §4.4: `rk`, `ck^AB`, `ck^BA`.
pub(crate) fn epoch_secrets(
    rk_prev: Option<&[u8; 32]>,
    ss: &[u8; 32],
    th: &[u8; TH_LEN],
) -> Result<(Secret32, Secret32, Secret32), CoreError> {
    let zero_salt = [0u8; 32];
    let salt = rk_prev.unwrap_or(&zero_salt);
    let mut info = Vec::with_capacity(DOMAIN_EPOCH.len() + 1 + TH_LEN);
    info.extend_from_slice(DOMAIN_EPOCH);
    info.push(0);
    info.extend_from_slice(th);
    let ms = kdf::<96>(Some(salt), ss, &info)?;
    let mut rk = Zeroizing::new([0u8; 32]);
    let mut ck_ab = Zeroizing::new([0u8; 32]);
    let mut ck_ba = Zeroizing::new([0u8; 32]);
    rk.copy_from_slice(&ms[..32]);
    ck_ab.copy_from_slice(&ms[32..64]);
    ck_ba.copy_from_slice(&ms[64..]);
    Ok((rk, ck_ab, ck_ba))
}

/// `derive_epoch(role, rk_prev, ss, th, epoch)` (§17.1). `ss` is wiped by the
/// caller's `Zeroizing`; `ms` inside [`epoch_secrets`].
pub(crate) fn derive_epoch(
    role: Role,
    rk_prev: Option<&[u8; 32]>,
    ss: &[u8; 32],
    th: [u8; TH_LEN],
    epoch: u32,
) -> Result<Epoch, CoreError> {
    let (rk, ck_ab, ck_ba) = epoch_secrets(rk_prev, ss, &th)?;
    let (send_ck, recv_ck) = match role {
        Role::Inviter => (ck_ab, ck_ba),
        Role::Accepter => (ck_ba, ck_ab),
    };
    let send_seed = first_subchain_seed(&send_ck)?;
    let recv_seed = first_subchain_seed(&recv_ck)?;
    Ok(Epoch {
        epoch,
        rk,
        th,
        send_ck,
        recv_ck,
        send_seed,
        recv_seed,
    })
}

// ---------------------------------------------------------------------------
// The outer AEAD (§4.6)
// ---------------------------------------------------------------------------

/// `AEAD(mk, nonce, aad, olm_type ‖ olm_body)`.
pub(crate) fn seal_outer(
    mk: &[u8; 32],
    nonce: &[u8; PQ_NONCE_LEN],
    aad: &[u8],
    olm_type: OlmType,
    olm_body: &[u8],
) -> Result<Vec<u8>, CoreError> {
    let mut plaintext = Vec::with_capacity(1 + olm_body.len());
    plaintext.push(olm_type as u8);
    plaintext.extend_from_slice(olm_body);
    store::seal(mk, nonce, aad, &plaintext)
}

/// Inverse of [`seal_outer`]: `Corrupt` on a tag failure. Returns the raw
/// `olm_type ‖ olm_body` (the Olm type byte is checked by the caller).
pub(crate) fn open_outer(
    mk: &[u8; 32],
    nonce: &[u8; PQ_NONCE_LEN],
    aad: &[u8],
    sealed: &[u8],
) -> Result<Vec<u8>, CoreError> {
    store::open(mk, nonce, aad, sealed)
}

/// `SHA-256("FUZZZYINK_PQ_OPENED_V1" ‖ 0x00 ‖ u32(len aad) ‖ aad ‖ sealed)`,
/// first 16 bytes: names one exact protected blob (its header through the
/// slot, and the sealed part with its tag). Only a blob that passed every
/// check is remembered, so a match proves the pasted bytes are one this
/// device already opened — a changed header or body does not match (§9.6).
pub(crate) fn opened_fingerprint(aad: &[u8], sealed: &[u8]) -> [u8; 16] {
    let mut hasher = Sha256::new();
    hasher.update(b"FUZZZYINK_PQ_OPENED_V1");
    hasher.update([0u8]);
    hasher.update(u32::try_from(aad.len()).unwrap_or(u32::MAX).to_be_bytes());
    hasher.update(aad);
    hasher.update(sealed);
    let digest: [u8; 32] = hasher.finalize().into();
    let mut out = [0u8; 16];
    out.copy_from_slice(&digest[..16]);
    out
}

/// `SHA-256(kem_ct)`, the `answer_ct_hash` of the inner header.
pub(crate) fn ct_hash(ct: &[u8]) -> [u8; 32] {
    Sha256::digest(ct).into()
}

// ---------------------------------------------------------------------------
// State (§12.1)
// ---------------------------------------------------------------------------

/// The sending chain of the newest epoch: `ck` stands at index `n`, `seed`
/// is the seed of the sub-chain after `n`'s (§4.5).
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PqSendChain {
    pub epoch: u32,
    pub ck: [u8; 32],
    pub n: u32,
    pub seed: [u8; 32],
}

impl PqSendChain {
    /// The chain of an installed epoch, at index 0.
    pub(crate) fn new(epoch: u32, ck: &[u8; 32], seed: &[u8; 32]) -> Self {
        Self {
            epoch,
            ck: *ck,
            n: 0,
            seed: *seed,
        }
    }

    /// A field-by-field copy, wiped on drop like the original.
    pub(crate) fn copy(&self) -> Self {
        Self {
            epoch: self.epoch,
            ck: self.ck,
            n: self.n,
            seed: self.seed,
        }
    }

    /// `(n, mk_n)` for the next message, and the chain moved to `n + 1`
    /// (into the next sub-chain when `n + 1` starts one). `Internal` at the
    /// end of the index space.
    pub(crate) fn next_key(&mut self) -> Result<(u32, Secret32), CoreError> {
        let n = self.n;
        let after = n.checked_add(1).ok_or(CoreError::Internal)?;
        let (next_ck, mk) = step(&self.ck)?;
        self.ck = *next_ck;
        self.n = after;
        if after.is_multiple_of(PQ_SUBCHAIN_LEN) {
            let (head, seed) = next_subchain(&self.seed)?;
            self.ck = *head;
            self.seed = *seed;
        }
        Ok((n, mk))
    }
}

/// One receiving chain: `ck` stands at index `next`, `seed` is the seed of
/// the sub-chain after `next`'s (§4.5); `skipped` holds the message keys of
/// indexes below `next` that were derived and not used yet.
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PqRecvChain {
    pub epoch: u32,
    pub ck: [u8; 32],
    pub next: u32,
    #[serde(deserialize_with = "secret_serde::skipped")]
    pub skipped: Vec<(u32, [u8; 32])>,
    pub seed: [u8; 32],
}

/// An own offer: the seed of the key sent to the partner for `epoch`.
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PqOffer {
    pub epoch: u32,
    #[serde(deserialize_with = "secret_serde::seed")]
    pub seed: Vec<u8>,
    pub skip: u8,
}

/// A pending answer: the ciphertext repeated on every message of `epoch`
/// until the partner shows it installed the epoch.
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PqAnswer {
    pub epoch: u32,
    pub ct: Vec<u8>,
}

/// What this device needs to answer its partner's offer for `epoch` again
/// (§8.2), kept from its answer only until the partner is seen using the
/// epoch (the commit that also drops the pending answer) or the next epoch
/// is installed. A partner whose state file was put back to before its offer
/// draws a new seed for the same epoch and can never open the first answer,
/// so an offer for this epoch with another key is answered again from the
/// same `rk_{e-1}` and `th_{e-1}`.
///
/// One message cannot tell which of two keys the partner still holds (a late
/// message from before the restore carries the lost key), so no derivation
/// is thrown away while the question is open: the ones not in use wait in
/// `aside`, an offer naming one of them brings it back unchanged, and the
/// partner's first message on the epoch settles it — the derivation that
/// opens it stays, everything else here is dropped, and no later offer for
/// this epoch is honoured.
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PqAnswered {
    pub epoch: u32,
    /// SHA-256 of the encapsulation key of the derivation in use.
    pub ek_hash: [u8; 32],
    /// The root key and transcript the epoch was derived from (`None` for
    /// epoch 1 of an upgraded chat).
    pub rk_prev: Option<[u8; 32]>,
    pub th_prev: Option<Vec<u8>>,
    /// The derivations of `epoch` for other keys this device answered and
    /// sent the answer of, at most [`PQ_MAX_ANSWERED_KEYS`]` - 1`; absent
    /// from the file while empty.
    #[serde(
        default,
        skip_serializing_if = "Vec::is_empty",
        deserialize_with = "secret_serde::aside"
    )]
    pub aside: Vec<PqAside>,
}

/// One derivation of an answered epoch that is not in use (see
/// [`PqAnswered`]): everything the answer replaced in the chat's state,
/// exactly as it stood, so coming back to it reuses no index and makes no
/// new key.
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PqAside {
    /// SHA-256 of the encapsulation key this derivation answered.
    pub ek_hash: [u8; 32],
    pub rk: [u8; 32],
    pub th: Vec<u8>,
    pub send: PqSendChain,
    pub recv: PqRecvChain,
    /// The answer's ciphertext, sent again while this derivation is in use.
    pub ct: Vec<u8>,
}

impl PqAside {
    fn try_clone_zeroizing(&self) -> Self {
        Self {
            ek_hash: self.ek_hash,
            rk: self.rk,
            th: exact(&self.th),
            send: self.send.copy(),
            recv: self.recv.try_clone_zeroizing(),
            ct: exact(&self.ct),
        }
    }
}

/// The post-quantum state of one chat. Neither `Debug` nor `Clone`: copies
/// are made only by [`PqState::try_clone_zeroizing`] (§4.8).
#[derive(Serialize, Deserialize, Zeroize, ZeroizeOnDrop)]
pub struct PqState {
    pub born: bool,
    pub peer_capable: bool,
    pub epoch: u32,
    pub rk: Option<[u8; 32]>,
    pub th: Option<Vec<u8>>,
    pub bind: Option<Vec<u8>>,
    pub send: Option<PqSendChain>,
    #[serde(deserialize_with = "secret_serde::recv_chains")]
    pub recv: Vec<PqRecvChain>,
    pub since_epoch: u32,
    pub my_since: Option<u64>,
    pub peer_since: Option<u64>,
    #[serde(deserialize_with = "secret_serde::optional_seed")]
    pub pairing_seed: Option<Vec<u8>>,
    pub commit_ctx: Option<[u8; 32]>,
    pub offer: Option<PqOffer>,
    pub answer: Option<PqAnswer>,
    pub verified_pq: bool,
    /// See [`PqAnswered`]; absent from the file while `None`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub answered: Option<PqAnswered>,
    /// Fingerprints ([`opened_fingerprint`]) of the last [`PQ_WINDOW`]
    /// protected messages and file headers this device accepted, oldest
    /// first: what lets peek name the chat of one pasted again (§9.6).
    /// Absent from the file while empty.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub opened: Vec<[u8; 16]>,
}

impl Default for PqState {
    /// The empty state. `recv` is reserved for every chain it can ever hold
    /// at once (an install pushes before it prunes), so adding a chain never
    /// moves the others and leaves their keys in a freed buffer.
    fn default() -> Self {
        Self {
            born: false,
            peer_capable: false,
            epoch: 0,
            rk: None,
            th: None,
            bind: None,
            send: None,
            recv: Vec::with_capacity(RECV_CAPACITY),
            since_epoch: 0,
            my_since: None,
            peer_since: None,
            pairing_seed: None,
            commit_ctx: None,
            offer: None,
            answer: None,
            verified_pq: false,
            answered: None,
            opened: Vec::new(),
        }
    }
}

/// Receiving chains held at once, at most: five kept and one being installed.
const RECV_CAPACITY: usize = PQ_MAX_RECV_EPOCHS + 1;
/// Skipped keys held by one chain, at most (the window less the newest).
const SKIPPED_CAPACITY: usize = PQ_WINDOW as usize;
/// Derivations set aside by one [`PqAnswered`], at most.
const ASIDE_CAPACITY: usize = PQ_MAX_ANSWERED_KEYS - 1;

/// Makes room for `capacity` entries in `vec` without leaving its contents in
/// a freed buffer: a growing `Vec` frees the old buffer unwiped, so the
/// entries are copied into a new buffer and the old one is wiped first.
fn reserve_wiped<T: Zeroize>(
    vec: &mut Vec<T>,
    capacity: usize,
    copy: impl Fn(&T) -> T,
) -> Result<(), CoreError> {
    if vec.capacity() >= capacity {
        return Ok(());
    }
    let mut fresh = Vec::new();
    fresh
        .try_reserve_exact(capacity.max(vec.len()))
        .map_err(|_| CoreError::Internal)?;
    fresh.extend(vec.iter().map(copy));
    let mut old = std::mem::replace(vec, fresh);
    old.zeroize();
    Ok(())
}

/// Deserialisers for the secret parts of [`PqState`]: each fills a buffer
/// reserved at its final size up front, so parsing a state file never grows
/// one and leaves a piece of a seed or key behind in freed heap memory (serde
/// starts a sequence at capacity 0 and doubles). Longer input than a buffer
/// may hold is an error (the state is then `Corrupt`), never a growth.
mod secret_serde {
    use std::fmt;
    use std::marker::PhantomData;

    use serde::de::{Deserialize, Deserializer, Error, SeqAccess, Visitor};
    use zeroize::{Zeroize, Zeroizing};

    use super::{
        PqAside, PqRecvChain, ASIDE_CAPACITY, KEM_SEED_LEN, RECV_CAPACITY, SKIPPED_CAPACITY,
    };

    struct Bounded<T> {
        capacity: usize,
        item: PhantomData<T>,
    }

    impl<'de, T: Deserialize<'de> + Zeroize> Visitor<'de> for Bounded<T> {
        type Value = Vec<T>;

        fn expecting(&self, formatter: &mut fmt::Formatter) -> fmt::Result {
            write!(formatter, "a sequence of at most {} items", self.capacity)
        }

        fn visit_seq<A: SeqAccess<'de>>(self, mut seq: A) -> Result<Vec<T>, A::Error> {
            let mut out = Zeroizing::new(Vec::new());
            out.try_reserve_exact(self.capacity)
                .map_err(|_| A::Error::custom("out of memory"))?;
            while let Some(item) = seq.next_element::<T>()? {
                if out.len() == self.capacity {
                    let mut item = item;
                    item.zeroize();
                    return Err(A::Error::invalid_length(out.len() + 1, &self));
                }
                out.push(item);
            }
            Ok(std::mem::take(&mut *out))
        }
    }

    fn bounded<'de, D, T>(deserializer: D, capacity: usize) -> Result<Vec<T>, D::Error>
    where
        D: Deserializer<'de>,
        T: Deserialize<'de> + Zeroize,
    {
        deserializer.deserialize_seq(Bounded {
            capacity,
            item: PhantomData,
        })
    }

    pub fn seed<'de, D: Deserializer<'de>>(deserializer: D) -> Result<Vec<u8>, D::Error> {
        bounded(deserializer, KEM_SEED_LEN)
    }

    pub fn skipped<'de, D: Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Vec<(u32, [u8; 32])>, D::Error> {
        bounded(deserializer, SKIPPED_CAPACITY)
    }

    pub fn aside<'de, D: Deserializer<'de>>(deserializer: D) -> Result<Vec<PqAside>, D::Error> {
        bounded(deserializer, ASIDE_CAPACITY)
    }

    pub fn recv_chains<'de, D: Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Vec<PqRecvChain>, D::Error> {
        bounded(deserializer, RECV_CAPACITY)
    }

    struct OptionalSeed;

    impl<'de> Visitor<'de> for OptionalSeed {
        type Value = Option<Vec<u8>>;

        fn expecting(&self, formatter: &mut fmt::Formatter) -> fmt::Result {
            formatter.write_str("null or a seed")
        }

        fn visit_none<E: Error>(self) -> Result<Self::Value, E> {
            Ok(None)
        }

        fn visit_unit<E: Error>(self) -> Result<Self::Value, E> {
            Ok(None)
        }

        fn visit_some<D: Deserializer<'de>>(
            self,
            deserializer: D,
        ) -> Result<Self::Value, D::Error> {
            seed(deserializer).map(Some)
        }
    }

    pub fn optional_seed<'de, D: Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Option<Vec<u8>>, D::Error> {
        deserializer.deserialize_option(OptionalSeed)
    }
}

/// A copy of a byte string into an exactly sized buffer (no spare capacity
/// holding an unwiped tail).
fn exact(bytes: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(bytes.len());
    out.extend_from_slice(bytes);
    out
}

impl PqRecvChain {
    fn try_clone_zeroizing(&self) -> Self {
        let mut skipped = Vec::with_capacity(SKIPPED_CAPACITY.max(self.skipped.len()));
        skipped.extend(self.skipped.iter().copied());
        Self {
            epoch: self.epoch,
            ck: self.ck,
            next: self.next,
            skipped,
            seed: self.seed,
        }
    }

    /// The chain of an installed epoch, at index 0.
    pub(crate) fn new(epoch: u32, ck: &[u8; 32], seed: &[u8; 32]) -> Self {
        Self {
            epoch,
            ck: *ck,
            next: 0,
            skipped: Vec::with_capacity(SKIPPED_CAPACITY),
            seed: *seed,
        }
    }

    /// Moves `ck` (standing at `position`) one index on, into the next
    /// sub-chain when the new position starts one; returns `mk_position`.
    fn advance(&mut self, position: u32) -> Result<Secret32, CoreError> {
        let (next_ck, mk) = step(&self.ck)?;
        self.ck = *next_ck;
        if position.wrapping_add(1).is_multiple_of(PQ_SUBCHAIN_LEN) {
            self.switch_subchain()?;
        }
        Ok(mk)
    }

    fn switch_subchain(&mut self) -> Result<(), CoreError> {
        let (head, seed) = next_subchain(&self.seed)?;
        self.ck = *head;
        self.seed = *seed;
        Ok(())
    }
}

impl PqState {
    /// A field-by-field working copy (§4.8): arrays copied, byte strings into
    /// exactly sized buffers, never through serde. Wiped on drop like the
    /// original, so every exit of a failed receive wipes it.
    pub fn try_clone_zeroizing(&self) -> Result<PqState, CoreError> {
        let mut recv = Vec::new();
        recv.try_reserve_exact(RECV_CAPACITY.max(self.recv.len()))
            .map_err(|_| CoreError::Internal)?;
        recv.extend(self.recv.iter().map(PqRecvChain::try_clone_zeroizing));
        Ok(PqState {
            born: self.born,
            peer_capable: self.peer_capable,
            epoch: self.epoch,
            rk: self.rk,
            th: self.th.as_deref().map(exact),
            bind: self.bind.as_deref().map(exact),
            send: self.send.as_ref().map(PqSendChain::copy),
            recv,
            since_epoch: self.since_epoch,
            my_since: self.my_since,
            peer_since: self.peer_since,
            pairing_seed: self.pairing_seed.as_deref().map(exact),
            commit_ctx: self.commit_ctx,
            offer: self.offer.as_ref().map(|offer| PqOffer {
                epoch: offer.epoch,
                seed: exact(&offer.seed),
                skip: offer.skip,
            }),
            answer: self.answer.as_ref().map(|answer| PqAnswer {
                epoch: answer.epoch,
                ct: exact(&answer.ct),
            }),
            verified_pq: self.verified_pq,
            answered: match &self.answered {
                None => None,
                Some(answered) => {
                    let mut aside = Vec::new();
                    aside
                        .try_reserve_exact(ASIDE_CAPACITY.max(answered.aside.len()))
                        .map_err(|_| CoreError::Internal)?;
                    aside.extend(answered.aside.iter().map(PqAside::try_clone_zeroizing));
                    Some(PqAnswered {
                        epoch: answered.epoch,
                        ek_hash: answered.ek_hash,
                        rk_prev: answered.rk_prev,
                        th_prev: answered.th_prev.as_deref().map(exact),
                        aside,
                    })
                }
            },
            opened: self.opened.clone(),
        })
    }

    /// The load invariants of §12.1, each `Corrupt` when broken.
    pub fn check(&self, role: Role, has_session: bool) -> Result<(), CoreError> {
        let bad = Err(CoreError::Corrupt);
        let len_ok =
            |value: &Option<Vec<u8>>, len: usize| value.as_ref().is_none_or(|v| v.len() == len);
        if !len_ok(&self.th, TH_LEN)
            || !len_ok(&self.bind, TH_LEN)
            || !len_ok(&self.pairing_seed, KEM_SEED_LEN)
        {
            return bad;
        }
        let installed = self.epoch >= 1;
        let all_present = self.rk.is_some()
            && self.th.is_some()
            && self.bind.is_some()
            && self.send.is_some()
            && self.my_since.is_some();
        let none_present = self.rk.is_none()
            && self.th.is_none()
            && self.bind.is_none()
            && self.send.is_none()
            && self.my_since.is_none();
        if installed && !all_present || !installed && !none_present {
            return bad;
        }
        if let Some(send) = &self.send {
            if send.epoch != self.epoch {
                return bad;
            }
        }
        if self.recv.len() > PQ_MAX_RECV_EPOCHS
            || self
                .recv
                .windows(2)
                .any(|pair| pair[0].epoch >= pair[1].epoch)
            || self
                .recv
                .iter()
                .any(|chain| chain.epoch == 0 || chain.epoch > self.epoch)
        {
            return bad;
        }
        if let Some(offer) = &self.offer {
            if Some(offer.epoch) != self.epoch.checked_add(1) || offer.seed.len() != KEM_SEED_LEN {
                return bad;
            }
        }
        if let Some(answer) = &self.answer {
            if answer.epoch != self.epoch || answer.ct.len() != KEM_CT_LEN {
                return bad;
            }
        }
        if let Some(answered) = &self.answered {
            let first = answered.epoch == 1;
            if answered.epoch != self.epoch
                || first != answered.rk_prev.is_none()
                || first != answered.th_prev.is_none()
                || !len_ok(&answered.th_prev, TH_LEN)
            {
                return bad;
            }
            // Derivations wait aside only while the answer is still out.
            if answered.aside.len() > ASIDE_CAPACITY
                || !answered.aside.is_empty() && self.answer.is_none()
            {
                return bad;
            }
            for (index, kept) in answered.aside.iter().enumerate() {
                let repeated = kept.ek_hash == answered.ek_hash
                    || answered.aside[..index]
                        .iter()
                        .any(|other| other.ek_hash == kept.ek_hash);
                if repeated
                    || kept.th.len() != TH_LEN
                    || kept.ct.len() != KEM_CT_LEN
                    || kept.send.epoch != answered.epoch
                    || kept.recv.epoch != answered.epoch
                {
                    return bad;
                }
            }
        }
        if self.opened.len() > PQ_WINDOW as usize {
            return bad;
        }
        if self.pairing_seed.is_some() && (role != Role::Inviter || has_session) {
            return bad;
        }
        if self.commit_ctx.is_some() && (role != Role::Accepter || !self.born) {
            return bad;
        }
        Ok(())
    }

    /// `install(pq, send_counter, E, recv_chain)` (§17.1), then the pruning of
    /// §8.5 in the same write.
    pub(crate) fn install(
        &mut self,
        send_counter: u64,
        epoch: Epoch,
        recv_chain: Option<PqRecvChain>,
    ) {
        self.epoch = epoch.epoch;
        self.rk = Some(*epoch.rk);
        self.th = Some(epoch.th.to_vec());
        if epoch.epoch == 1 && self.bind.is_none() {
            self.bind = Some(epoch.th.to_vec());
        }
        // Replacing the option drops (and wipes) the old sending chain.
        self.send = Some(PqSendChain::new(
            epoch.epoch,
            &epoch.send_ck,
            &epoch.send_seed,
        ));
        let chain = recv_chain
            .unwrap_or_else(|| PqRecvChain::new(epoch.epoch, &epoch.recv_ck, &epoch.recv_seed));
        // Keep `recv` ascending; an installed epoch is always the newest.
        self.recv.retain(|existing| existing.epoch != chain.epoch);
        // Never grow `recv` in place (its chain keys would stay in the freed
        // buffer); the state is built with room for this push.
        if self.recv.len() == self.recv.capacity() {
            let _ = reserve_wiped(
                &mut self.recv,
                RECV_CAPACITY,
                PqRecvChain::try_clone_zeroizing,
            );
        }
        self.recv.push(chain);
        self.offer = None;
        self.pairing_seed = None;
        self.answered = None;
        self.since_epoch = 0;
        if self.my_since.is_none() {
            self.my_since = Some(send_counter);
        }
        self.prune();
    }

    /// §8.5: drop a receiving chain once the newer chains together advanced
    /// by [`PQ_WINDOW`] indexes, then keep at most [`PQ_MAX_RECV_EPOCHS`].
    pub(crate) fn prune(&mut self) {
        let mut newer_sum: u64 = 0;
        let mut keep = vec![true; self.recv.len()];
        for (index, chain) in self.recv.iter().enumerate().rev() {
            if newer_sum >= u64::from(PQ_WINDOW) {
                keep[index] = false;
            }
            newer_sum += u64::from(chain.next);
        }
        let mut index = 0;
        self.recv.retain(|_| {
            let kept = keep[index];
            index += 1;
            kept
        });
        while self.recv.len() > PQ_MAX_RECV_EPOCHS {
            self.recv.remove(0);
        }
    }

    /// Remembers an accepted protected blob (§9.6), dropping the oldest
    /// beyond [`PQ_WINDOW`].
    pub(crate) fn remember_opened(&mut self, fingerprint: [u8; 16]) {
        if self.opened.len() >= PQ_WINDOW as usize {
            self.opened.remove(0);
        }
        self.opened.push(fingerprint);
    }

    /// Whether this device accepted exactly this blob (§9.6).
    pub(crate) fn was_opened(&self, fingerprint: &[u8; 16]) -> bool {
        self.opened
            .iter()
            .any(|seen| bool::from(seen.ct_eq(fingerprint)))
    }

    /// The receiving chain of `epoch`, if kept.
    pub(crate) fn recv_chain_mut(&mut self, epoch: u32) -> Option<&mut PqRecvChain> {
        self.recv.iter_mut().find(|chain| chain.epoch == epoch)
    }

    /// The `(epoch, ek)` of the offer this message carries, if any, under the
    /// resend rule of §8.2 for an installed epoch (`epoch >= 1`), or the
    /// trigger of §8.1 when no offer is out. Mutates the offer's skip counter
    /// (or creates the offer): call on a working copy.
    pub(crate) fn offer_to_send(
        &mut self,
        role: Role,
    ) -> Result<Option<(u32, Vec<u8>)>, CoreError> {
        if let Some(offer) = self.offer.as_mut() {
            if offer.skip == 0 {
                offer.skip = PQ_OFFER_RESEND - 1;
                return Ok(Some((offer.epoch, kem_ek(&offer.seed)?)));
            }
            offer.skip -= 1;
            return Ok(None);
        }
        let threshold = match role {
            Role::Inviter => PQ_REKEY_AFTER_INVITER,
            Role::Accepter => PQ_REKEY_AFTER_ACCEPTER,
        };
        if self.answer.is_none() && self.epoch < u32::MAX && self.since_epoch >= threshold {
            let seed = new_seed()?;
            let epoch = self.epoch + 1;
            let ek = kem_ek(&seed)?;
            self.offer = Some(PqOffer {
                epoch,
                seed: exact(&seed),
                skip: PQ_OFFER_RESEND - 1,
            });
            return Ok(Some((epoch, ek)));
        }
        Ok(None)
    }

    /// The upgrade offer of a classical chat (§7.2, §9.1 step 2): created
    /// once, sent on every classical message while the epoch is 0.
    pub(crate) fn upgrade_offer(&mut self) -> Result<Option<(u32, Vec<u8>)>, CoreError> {
        if !self.peer_capable || self.epoch != 0 {
            return Ok(None);
        }
        if self.offer.is_none() {
            let seed = new_seed()?;
            self.offer = Some(PqOffer {
                epoch: 1,
                seed: exact(&seed),
                skip: 0,
            });
        }
        let offer = self.offer.as_ref().ok_or(CoreError::Internal)?;
        Ok(Some((offer.epoch, kem_ek(&offer.seed)?)))
    }

    /// `apply_offer(pq, state, x, ek)` (§17.4), after the carrying message
    /// passed every check: ignore a stale offer or one that loses the
    /// tie-break; an offer for the epoch this device answered and has not yet
    /// seen its partner use goes to [`PqState::offered_again`] (§8.2);
    /// otherwise encapsulate, install `x` and keep the answer.
    pub(crate) fn apply_offer(
        &mut self,
        role: Role,
        ids: &ChatIds<'_>,
        send_counter: u64,
        x: u32,
        ek: &[u8],
    ) -> Result<(), CoreError> {
        if x <= self.epoch {
            if x == self.epoch {
                return self.offered_again(role, ids, send_counter, x, ek);
            }
            return Ok(());
        }
        if self.offer.is_some() && role == Role::Inviter {
            return Ok(());
        }
        if Some(x) != self.epoch.checked_add(1) {
            // Checked before the commit by the receive paths; a second line.
            return Err(CoreError::Corrupt);
        }
        self.offer = None;
        let rk_prev = self.rk;
        let th_prev = self.th.as_deref().map(exact);
        let aside = Vec::with_capacity(ASIDE_CAPACITY);
        self.answer_with(role, ids, send_counter, x, ek, rk_prev, th_prev, aside)
    }

    /// Encapsulates to `ek`, derives epoch `x` from `rk_prev` / `th_prev`,
    /// installs it and keeps the answer and what [`PqAnswered`] needs
    /// (`aside` carried over from an earlier answer of the same epoch).
    #[allow(clippy::too_many_arguments)]
    fn answer_with(
        &mut self,
        role: Role,
        ids: &ChatIds<'_>,
        send_counter: u64,
        x: u32,
        ek: &[u8],
        rk_prev: Option<[u8; 32]>,
        th_prev: Option<Vec<u8>>,
        aside: Vec<PqAside>,
    ) -> Result<(), CoreError> {
        // Owned here first, so an early return wipes it.
        let mut answered = PqAnswered {
            epoch: x,
            ek_hash: ek_hash(ek),
            rk_prev,
            th_prev,
            aside,
        };
        let (ct, ss) = kem_encaps(ek)?;
        let offerer = peer_direction_byte(role);
        let th = th_rekey(ids, offerer, x, answered.th_prev.as_deref(), ek, &ct)?;
        let epoch = derive_epoch(role, answered.rk_prev.as_ref(), &ss, th, x)?;
        drop(ss);
        self.install(send_counter, epoch, None);
        self.answer = Some(PqAnswer { epoch: x, ct });
        reserve_wiped(
            &mut answered.aside,
            ASIDE_CAPACITY,
            PqAside::try_clone_zeroizing,
        )?;
        self.answered = Some(answered);
        Ok(())
    }

    /// The partner offered epoch `x` — the newest, which this device
    /// answered — once more (§8.2). Nothing happens unless the answer is
    /// still out: once the partner was seen using the epoch its key is
    /// settled for good. While it is out:
    /// - the key of the derivation in use: nothing (the offer repeated);
    /// - a key whose derivation was set aside: that derivation comes back as
    ///   it stood (no new encapsulation, no index used twice) and the one in
    ///   use is set aside;
    /// - a new key: the partner's state was put back to before its first
    ///   offer, so it can never open the earlier answer. The derivation in
    ///   use is set aside and the epoch is derived again from the same
    ///   previous root key and transcript and the new key. A derivation
    ///   whose answer never left this device (no message was sent under it)
    ///   is dropped instead of set aside, so only answers that were sent
    ///   count: beyond [`PQ_MAX_ANSWERED_KEYS`] of those a new key is not
    ///   answered. (Dropping one that was sent could drop the one the
    ///   partner installed, which nothing would repair.)
    ///
    /// For epoch 1 the number (`bind`) follows the derivation in use, and a
    /// quantum check made on another number is withdrawn. What this device
    /// sent under a derivation the partner cannot follow stays unreadable to
    /// it. Only the partner (or whoever holds a copy of its state) can send
    /// an authenticated offer, so nobody else can make this happen.
    fn offered_again(
        &mut self,
        role: Role,
        ids: &ChatIds<'_>,
        send_counter: u64,
        x: u32,
        ek: &[u8],
    ) -> Result<(), CoreError> {
        let Some(answered) = self.answered.as_ref() else {
            return Ok(());
        };
        let pending = self.answer.as_ref().is_some_and(|answer| answer.epoch == x);
        if answered.epoch != x || !pending {
            return Ok(());
        }
        let hash = ek_hash(ek);
        if bool::from(answered.ek_hash.ct_eq(&hash)) {
            return Ok(());
        }
        let kept = answered
            .aside
            .iter()
            .position(|kept| bool::from(kept.ek_hash.ct_eq(&hash)));
        if let Some(index) = kept {
            return self.use_aside(index);
        }
        let rk_prev = answered.rk_prev;
        let th_prev = answered.th_prev.as_deref().map(exact);
        // An answer this device never sent (no message went out under its
        // derivation) reached nobody, so nobody can hold that derivation:
        // it is dropped, never kept in the place of one somebody may hold.
        // Offers alone, however many, therefore fill nothing.
        if let Some(answered) = self.answered.as_mut() {
            answered.aside.retain(|kept| kept.send.n != 0);
        }
        if self.send.as_ref().is_some_and(|send| send.n == 0) {
            self.drop_in_use()?;
        } else {
            let kept = self.answered.as_ref().map_or(0, |a| a.aside.len());
            if kept + 1 >= PQ_MAX_ANSWERED_KEYS {
                return Ok(());
            }
            self.set_aside()?;
        }
        let aside = match self.answered.as_mut() {
            Some(answered) => std::mem::take(&mut answered.aside),
            None => return Err(CoreError::Internal),
        };
        self.answer_with(role, ids, send_counter, x, ek, rk_prev, th_prev, aside)?;
        self.follow_first_epoch(x);
        Ok(())
    }

    /// For epoch 1 of an upgraded chat the number is the transcript of the
    /// derivation in use; a quantum check made on another one is withdrawn.
    fn follow_first_epoch(&mut self, x: u32) {
        if x == 1 && self.bind != self.th {
            self.bind = self.th.as_deref().map(exact);
            self.verified_pq = false;
        }
    }

    /// Moves the derivation in use of the answered epoch (its root key,
    /// transcript, both chains and the pending answer) into
    /// [`PqAnswered::aside`]. The caller puts another in its place before the
    /// state is used.
    fn set_aside(&mut self) -> Result<(), CoreError> {
        let answered = self.answered.as_mut().ok_or(CoreError::Internal)?;
        let x = answered.epoch;
        let position = self
            .recv
            .iter()
            .position(|chain| chain.epoch == x)
            .ok_or(CoreError::Internal)?;
        let send = self.send.take().ok_or(CoreError::Internal)?;
        let answer = self.answer.take().ok_or(CoreError::Internal)?;
        let rk = Zeroizing::new(self.rk.take().ok_or(CoreError::Internal)?);
        let th = self.th.take().ok_or(CoreError::Internal)?;
        if send.epoch != x || answer.epoch != x {
            return Err(CoreError::Internal);
        }
        let recv = self.recv.remove(position);
        reserve_wiped(
            &mut answered.aside,
            ASIDE_CAPACITY,
            PqAside::try_clone_zeroizing,
        )?;
        if answered.aside.len() >= ASIDE_CAPACITY {
            return Err(CoreError::Internal);
        }
        answered.aside.push(PqAside {
            ek_hash: answered.ek_hash,
            rk: *rk,
            th,
            send,
            recv,
            ct: exact(&answer.ct),
        });
        Ok(())
    }

    /// Drops the derivation in use of the answered epoch (its root key,
    /// transcript, both chains and the pending answer). Only for one whose
    /// answer never left this device; the caller puts another in its place
    /// before the state is used.
    fn drop_in_use(&mut self) -> Result<(), CoreError> {
        let x = self.answered.as_ref().ok_or(CoreError::Internal)?.epoch;
        let position = self
            .recv
            .iter()
            .position(|chain| chain.epoch == x)
            .ok_or(CoreError::Internal)?;
        let send = self.send.take().ok_or(CoreError::Internal)?;
        let answer = self.answer.take().ok_or(CoreError::Internal)?;
        let _rk = Zeroizing::new(self.rk.take().ok_or(CoreError::Internal)?);
        self.th.take().ok_or(CoreError::Internal)?;
        if send.epoch != x || answer.epoch != x || send.n != 0 {
            return Err(CoreError::Internal);
        }
        // Chains and answer are wiped as they drop.
        self.recv.remove(position);
        Ok(())
    }

    /// Makes the derivation at `index` of [`PqAnswered::aside`] the one in
    /// use, exactly as it was set aside, and sets the one in use aside.
    fn use_aside(&mut self, index: usize) -> Result<(), CoreError> {
        let answered = self.answered.as_mut().ok_or(CoreError::Internal)?;
        if index >= answered.aside.len() {
            return Err(CoreError::Internal);
        }
        let x = answered.epoch;
        let chosen = answered.aside.remove(index);
        self.set_aside()?;
        self.rk = Some(chosen.rk);
        self.th = Some(exact(&chosen.th));
        self.send = Some(chosen.send.copy());
        if self.recv.len() == self.recv.capacity() {
            reserve_wiped(
                &mut self.recv,
                RECV_CAPACITY,
                PqRecvChain::try_clone_zeroizing,
            )?;
        }
        // The answered epoch is the newest, so `recv` stays ascending.
        self.recv.push(chosen.recv.try_clone_zeroizing());
        self.answer = Some(PqAnswer {
            epoch: x,
            ct: exact(&chosen.ct),
        });
        if let Some(answered) = self.answered.as_mut() {
            answered.ek_hash = chosen.ek_hash;
        }
        self.follow_first_epoch(x);
        Ok(())
    }

    /// A message of `epoch` did not open on the receiving chain in use.
    /// While this device's answer for that epoch is still out, `open` is
    /// tried on the receiving chain of each derivation set aside (§8.2); the
    /// first that opens becomes the one in use and its result is returned.
    /// `None` when there is nothing to try or nothing opens. Call on a
    /// working copy: chains that were tried have moved.
    pub(crate) fn open_with_aside<T>(
        &mut self,
        epoch: u32,
        mut open: impl FnMut(&mut PqRecvChain) -> Result<T, CoreError>,
    ) -> Result<Option<T>, CoreError> {
        let Some(answered) = self.answered.as_mut() else {
            return Ok(None);
        };
        if answered.epoch != epoch {
            return Ok(None);
        }
        let mut found = None;
        for (index, kept) in answered.aside.iter_mut().enumerate() {
            if let Ok(value) = open(&mut kept.recv) {
                found = Some((index, value));
                break;
            }
        }
        match found {
            None => Ok(None),
            Some((index, value)) => {
                self.use_aside(index)?;
                Ok(Some(value))
            }
        }
    }

    /// The partner was seen using `epoch` (a message of it passed every
    /// check): a pending answer for it has arrived, and the question which
    /// key the partner holds is settled — the answer, the record for
    /// answering again and every derivation set aside are dropped (§8.2).
    pub(crate) fn partner_uses(&mut self, epoch: u32) {
        if self
            .answer
            .as_ref()
            .is_some_and(|answer| epoch >= answer.epoch)
        {
            self.answer = None;
        }
        if self
            .answered
            .as_ref()
            .is_some_and(|answered| epoch >= answered.epoch)
        {
            self.answered = None;
        }
    }
}

/// `SHA-256(ek)`, how [`PqAnswered`] remembers the answered key.
fn ek_hash(ek: &[u8]) -> [u8; 32] {
    Sha256::digest(ek).into()
}

/// The direction byte of this device's messages (and of its offers' role in a
/// re-key transcript): `0x00` for the inviter A, `0x01` for the accepter B.
pub(crate) fn our_direction_byte(role: Role) -> u8 {
    match role {
        Role::Inviter => 0x00,
        Role::Accepter => 0x01,
    }
}

/// The partner's direction byte.
pub(crate) fn peer_direction_byte(role: Role) -> u8 {
    our_direction_byte(role) ^ 1
}

// ---------------------------------------------------------------------------
// The outer index window (§10)
// ---------------------------------------------------------------------------

/// `recv_slot(chain, n)`: the message key of index `n`, advancing the chain
/// (on the caller's working copy). `TooOld` when `n` is more than
/// [`PQ_MAX_SUBCHAIN_JUMP`] sub-chains ahead or below the window, `Replay`
/// for an index already used (§10).
///
/// Going forward it keeps the keys of the last [`PQ_WINDOW`] indexes before
/// `n` and derives nothing older: whole sub-chains in between are jumped
/// with one KDF step each, so even a very long run of lost messages costs at
/// most about `PQ_MAX_SUBCHAIN_JUMP + PQ_SUBCHAIN_LEN + PQ_WINDOW` steps.
pub(crate) fn recv_slot(chain: &mut PqRecvChain, n: u32) -> Result<Secret32, CoreError> {
    if n >= chain.next {
        let after = n.checked_add(1).ok_or(CoreError::TooOld)?;
        // The first index whose key is kept (or used).
        let low = chain.next.max(after.saturating_sub(PQ_WINDOW));
        let jumps = low / PQ_SUBCHAIN_LEN - chain.next / PQ_SUBCHAIN_LEN;
        if jumps > PQ_MAX_SUBCHAIN_JUMP {
            return Err(CoreError::TooOld);
        }
        // Drop the keys that leave the window first, so the ones kept and the
        // ones added fit the reserved buffer and it never grows (a grown
        // buffer is freed unwiped, with the keys in it).
        for entry in chain
            .skipped
            .iter_mut()
            .filter(|(i, _)| n - *i >= PQ_WINDOW)
        {
            entry.1.zeroize();
        }
        chain.skipped.retain(|(i, _)| n - *i < PQ_WINDOW);
        reserve_wiped(&mut chain.skipped, SKIPPED_CAPACITY, |entry| *entry)?;
        let mut position = chain.next;
        if jumps > 0 {
            for _ in 0..jumps {
                chain.switch_subchain()?;
            }
            position = low - low % PQ_SUBCHAIN_LEN;
        }
        // Indexes before the window: stepped over, keys dropped at once.
        while position < low {
            chain.advance(position)?;
            position += 1;
        }
        let mut used = None;
        while position <= n {
            let mk = chain.advance(position)?;
            if position == n {
                used = Some(mk);
            } else {
                chain.skipped.push((position, *mk));
            }
            position += 1;
        }
        chain.next = after;
        used.ok_or(CoreError::Internal)
    } else {
        if chain.next - 1 - n >= PQ_WINDOW {
            return Err(CoreError::TooOld);
        }
        let position = chain
            .skipped
            .iter()
            .position(|(i, _)| *i == n)
            .ok_or(CoreError::Replay)?;
        let mk = Zeroizing::new(chain.skipped[position].1);
        chain.skipped[position].1.zeroize();
        chain.skipped.remove(position);
        Ok(mk)
    }
}

// Test-only: while on (per thread), this device sends exactly as the 1.1.7
// build did — no capability flag in the counter, never an offer — so a test
// can play a partner on an old app, or pin the classical Olm layer of a chat
// that never upgrades.
#[cfg(test)]
thread_local! {
    static EMULATE_1_1_7_SENDER: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Turns the 1.1.7 sender emulation on or off for this thread (tests only).
#[cfg(test)]
pub(crate) fn emulate_1_1_7_sender(on: bool) {
    EMULATE_1_1_7_SENDER.with(|cell| cell.set(on));
}

/// Whether the 1.1.7 sender emulation is on; always `false` outside tests.
pub(crate) fn emulating_1_1_7_sender() -> bool {
    #[cfg(test)]
    {
        EMULATE_1_1_7_SENDER.with(std::cell::Cell::get)
    }
    #[cfg(not(test))]
    {
        false
    }
}

#[cfg(test)]
pub(crate) mod tests;
