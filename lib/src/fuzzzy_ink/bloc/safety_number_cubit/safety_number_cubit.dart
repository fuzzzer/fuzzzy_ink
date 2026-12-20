import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

part 'safety_number_state.dart';

/// The chat's safety number, its safety pictures and its verified flag. All
/// are read from — and the flag written to — the crypto core, which is the
/// only source of truth for `verified` (it resets with the keys on a re-pair).
/// The number is the deeper check and never depends on the pictures: if the
/// pictures cannot be read, the number still shows.
class SafetyNumberCubit extends Cubit<SafetyNumberState> {
  SafetyNumberCubit({
    required this.chatId,
    required this.cryptoCoreService,
  }) : super(const SafetyNumberState(status: StateStatus.initial));

  final String chatId;
  final CryptoCoreService cryptoCoreService;

  Future<void> load() async {
    emit(state.copyWith(status: StateStatus.loading));

    void fail() => emit(
          state.copyWith(
            status: StateStatus.failed,
            failure: DefaultFailure(),
          ),
        );

    final numberRes = await cryptoCoreService.safetyNumber(chatId);
    if (numberRes is CryptoCoreFailure<SafetyNumber>) return fail();
    final verifiedRes = await cryptoCoreService.isVerified(chatId);
    if (verifiedRes is CryptoCoreFailure<bool>) return fail();

    final picturesRes = await cryptoCoreService.safetyPictures(chatId);
    final pictures = picturesRes is CryptoCoreSuccess<SafetyPictures>
        ? picturesRes.data
        : null;
    // Only for the words under the number; the number never waits on it.
    final protectionRes = await cryptoCoreService.pqStatus(chatId);
    final protection = protectionRes is CryptoCoreSuccess<PqStatus>
        ? protectionRes.data
        : null;

    emit(
      SafetyNumberState(
        status: StateStatus.success,
        safetyNumber: (numberRes as CryptoCoreSuccess<SafetyNumber>).data,
        safetyPictures: pictures,
        picturesFailed: pictures == null,
        isVerified: (verifiedRes as CryptoCoreSuccess<bool>).data,
        protection: protection,
        picturesDifferent: state.picturesDifferent,
        saidMessageSent: state.saidMessageSent,
      ),
    );
  }

  /// "Same pictures": marks the chat checked by the pictures. Only while the
  /// pictures are ready on this phone — the core refuses anything else too,
  /// so waiting, an old invite or a mismatch can never mark it checked this
  /// way (the full number has its own Same). Answers whether the chat is now
  /// checked.
  Future<bool> markSamePictures() async {
    if (state.safetyPictures?.status != SafetyPicturesStatus.ready ||
        state.picturesDifferent) {
      return false;
    }
    if (state.isVerified) return true;
    final markRes = await cryptoCoreService.markVerifiedByPictures(chatId);
    if (markRes is CryptoCoreFailure) return false;
    emit(state.copyWith(isVerified: true));
    await _reloadProtection();
    return true;
  }

  /// "Different pictures": the screen moves on to its own next step (remove
  /// and add again). Nothing is saved; a checked chat is not unmarked here.
  void markDifferentPictures() {
    emit(state.copyWith(picturesDifferent: true));
  }

  /// Back to comparing after "Different pictures".
  void compareAgain() {
    emit(state.copyWith(picturesDifferent: false));
  }

  /// The person says the inviter already sent a message while this phone
  /// still waits for the pictures: the screen warns that someone may be
  /// holding them back and points to the full number.
  void markMessageSent() {
    emit(state.copyWith(saidMessageSent: true));
  }

  /// Flips the flag in the core first (as a full-number check, or to
  /// unmark); the state follows only once it is on disk.
  Future<void> toggleVerified() => setVerified(verified: !state.isVerified);

  /// "Same numbers" ([verified] true) or "Mark as not checked" (false), saved
  /// in the core first with the version of the number this screen shows: a
  /// check made on version 3 digits also confirms the quantum protection,
  /// one made on version 1 never does (`PQ_LAYER.md` §12.1). The state
  /// follows only once it is on disk.
  Future<void> setVerified({required bool verified}) async {
    final number = state.safetyNumber;
    if (number == null) return;

    final markRes = await cryptoCoreService.markVerified(
      chatId: chatId,
      verified: verified,
      version: number.version,
    );
    if (markRes is CryptoCoreFailure) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failure: DefaultFailure(),
        ),
      );
      return;
    }

    emit(state.copyWith(isVerified: verified));
    await _reloadProtection();
  }

  /// The quantum check follows every mark (`checked`).
  Future<void> _reloadProtection() async {
    final protectionRes = await cryptoCoreService.pqStatus(chatId);
    if (protectionRes is CryptoCoreSuccess<PqStatus> &&
        protectionRes.data != state.protection &&
        !isClosed) {
      emit(state.copyWith(protection: protectionRes.data));
    }
  }
}
