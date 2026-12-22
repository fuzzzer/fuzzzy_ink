//! Quick unlock without a stored password (PROTOCOL.md §10.2a).
//!
//! What the app puts behind the device's fingerprint or face check used to
//! be the master password (or a vault's own password) itself. Here it is a
//! random secret the crate draws: the store key — or a vault's key — is
//! wrapped under it (the `0x10` construction, its own role), the app keeps
//! the wrap in its secure storage and only the secret behind the biometric
//! check. The secret opens nothing but this one wrap on this one device, it
//! is no password of the user's, and the copy ends the moment the app
//! deletes the wrap — no biometric prompt and no key rotation needed.
//!
//! The secret has the recovery key's form (19 random bytes and a check
//! byte, as text) and is used the same way, as a password into Argon2id,
//! so it crosses the bridge exactly as the recovery key does.

use flutter_rust_bridge::frb;

use crate::api::core::CryptoCore;
use crate::api::vault::VaultKey;
use crate::error::CoreError;
use crate::master::RecoveryKey;
use crate::store;

/// Role of the store key under a quick-unlock secret.
const STORE_KEY_QUICK_AAD: &[u8] = b"store-key-quick-unlock";
/// Role of a vault key under a quick-unlock secret.
const VAULT_KEY_QUICK_AAD: &[u8] = b"vault-key-quick-unlock";

/// The AAD of a vault's quick-unlock copy: the role ‖ `0x00` ‖
/// SHA-256(`wrapped`), where `wrapped` is the vault key's stored wrapping
/// (the `0x10` or `0x20` in the vault metadata) at the time the copy is
/// made. The copy therefore opens only while the vault still stores exactly
/// that wrapping: a vault that got a new key (its own password,
/// [`crate::api::vault::vault_use_own_password`]) or whose wrapping was
/// replaced for any other reason no longer opens from an old copy, even one
/// an interrupted switch left behind. `UnsupportedFormat` / `Corrupt` when
/// `wrapped` is not a vault key wrapping.
fn vault_quick_aad(wrapped: &[u8]) -> Result<Vec<u8>, CoreError> {
    use sha2::{Digest, Sha256};
    crate::vault::wrapping_of(wrapped)?;
    let mut aad = Vec::with_capacity(VAULT_KEY_QUICK_AAD.len() + 1 + 32);
    aad.extend_from_slice(VAULT_KEY_QUICK_AAD);
    aad.push(0);
    aad.extend_from_slice(&Sha256::digest(wrapped));
    Ok(aad)
}

/// A new quick-unlock copy: the `secret` the app stores behind the biometric
/// check and the `wrap` it stores beside its other key wraps.
#[frb(non_opaque)]
pub struct QuickUnlock {
    /// 32 base32 characters in groups of four, drawn by the crate.
    pub secret: String,
    /// `0x10` — the key under `secret` (Argon2id).
    pub wrap: Vec<u8>,
}

fn unwrap(wrap: &[u8], secret: &str, aad: &[u8]) -> Result<store::Key32, CoreError> {
    let secret = RecoveryKey::parse(secret).map_err(|_| CoreError::WrongPassword)?;
    store::unwrap_key(wrap, secret.as_password(), aad)
}

impl CryptoCore {
    /// Makes a quick-unlock copy of the open store's key under a new random
    /// secret (one Argon2id run). The store and every other wrap stay as
    /// they are. A locked store is `StoreLocked`.
    pub fn create_quick_unlock(&self) -> Result<QuickUnlock, CoreError> {
        let store = self.opened()?;
        let secret = RecoveryKey::generate()?;
        let wrap = store.wrap_store_key(secret.as_password(), STORE_KEY_QUICK_AAD)?;
        Ok(QuickUnlock {
            secret: secret.text().to_string(),
            wrap,
        })
    }
}

/// Opens the store from a quick-unlock copy (one Argon2id run). A secret
/// that is not this wrap's, a malformed secret, a tampered wrap or a wrap of
/// another role (a vault's, a password wrap) is `WrongPassword`: the copy is
/// unusable and the app drops it; it is never a wrong password of the user's.
pub fn open_store_with_quick_unlock(
    store_dir: String,
    wrap: Vec<u8>,
    secret: String,
) -> Result<CryptoCore, CoreError> {
    let secret = zeroize::Zeroizing::new(secret);
    let store_key = unwrap(&wrap, &secret, STORE_KEY_QUICK_AAD)?;
    CryptoCore::open_with(store_dir, store_key)
}

