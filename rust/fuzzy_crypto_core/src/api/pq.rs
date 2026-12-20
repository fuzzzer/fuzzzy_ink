use crate::api::core::CryptoCore;
use crate::error::CoreError;
use crate::pq::PqState;
use crate::store::validate_chat_id;

/// Where a chat stands with the post-quantum layer (PQ_LAYER.md §16). The app
/// says "protected" only for [`PqChatState::Protected`].
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PqChatState {
    /// No epoch, and the partner never showed it runs a build with the layer:
    /// "not quantum-protected yet".
    PartnerNotReady,
    /// No epoch yet; the partner is capable and the offer is going out.
    Upgrading,
    /// This device sends protected messages; the partner has not switched yet,
    /// so its classical messages are still accepted: "your messages are
    /// protected; your partner's are not yet".
    SendingProtected,
    /// Created protected (a pending `0x08` invitation included), or upgraded
    /// with the partner's switch point known: classical messages are refused.
    Protected,
}

/// The post-quantum status of one chat. No key material.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct PqStatus {
    pub state: PqChatState,
    /// The chat was created protected (`0x08` / `0x09`).
    pub from_start: bool,
    /// Classical messages from the partner are refused (`Unprotected`): true
    /// exactly when `state` is `Protected`.
    pub refuses_classical: bool,
    /// The newest installed epoch, 0 for none.
    pub epoch: u32,
    /// The safety check was made on version 3 digits or version 4 pictures.
    pub checked: bool,
}

/// [`PqStatus`] of one chat's post-quantum state.
pub(crate) fn status_of(pq: &PqState) -> PqStatus {
    let refuses_classical = pq.born || (pq.epoch >= 1 && pq.peer_since.is_some());
    let state = if refuses_classical {
        PqChatState::Protected
    } else if pq.epoch >= 1 {
        PqChatState::SendingProtected
    } else if pq.peer_capable {
        PqChatState::Upgrading
    } else {
        PqChatState::PartnerNotReady
    };
    PqStatus {
        state,
        from_start: pq.born,
        refuses_classical,
        epoch: pq.epoch,
        checked: pq.verified_pq,
    }
}

impl CryptoCore {
    /// The chat's post-quantum status. `UnknownChat` for a chat the store does
    /// not know. Read-only: nothing is written.
    pub fn pq_status(&self, chat_id: String) -> Result<PqStatus, CoreError> {
        validate_chat_id(&chat_id)?;
        let state = self.opened()?.load_state(&chat_id)?;
        Ok(status_of(state.pq()?))
    }
}
