//! Safety pictures version 4 (PQ_LAYER.md §11.2, §11.3).

use crate::formats::{decode_text, Invitation};
use crate::pairing::{accept_invitation, complete_handshake, create_invitation, verify_acceptance};
use crate::pq::kem_ek;
use crate::pq::tests::support::*;
use crate::safety::{
    commit_ctx, mark_verified_by_pictures, opens_commit_v4, pictures_commit, pictures_commit_v4,
    safety_pictures, safety_pictures_v4_for, safety_pictures_version, PicturesState,
    SAFETY_PICTURES_VERSION_PQ,
};

#[test]
fn commit_binds_the_kem_key() {
    let (a, text) = create_invitation(CHAT_X).unwrap();
    let invitation = Invitation::decode(&decode_text(&text).unwrap()).unwrap();
    let ek = invitation.kem_ek.clone().unwrap();
    let ctx = commit_ctx(
        &invitation.a_curve25519,
        &invitation.a_ed25519,
        &invitation.a_one_time_key,
        &ek,
    );
    let r = a.pictures_secret.unwrap();
    let commit = invitation.pictures_commit.unwrap();
    assert_eq!(commit, pictures_commit_v4(CHAT_X, &ctx, &r));
    assert!(opens_commit_v4(&commit, CHAT_X, &ctx, &r));
    let mut other_ek = ek.clone();
    other_ek[0] ^= 1;
    let other_ctx = commit_ctx(
        &invitation.a_curve25519,
        &invitation.a_ed25519,
        &invitation.a_one_time_key,
        &other_ek,
    );
    assert!(
        !opens_commit_v4(&commit, CHAT_X, &other_ctx, &r),
        "another key"
    );
    assert!(!opens_commit_v4(&commit, CHAT_Y, &ctx, &r), "another chat");
    let mut other_r = r;
    other_r[31] ^= 1;
    assert!(
        !opens_commit_v4(&commit, CHAT_X, &ctx, &other_r),
        "another secret"
    );
    assert_ne!(
        commit,
        pictures_commit(CHAT_X, &invitation.a_ed25519, &r),
        "not version 2"
    );

    // The honest flow: version 4 pictures, the same on both phones.
    let (mut a, mut b) = born_pair(CHAT_X);
    assert_eq!(
        safety_pictures_version(&a).unwrap(),
        SAFETY_PICTURES_VERSION_PQ
    );
    assert_eq!(
        safety_pictures(&b).unwrap(),
        PicturesState::WaitingForFirstMessage
    );
    exchange(&mut a, &mut b, "reveals r");
    let on_a = safety_pictures(&a).unwrap();
    assert_eq!(safety_pictures(&b).unwrap(), on_a);
    let PicturesState::Ready(indices) = on_a else {
        panic!("ready");
    };
    assert_eq!(
        indices,
        safety_pictures_v4_for(
            CHAT_X,
            &a.our_ed25519,
            &b.our_ed25519,
            a.pq().unwrap().bind.as_deref().unwrap(),
            &a.pictures_secret.unwrap()
        )
    );
    mark_verified_by_pictures(&mut b).unwrap();
    assert!(b.pq().unwrap().verified_pq, "version 4 pictures cover bind");
}

#[test]
fn one_guess_flow_with_a_substituted_key() {
    // An attacker who can sign as A (a live quantum attacker at pairing)
    // swaps the encapsulation key in A's invitation.
    let (mut a, text) = create_invitation(CHAT_X).unwrap();
    let genuine = Invitation::decode(&decode_text(&text).unwrap()).unwrap();
    let a_account = a.account().unwrap();
    let resign = |mut invitation: Invitation| {
        invitation.signature = a_account
            .sign(invitation.to_be_signed().unwrap())
            .to_bytes();
        crate::pairing::verify_invitation(CHAT_X, &invitation.encode().unwrap()).unwrap()
    };

    // 1. He keeps A's commitment: A's r no longer opens it for B.
    let mut swapped = genuine.clone();
    swapped.kem_ek = Some(kem_ek(&[0x5a; 64]).unwrap());
    let (b, _) = accept_invitation(CHAT_X, &resign(swapped)).unwrap();
    let r = a.pictures_secret.unwrap();
    assert!(!opens_commit_v4(
        &b.pictures_commit.unwrap(),
        CHAT_X,
        &b.pq().unwrap().commit_ctx.unwrap(),
        &r
    ));

    // 2. He makes his own commitment towards B (he knows its secret r_m) and
    //    answers A himself: A's acceptance is fixed before A reveals r.
    let r_m = [0x6b; 32];
    let mut own = genuine.clone();
    own.kem_ek = Some(kem_ek(&[0x5b; 64]).unwrap());
    own.pictures_commit = Some(pictures_commit_v4(
        CHAT_X,
        &commit_ctx(
            &own.a_curve25519,
            &own.a_ed25519,
            &own.a_one_time_key,
            own.kem_ek.as_ref().unwrap(),
        ),
        &r_m,
    ));
    let (b, _) = accept_invitation(CHAT_X, &resign(own)).unwrap();
    assert!(opens_commit_v4(
        &b.pictures_commit.unwrap(),
        CHAT_X,
        &b.pq().unwrap().commit_ctx.unwrap(),
        &r_m
    ));
    let (_m, m_acceptance) = accept_invitation(CHAT_X, &genuine).unwrap();
    complete_handshake(
        &mut a,
        &verify_acceptance(CHAT_X, &decode_text(&m_acceptance).unwrap()).unwrap(),
    )
    .unwrap();
    let PicturesState::Ready(on_a) = safety_pictures(&a).unwrap() else {
        panic!("A's pictures are ready");
    };
    let on_b = safety_pictures_v4_for(
        CHAT_X,
        &b.our_ed25519,
        &a.our_ed25519,
        b.pq().unwrap().bind.as_deref().unwrap(),
        &r_m,
    );
    assert_ne!(on_a, on_b, "the two legs agree only by a 2^-32 chance");
    assert_ne!(
        crate::safety::safety_number(&a).unwrap(),
        crate::safety::safety_number(&b).unwrap()
    );
}

/// A negative result never leaves a stale quantum check (PQ_LAYER.md §12.1):
/// "Different" (`mark_verified(false)`) clears both flags; a late pictures
/// mismatch withdraws a pictures check together with `verified_pq`, while a
/// check made with the full number stays (the published 1.1.7 rule).
#[test]
fn a_negative_result_clears_the_quantum_check() {
    for by_number in [false, true] {
        let (mut a, mut b) = born_pair(CHAT_X);
        exchange(&mut a, &mut b, "reveals r");
        if by_number {
            crate::safety::mark_verified(&mut b, true, 3).unwrap();
        } else {
            mark_verified_by_pictures(&mut b).unwrap();
        }
        assert!(b.verified && b.pq().unwrap().verified_pq);
        let mut wrong = a.pictures_secret.unwrap();
        wrong[0] ^= 1;
        a.pictures_secret = Some(wrong);
        exchange(&mut a, &mut b, "a wrong r");
        assert_eq!(safety_pictures(&b).unwrap(), PicturesState::CommitMismatch);
        assert_eq!(b.verified, by_number, "a number check stays");
        assert_eq!(b.pq().unwrap().verified_pq, by_number);
        crate::safety::mark_verified(&mut b, false, 3).unwrap();
        assert!(
            !b.verified && !b.pq().unwrap().verified_pq,
            "Different clears both"
        );
    }
}