impl VaultKey {
    /// Makes a quick-unlock copy of this unlocked vault key under a new
    /// random secret (one Argon2id run), bound to `wrapped`: the vault key's
    /// wrapping as the vault metadata stores it now. The copy opens only
    /// while the vault still stores that wrapping (see
    /// [`vault_unlock_with_quick_unlock`]). A closed handle is
    /// `StoreLocked`; a `wrapped` that is no vault key wrapping is
    /// `UnsupportedFormat` or `Corrupt`.
    pub fn create_quick_unlock(&self, wrapped: Vec<u8>) -> Result<QuickUnlock, CoreError> {
        let key = self.unlocked()?;
        let aad = vault_quick_aad(&wrapped)?;
        let secret = RecoveryKey::generate()?;
        let wrap = store::wrap_key_with(
            key,
            secret.as_password(),
            &aad,
            store::random_array()?,
            store::random_array()?,
        )?;
        Ok(QuickUnlock {
            secret: secret.text().to_string(),
            wrap,
        })
    }
}

/// Unlocks a vault from its quick-unlock copy (one Argon2id run). `wrapped`
/// is the vault key's wrapping read from the vault metadata **now**: the
/// copy opens only if it was made for exactly that wrapping, so a copy of a
/// key the vault no longer uses — left behind by an interrupted or failed
/// switch to the vault's own password, say — is `WrongPassword` like any
/// other copy that no longer opens, and the app drops it; the vault stays
/// locked and nothing is ever sealed under a dead key. Other failures as
/// [`open_store_with_quick_unlock`].
pub fn vault_unlock_with_quick_unlock(
    wrap: Vec<u8>,
    secret: String,
    wrapped: Vec<u8>,
) -> Result<VaultKey, CoreError> {
    let secret = zeroize::Zeroizing::new(secret);
    let aad = vault_quick_aad(&wrapped).map_err(|_| CoreError::WrongPassword)?;
    let key = unwrap(&wrap, &secret, &aad)?;
    Ok(VaultKey::holding(key))
}

#[cfg(test)]
mod tests {
    use std::fs;

    use super::*;
    use crate::api::core::{create_master_key, open_store};
    use crate::api::vault::{
        vault_init_with_master, vault_open, vault_seal, vault_unlock, vault_use_own_password,
    };
    use crate::store::test_support::{err_of, temp_dir};

    const PASSWORD: &str = "correct horse battery staple";
    const CHAT: &str = "6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d";

    #[test]
    fn a_quick_unlock_copy_opens_the_same_store_without_the_password() {
        let dir = temp_dir();
        let store_dir = dir.to_string_lossy().into_owned();
        let mut setup = create_master_key(store_dir.clone(), PASSWORD.into()).unwrap();
        setup.core.create_invitation(CHAT.into()).unwrap();
        let copy = setup.core.create_quick_unlock().unwrap();
        assert!(!copy.secret.contains(PASSWORD));
        setup.core.close();

        let mut again =
            open_store_with_quick_unlock(store_dir.clone(), copy.wrap.clone(), copy.secret.clone())
                .unwrap();
        // The same store key: the chat made before opens.
        assert!(again.current_invitation(CHAT.into()).is_ok());
        again.close();

        // The password still opens it, and a second copy has another secret.
        let mut by_password = open_store(
            store_dir.clone(),
            setup.password_wrap.clone(),
            setup.store_wrap.clone(),
            PASSWORD.into(),
        )
        .unwrap();
        let second = by_password.create_quick_unlock().unwrap();
        assert_ne!(second.secret, copy.secret);
        assert_ne!(second.wrap, copy.wrap);
        by_password.close();

        // Each secret opens only its own wrap.
        assert_eq!(
            err_of(open_store_with_quick_unlock(
                store_dir.clone(),
                copy.wrap.clone(),
                second.secret
            )),
            CoreError::WrongPassword
        );
        // A malformed secret, the password itself and a tampered wrap.
        for secret in ["", "not a secret", PASSWORD] {
            assert_eq!(
                err_of(open_store_with_quick_unlock(
                    store_dir.clone(),
                    copy.wrap.clone(),
                    secret.into()
                )),
                CoreError::WrongPassword
            );
        }
        let mut tampered = copy.wrap.clone();
        let last = tampered.len() - 1;
        tampered[last] ^= 1;
        assert_eq!(
            err_of(open_store_with_quick_unlock(
                store_dir.clone(),
                tampered,
                copy.secret.clone()
            )),
            CoreError::WrongPassword
        );
        // The password wrap is no quick-unlock wrap, and the reverse.
        assert_eq!(
            err_of(open_store_with_quick_unlock(
                store_dir.clone(),
                setup.password_wrap.clone(),
                copy.secret.clone()
            )),
            CoreError::WrongPassword
        );
        assert_eq!(
            err_of(open_store(
                store_dir,
                copy.wrap,
                setup.store_wrap,
                copy.secret
            )),
            CoreError::WrongPassword
        );
        let _ = fs::remove_dir_all(dir);
    }

