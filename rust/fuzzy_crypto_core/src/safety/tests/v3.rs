//! Safety number version 3 (PQ_LAYER.md §11.1, §11.5, §12.1).

use crate::error::CoreError;
use crate::formats::SIGNATURE_LEN;
use crate::pq::tests::support::*;
use crate::pq::th_pairing;
use crate::safety::{
    mark_verified, safety_number, safety_number_for, safety_number_v3_for, SAFETY_NUMBER_VERSION,
    SAFETY_NUMBER_VERSION_PQ,
};

#[test]
fn differs_when_the_kem_key_or_ciphertext_is_swapped() {
    let (a, b) = born_pair(CHAT_X);
    let invitation = a.last_invitation.clone().unwrap();
    let acceptance = b.last_acceptance.clone().unwrap();
    let signed_i = &invitation[..invitation.len() - SIGNATURE_LEN];
    let signed_r = &acceptance[..acceptance.len() - SIGNATURE_LEN];
    let bind = th_pairing(signed_i, signed_r).unwrap();
    assert_eq!(a.pq().unwrap().bind.as_deref(), Some(&bind[..]));
    let honest = safety_number_v3_for(CHAT_X, &a.our_ed25519, &b.our_ed25519, &bind);
    assert_eq!(
        safety_number(&a).unwrap(),
        (SAFETY_NUMBER_VERSION_PQ, honest.clone())
    );
    assert_eq!(
        safety_number(&b).unwrap(),
        (SAFETY_NUMBER_VERSION_PQ, honest.clone())
    );
    // The identity keys alone (version 1) cannot tell these apart.
    let v1 = safety_number_for(CHAT_X, &a.our_ed25519, &b.our_ed25519);
    // A different encapsulation key in the invitation (offset 139..1323), or a
    // different ciphertext in the acceptance (offset 107..1195), with every
    // identity key unchanged: another number.
    for (what, at_i, at_r) in [
        ("kem_ek", Some(139 + 500), None),
        ("kem_ct", None, Some(107 + 500)),
    ] {
        let mut i = signed_i.to_vec();
        let mut r = signed_r.to_vec();
        if let Some(at) = at_i {
            i[at] ^= 1;
        }
        if let Some(at) = at_r {
            r[at] ^= 1;
        }
        let other = th_pairing(&i, &r).unwrap();
        let number = safety_number_v3_for(CHAT_X, &a.our_ed25519, &b.our_ed25519, &other);
        assert_ne!(number, honest, "{what}");
        assert_eq!(
            v1,
            safety_number_for(CHAT_X, &a.our_ed25519, &b.our_ed25519)
        );
    }
    assert_ne!(honest, v1);
}

#[test]
fn upgraded_chat_switches_from_version_1_to_3() {
    let (mut a, mut b) = classical_pair(CHAT_X);
    let v1 = safety_number(&a).unwrap();
    assert_eq!(v1.0, SAFETY_NUMBER_VERSION);
    assert_eq!(safety_number(&b).unwrap(), v1);
    exchange(&mut a, &mut b, "m1");
    exchange(&mut b, &mut a, "m2 with the offer");
    // A installed epoch 1 (version 3); B has not yet: the two phones show
    // different versions until a message each way.
    assert_eq!(safety_number(&a).unwrap().0, SAFETY_NUMBER_VERSION_PQ);
    assert_eq!(safety_number(&b).unwrap(), v1);
    exchange(&mut a, &mut b, "m3");
    let v3 = safety_number(&a).unwrap();
    assert_eq!(v3.0, SAFETY_NUMBER_VERSION_PQ);
    assert_eq!(safety_number(&b).unwrap(), v3);
    assert_ne!(v3.1, v1.1);
    // Later re-keys never change it: bind is th_1.
    rekey(&mut a, &mut b);
    assert_eq!(safety_number(&a).unwrap(), v3);
}

#[test]
fn a_check_made_on_version_1_digits_never_sets_the_quantum_check() {
    let (mut a, mut b) = classical_pair(CHAT_X);
    exchange(&mut a, &mut b, "m1");
    // B's screen is built now, on version 1 digits ...
    let on_screen = safety_number(&b).unwrap();
    assert_eq!(on_screen.0, 1);
    // ... and a pasted message upgrades the chat underneath it.
    exchange(&mut b, &mut a, "m2");
    exchange(&mut a, &mut b, "m3");
    assert_eq!(safety_number(&b).unwrap().0, 3);
    mark_verified(&mut b, true, on_screen.0).unwrap();
    assert!(b.verified);
    assert!(
        !b.pq().unwrap().verified_pq,
        "version 1 digits never vouch for the upgrade"
    );
    mark_verified(&mut b, true, SAFETY_NUMBER_VERSION_PQ).unwrap();
    assert!(b.pq().unwrap().verified_pq);
    // A version 1 check later leaves the quantum check as it was.
    mark_verified(&mut b, true, SAFETY_NUMBER_VERSION).unwrap();
    assert!(b.pq().unwrap().verified_pq);
    mark_verified(&mut b, false, SAFETY_NUMBER_VERSION).unwrap();
    assert!(!b.verified && !b.pq().unwrap().verified_pq);
}

#[test]
fn mark_verified_refuses_a_version_the_chat_does_not_have() {
    // Classical: only version 1.
    let (mut a, _b) = classical_pair(CHAT_X);
    let before = body(&a);
    for version in [0, 2, 3, 4] {
        assert_eq!(
            mark_verified(&mut a, true, version),
            Err(CoreError::Internal),
            "{version}"
        );
        assert_eq!(body(&a), before);
    }
    mark_verified(&mut a, true, 1).unwrap();
    assert!(a.verified && !a.pq().unwrap().verified_pq);
    // Created protected: only version 3 (it never shows version 1).
    let (mut a, _b) = born_pair(CHAT_Y);
    let before = body(&a);
    for version in [0, 1, 2, 4] {
        assert_eq!(
            mark_verified(&mut a, true, version),
            Err(CoreError::Internal),
            "{version}"
        );
        assert_eq!(body(&a), before);
    }
    mark_verified(&mut a, true, 3).unwrap();
    assert!(a.verified && a.pq().unwrap().verified_pq);
    // Upgraded: 3, and 1 for a screen opened before the upgrade.
    let (mut a, mut b) = classical_pair(CHAT_X);
    upgrade(&mut a, &mut b);
    mark_verified(&mut a, true, 1).unwrap();
    mark_verified(&mut a, true, 3).unwrap();
    assert_eq!(mark_verified(&mut a, true, 4), Err(CoreError::Internal));
}
