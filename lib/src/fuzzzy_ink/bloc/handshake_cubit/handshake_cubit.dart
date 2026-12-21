import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

part 'handshake_state.dart';

class HandshakeCubit extends Cubit<HandshakeState> {
  HandshakeCubit({
    required this.pendingWork,
  }) : super(const HandshakeState(status: StateStatus.initial));

  /// Completes pairings so that one the core finished is never left
  /// "invited" on this phone.
  final PendingWorkRepository pendingWork;

  /// The core completes the pairing and keeps the reply in the same write;
  /// the reply is then remembered (to tell a later, different one from this
  /// one arriving again: FuzzyLinkHandler warns on the first), the person
  /// marked connected, and the core's copy acknowledged. A kill or a
  /// failure in between is finished at the next unlock, or by pasting the
  /// same reply again. A chat this phone has no row for is a failure, never
  /// a silent success.
  Future<void> completeHandshake({
    required String acceptanceContent,
    required String chatId,
  }) async {
    emit(state.copyWith(status: StateStatus.loading));

    try {
      final result = await pendingWork.completeHandshake(
        chatId: chatId,
        acceptance: acceptanceContent,
      );
      final failure = result.failure;
      if (failure != null || result.chat == null) {
        emit(
          state.copyWith(
            status: StateStatus.failed,
            failure: ChatCreationFailure(
              type: _failureTypeOf(failure ?? CryptoCoreFailureType.internal),
            ),
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: StateStatus.success,
          chatData: result.chat,
        ),
      );
    } catch (ex) {
      logger.e('ERROR: $ex');

      emit(
        state.copyWith(
          status: StateStatus.failed,
          failure: ChatCreationFailure(
            internalMessage: ex.toString(),
            type: ChatCreationFailureType.unknown,
          ),
        ),
      );
    }
  }

  static ChatCreationFailureType _failureTypeOf(CryptoCoreFailureType type) {
    return switch (type) {
      CryptoCoreFailureType.invitationAlreadyUsed =>
        ChatCreationFailureType.invitationAlreadyUsed,
      CryptoCoreFailureType.wrongChat => ChatCreationFailureType.wrongChat,
      CryptoCoreFailureType.newerVersion => ChatCreationFailureType.newerApp,
      // An unprotected reply to a protected invite: no honest app sends
      // one (PQ_LAYER.md §6, §9.4), so it is said as a possible downgrade,
      // never hidden among damaged replies (security analysis round 1).
      CryptoCoreFailureType.unprotected =>
        ChatCreationFailureType.downgradedReply,
      CryptoCoreFailureType.unsupportedFormat ||
      CryptoCoreFailureType.invalidSignature ||
      CryptoCoreFailureType.corrupt =>
        ChatCreationFailureType.invalidAcceptance,
      _ => ChatCreationFailureType.unknown,
    };
  }
}