    #[test]
    fn a_locked_store_makes_no_copy() {
        let dir = temp_dir();
        let mut setup =
            create_master_key(dir.to_string_lossy().into_owned(), PASSWORD.into()).unwrap();
        setup.core.close();
        assert_eq!(
            setup.core.create_quick_unlock().err(),
            Some(CoreError::StoreLocked)
        );
        let _ = fs::remove_dir_all(dir);
    }

    #[test]
    fn a_vault_copy_unlocks_the_vault_and_nothing_else() {
        let dir = temp_dir();
        let store_dir = dir.to_string_lossy().into_owned();
        let mut setup = create_master_key(store_dir.clone(), PASSWORD.into()).unwrap();
        let mut vault =
            vault_init_with_master(setup.password_wrap.clone(), PASSWORD.into()).unwrap();
        let sealed = vault_seal(&vault.key, "item-1".into(), 1, b"note".to_vec()).unwrap();
        let copy = vault
            .key
            .create_quick_unlock(vault.wrapped.clone())
            .unwrap();
        vault.key.close();
        assert_eq!(
            vault.key.create_quick_unlock(vault.wrapped.clone()).err(),
            Some(CoreError::StoreLocked)
        );

        let unlocked = vault_unlock_with_quick_unlock(
            copy.wrap.clone(),
            copy.secret.clone(),
            vault.wrapped.clone(),
        )
        .unwrap();
        assert_eq!(
            vault_open(&unlocked, "item-1".into(), 1, sealed).unwrap(),
            b"note"
        );

        // A vault copy never opens the store, a store copy never a vault.
        assert_eq!(
            err_of(open_store_with_quick_unlock(
                store_dir,
                copy.wrap.clone(),
                copy.secret.clone()
            )),
            CoreError::WrongPassword
        );
        let store_copy = setup.core.create_quick_unlock().unwrap();
        assert_eq!(
            err_of(vault_unlock_with_quick_unlock(
                store_copy.wrap,
                store_copy.secret,
                vault.wrapped.clone()
            )),
            CoreError::WrongPassword
        );
        assert_eq!(
            err_of(vault_unlock_with_quick_unlock(
                copy.wrap,
                "AAAA".into(),
                vault.wrapped
            )),
            CoreError::WrongPassword
        );
        setup.core.close();
        let _ = fs::remove_dir_all(dir);
    }

    /// Security analysis round 2: a copy left behind by a switch to the
    /// vault's own password (a kill or a storage error between the committed
    /// switch and the clean-up) held the old key, opened the vault with it
    /// and had new items sealed under a key nothing else opens.
    #[test]
    fn a_copy_of_a_key_the_vault_no_longer_uses_does_not_open_it() {
        const OWN: &str = "the vault's own password";
        let dir = temp_dir();
        let mut setup =
            create_master_key(dir.to_string_lossy().into_owned(), PASSWORD.into()).unwrap();
        let vault = vault_init_with_master(setup.password_wrap.clone(), PASSWORD.into()).unwrap();
        let copy = vault
            .key
            .create_quick_unlock(vault.wrapped.clone())
            .unwrap();

        // The switch: a new key, a new wrapping in the vault metadata. The
        // copy is still in the app's storage.
        let switched = vault_use_own_password(
            &setup.core,
            setup.password_wrap.clone(),
            PASSWORD.into(),
            vault.wrapped.clone(),
            OWN.into(),
        )
        .unwrap();
        assert_eq!(
            err_of(vault_unlock_with_quick_unlock(
                copy.wrap.clone(),
                copy.secret.clone(),
                switched.wrapped.clone()
            )),
            CoreError::WrongPassword,
            "the stale copy is refused: the app drops it and stays locked"
        );
        // It was made for the old wrapping only, which the vault no longer
        // stores; a copy made after the switch opens the new key.
        let fresh = switched
            .key
            .create_quick_unlock(switched.wrapped.clone())
            .unwrap();
        let sealed = vault_seal(&switched.key, "item-1".into(), 1, b"note".to_vec()).unwrap();
        let unlocked =
            vault_unlock_with_quick_unlock(fresh.wrap, fresh.secret, switched.wrapped.clone())
                .unwrap();
        assert_eq!(
            vault_open(&unlocked, "item-1".into(), 1, sealed.clone()).unwrap(),
            b"note"
        );
        let by_password = vault_unlock(OWN.into(), switched.wrapped.clone()).unwrap();
        assert_eq!(
            vault_open(&by_password, "item-1".into(), 1, sealed).unwrap(),
            b"note"
        );
        // Anything that is not a vault key wrapping binds nothing.
        assert!(switched.key.create_quick_unlock(Vec::new()).is_err());
        assert_eq!(
            err_of(vault_unlock_with_quick_unlock(
                copy.wrap,
                copy.secret,
                Vec::new()
            )),
            CoreError::WrongPassword
        );
        setup.core.close();
        let _ = fs::remove_dir_all(dir);
    }
}
