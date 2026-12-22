import 'package:shared_preferences/shared_preferences.dart';

/// The chats whose one-time "compare the new number" offer was already
/// shown (`PQ_LAYER.md` §11.5: offered once, never repeated). Only a mark
/// per chat id, nothing secret.
class QuantumCheckOfferLocalDataSource {
  QuantumCheckOfferLocalDataSource({required SharedPreferences prefs})
      : _prefs = prefs;

  static const _keyPrefix = 'quantum_check_offered_';
  static const _checkedPrefix = 'quantum_check_seen_';
  static const _recheckPrefix = 'quantum_check_withdrawn_';

  final SharedPreferences _prefs;

  bool wasOffered(String chatId) =>
      _prefs.getBool('$_keyPrefix$chatId') ?? false;

  Future<void> markOffered(String chatId) =>
      _prefs.setBool('$_keyPrefix$chatId', true);

  /// The person's check on the quantum-protected number was seen in place
  /// (the core answered "checked"). Kept so that a later "not checked" the
  /// person did not ask for can be told: the core withdraws the check when
  /// the partner's side of the protection is set up again (security
  /// analysis round 2, 2026-12-22).
  bool wasChecked(String chatId) =>
      _prefs.getBool('$_checkedPrefix$chatId') ?? false;

  Future<void> markChecked(String chatId) async {
    await _prefs.setBool('$_checkedPrefix$chatId', true);
    await _prefs.remove('$_recheckPrefix$chatId');
  }

  /// The person took the check back themselves: nothing to tell later.
  Future<void> forgetChecked(String chatId) async {
    await _prefs.remove('$_checkedPrefix$chatId');
    await _prefs.remove('$_recheckPrefix$chatId');
  }

  /// A check that was in place is gone without the person's doing: the
  /// chat says so until the numbers are compared again. The one-time offer
  /// is due again as well.
  Future<void> markRecheckNeeded(String chatId) async {
    await _prefs.setBool('$_recheckPrefix$chatId', true);
    await _prefs.remove('$_checkedPrefix$chatId');
    await _prefs.remove('$_keyPrefix$chatId');
  }

  bool needsRecheck(String chatId) =>
      _prefs.getBool('$_recheckPrefix$chatId') ?? false;

  Future<void> delete(String chatId) async {
    await _prefs.remove('$_keyPrefix$chatId');
    await _prefs.remove('$_checkedPrefix$chatId');
    await _prefs.remove('$_recheckPrefix$chatId');
  }
}
