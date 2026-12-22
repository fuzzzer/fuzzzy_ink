import 'package:shared_preferences/shared_preferences.dart';

/// The chats whose one-time "compare the new number" offer was already
/// shown (`PQ_LAYER.md` §11.5: offered once, never repeated). Only a mark
/// per chat id, nothing secret.
class QuantumCheckOfferLocalDataSource {
  QuantumCheckOfferLocalDataSource({required SharedPreferences prefs})
      : _prefs = prefs;

  static const _keyPrefix = 'quantum_check_offered_';
  static const _legacyCheckedPrefix = 'quantum_check_seen_';
  static const _legacyRecheckPrefix = 'quantum_check_withdrawn_';

  final SharedPreferences _prefs;

  bool wasOffered(String chatId) =>
      _prefs.getBool('$_keyPrefix$chatId') ?? false;

  Future<void> markOffered(String chatId) =>
      _prefs.setBool('$_keyPrefix$chatId', true);

  /// Also clears the two marks an earlier build of this version kept per
  /// chat for a "withdrawn check" note, which is gone (security analysis
  /// round 3, 2026-12-22).
  Future<void> delete(String chatId) async {
    await _prefs.remove('$_keyPrefix$chatId');
    await _prefs.remove('$_legacyCheckedPrefix$chatId');
    await _prefs.remove('$_legacyRecheckPrefix$chatId');
  }
}
