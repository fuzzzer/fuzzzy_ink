import '../../../fuzzy_vault/data/models/password_strength.dart';
import 'common_passwords.dart';
import 'password_guess_estimate.dart';

export 'common_passwords.dart';
export 'password_guess_estimate.dart';

class PasswordStrengthService {
  static const kMinLength = 'Length >= 8';
  static const kHasUppercase = 'Has uppercase';
  static const kHasLowercase = 'Has lowercase';
  static const kHasNumbers = 'Has numbers';
  static const kHasSpecialChars = 'Has special characters';

  /// The shortest password that can reach "good" (security analysis round
  /// 1, 2026-12-21: four characters of four kinds, or a capitalised
  /// six-letter word, scored "good"). Shorter is at most "fair", under 8
  /// "weak". A rule where a password locks something that leaves the device
  /// ([isStrongEnough]); a suggestion for the app's master password and the
  /// safe's own password ([isAccepted]). A password set earlier keeps
  /// opening what it locked.
  static const minNewPasswordLength = 12;

  /// Fewer different characters than this is a pattern, not a password.
  static const _minDistinctCharacters = 5;

  /// What everybody tries first: the bundled list ([commonPasswords]).
  static const _commonPasswords = commonPasswords;

  /// One short piece said again and again (`summersummer`, `abcabcabcabc`).
  static final _repeatedUnitPattern = RegExp(r'^(.{1,6})\1+$');
  static final _nonLetterEdgesPattern = RegExp(r'^[^a-z]+|[^a-z]+$');

  /// The guesses "good" takes, as bits. Under it, a password of any length
  /// is "fair" at most (security analysis round 2, 2026-12-22: twelve
  /// digits and two plain words used to pass). Four
  /// random common words reach it; so do thirteen random digits or eight
  /// random characters of every kind (with the length rule, twelve).
  static const goodBits = 40;

  /// "Fair" and "strong" on the same measure.
  static const fairBits = 25;
  static const strongBits = 60;

  /// The rule for the two passwords that never leave this device: the app's
  /// master password and the safe's own password. Anything the person
  /// types is taken, except nothing at all (owner decision, 2026-12-23).
  /// They guard keys that live only on this device, so whoever attacks them
  /// must first hold the device, and the device is the person's own. There
  /// the meter only suggests.
  bool isAccepted(String password) => password.isNotEmpty;

  /// The bar for every password that locks something that leaves the
  /// device: a password-locked text, a password-locked file, a saved
  /// history file. "Good" or better, which needs at least
  /// [minNewPasswordLength] characters and [goodBits] of guessing. Whoever
  /// holds a copy of such an item can guess its password with nothing else
  /// in the way, so a weaker one is refused (owner, 2026-12-23: the advice
  /// was meant for the app password only). Only locking meets this bar:
  /// opening an existing item is never measured.
  bool isStrongEnough(String password) {
    final level = assess(password).level;
    return level == PasswordStrengthLevel.good ||
        level == PasswordStrengthLevel.strong;
  }

  /// How hard [password] is to guess, in bits ([PasswordGuessEstimate]).
  double guessBits(String password) =>
      PasswordGuessEstimate.bits(password, common: _commonPasswords);

  PasswordStrength assess(String password) {
    final criteria = _evaluateCriteria(password);

    if (password.isEmpty ||
        _isCommonPassword(password) ||
        _repeatedUnitPattern.hasMatch(password.toLowerCase()) ||
        password.toLowerCase().runes.toSet().length < _minDistinctCharacters) {
      return PasswordStrength(
        score: 0,
        level: PasswordStrengthLevel.weak,
        criteriaResults: criteria,
      );
    }

    final bits = guessBits(password);
    final level = bits < fairBits
        ? PasswordStrengthLevel.weak
        : bits < goodBits
            ? PasswordStrengthLevel.fair
            : bits < strongBits
                ? PasswordStrengthLevel.good
                : PasswordStrengthLevel.strong;

    return PasswordStrength(
      // 80 bits and more fill the scale.
      score: (bits * 100 / 80).round().clamp(0, 100),
      level: _capByLength(password, level),
      criteriaResults: criteria,
    );
  }

  /// Whether [password] is shorter than [minNewPasswordLength]; the meter
  /// says so instead of its level hint.
  bool isTooShort(String password) =>
      password.runes.length < minNewPasswordLength;

  /// However varied, a short password is guessed offline: under 8
  /// characters at most "weak", under [minNewPasswordLength] at most
  /// "fair".
  PasswordStrengthLevel _capByLength(
    String password,
    PasswordStrengthLevel level,
  ) {
    final length = password.runes.length;
    final cap = length < 8
        ? PasswordStrengthLevel.weak
        : length < minNewPasswordLength
            ? PasswordStrengthLevel.fair
            : PasswordStrengthLevel.strong;
    return level.index <= cap.index ? level : cap;
  }

  /// A common password padded with digits/symbols (`password123`, `!Qwerty1`)
  /// is still that common password, and so is one written with the usual
  /// swaps (`P@ssw0rd`, `l3tm31n`).
  bool _isCommonPassword(String password) {
    final lowercased = password.toLowerCase();
    final core = lowercased.replaceAll(_nonLetterEdgesPattern, '');
    return _commonPasswords.contains(lowercased) ||
        _commonPasswords.contains(core) ||
        PasswordGuessEstimate.withoutSwaps(lowercased)
            .any(_commonPasswords.contains);
  }

  Map<String, bool> _evaluateCriteria(String password) {
    return {
      kMinLength: password.length >= 8,
      kHasUppercase: password.contains(RegExp('[A-Z]')),
      kHasLowercase: password.contains(RegExp('[a-z]')),
      kHasNumbers: password.contains(RegExp('[0-9]')),
      kHasSpecialChars:
          password.contains(RegExp(r'[!@#$%^&*()_+\-=\[\]{};:"|\\,.<>/?~`]')),
    };
  }
}
