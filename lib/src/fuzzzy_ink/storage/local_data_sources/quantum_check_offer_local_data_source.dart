import 'package:shared_preferences/shared_preferences.dart';

/// The chats whose one-time "compare the new number" offer was already
/// shown (`PQ_LAYER.md` §11.5: offered once, never repeated). Only a mark
/// per chat id, nothing secret.
class QuantumCheckOfferLocalDataSource {
  QuantumCheckOfferLocalDataSource({required SharedPreferences prefs})
      : _prefs = prefs;

  static const _keyPrefix = 'quantum_check_offered_';

  final SharedPreferences _prefs;

  bool wasOffered(String chatId) =>
      _prefs.getBool('$_keyPrefix$chatId') ?? false;

  Future<void> markOffered(String chatId) =>
      _prefs.setBool('$_keyPrefix$chatId', true);

  Future<void> delete(String chatId) => _prefs.remove('$_keyPrefix$chatId');
}
