import 'dart:math' as math;

/// How many guesses a password takes, as bits (log2), estimated offline
/// from the password alone (security analysis round 2, 2026-12-22: the
/// earlier score counted length and kinds of characters, so twelve digits
/// or two plain words read as "good").
///
/// Not cryptography: no key, no hash, no randomness. It answers one
/// question for the strength meter, "how much choice is in this text for
/// someone who guesses the way people pick passwords?", and errs low:
///
/// - the password is cut into pieces in the cheapest way (every cut is
///   tried), and the pieces' costs add up;
/// - a piece is a run of letters, a run of digits, one symbol, or a
///   pattern: a common password, a keyboard row, a run in order
///   (`abc`, `13579`), a year or a date, something said before in the same
///   password;
/// - letters that read like words count about two bits each, the measure
///   of ordinary text, since no word list is shipped: a word of six letters
///   comes to about what picking one common word is worth. Letters that do
///   not read like a word (no vowels, long clusters) count as random;
/// - digits count as random (3.3 bits) unless they are a pattern.
///
/// A password that is random gets what it deserves; one made of words,
/// names, dates and repeats gets little, however long it is.
///
/// Patterns that hide between the characters are looked for as well
/// (security analysis round 3, 2026-12-22: `1q2w3e4r5t6y`, `P@ssw0rd2024!`,
/// `p.a.s.s.w.o.r.d`, `Aa1!Bb2@Cc3#` and a phone number all read as
/// "good"):
///
/// - the password is also read as two, three or four strands woven
///   together (every second, third, fourth character), each strand priced
///   on its own; the cheapest reading counts;
/// - a word written with the usual swaps (`@` for a, `0` for o, `3` for e,
///   `1` for i or l, `!` for i, `5` and `$` for s, `4` for a) is that word
///   plus one bit per swap;
/// - a date written with separators, and a phone number after a plus sign
///   (with or without spaces, dashes or brackets), are one piece each;
/// - letters of scripts without a word model here (Georgian, Cyrillic…)
///   count as word letters, never more; the Georgian keyboard rows and the
///   shifted number row are keyboard rows.
///
/// Those readings also marked down passwords that are random (final check,
/// 2026-12-22), so each is kept to what people actually write:
///
/// - a word behind swaps that is not on the common list counts only when
///   it stands as a word (a whole stretch of letters, capitals at the front
///   at most, no two swaps side by side) and its letters follow each other
///   the way letters do in words ([_wordPairs]); five characters of a
///   random mix no longer read as one;
/// - in a strand, letters are random unless they are a pattern, and digits
///   are no year and no date;
/// - in a passphrase of four words or more, a word of the common list is
///   a word like the others, not a common password;
/// - a walk over the keyboard in steps of two or three keys
///   (`qw12er34ty56`) is one piece.
abstract final class PasswordGuessEstimate {
  /// Longer input is cut here and the rest counted flat: the cost of the
  /// search grows with the square of the length.
  static const _analysed = 96;

  static const _digitBits = 3.32;
  static const _wordLetterBits = 2.0;
  static const _randomLetterBits = 4.2;
  static const _otherLetterBits = 2.0;
  static const _swapBits = 1.0;
  static const _dateBits = 16.0;
  static const _phoneBits = 30.0;
  static const _symbolBits = 4.5;
  static const _separatorBits = 1.5;
  static const _repeatBits = 4.0;
  static const _keyboardStepBits = 3.0;
  static const _commonBits = 5.0;

  /// A word of the common list inside a passphrase of four words or more:
  /// one of the few hundred on the list (nine bits), erring low, so that
  /// four list words alone stay under the bar.
  static const _listWordBits = 8.5;
  static const _passphraseWords = 4;

  static const _separators = ' -_.,';
  static const _phoneSeparators = ' -.()';
  static const _vowels = 'aeiouy';
  static const _keyboardRows = [
    'qwertyuiop',
    'asdfghjkl',
    'zxcvbnm',
    '1234567890',
    'qazwsxedcrfvtgbyhnujmikolp',
    // The number row with Shift held, and the row's last keys.
    r'!@#$%^&*()_+',
    '1234567890-=',
    r'qwertyuiop[]\',
    "asdfghjkl;'",
    'zxcvbnm,./',
    // The Georgian layout's three letter rows.
    'ქწერტყუიოპ',
    'ასდფგჰჯკლ',
    'ზხცვბნმ',
  ];

  /// The usual swaps, undone: what stands for which letter. `1` is tried
  /// as both of its letters.
  static const _swaps = <int, List<int>>{
    0x40: [0x61], // @ a
    0x34: [0x61], // 4 a
    0x30: [0x6f], // 0 o
    0x33: [0x65], // 3 e
    0x31: [0x69, 0x6c], // 1 i, l
    0x21: [0x69], // ! i
    0x35: [0x73], // 5 s
    0x24: [0x73], // $ s
  };

  /// Which letter follows which inside words: for each letter a to z, the
  /// letters that come after it often enough in English words (a
  /// dictionary's pairs, the rare ones left out), with the pairs of
  /// Georgian names and words written in Latin letters added. Most pairs
  /// of a random mix are not here, most pairs of a word are.
  static const _wordPairs = <String>[
    'bcdefghiklmnprstuvwxyz', // a
    'abeilorsu', // b
    'acehiklortuy', // c
    'adegijlnorsuyz', // d
    'abcdefghiklmnopqrstuvwxyz', // e
    'aefilortuy', // f
    'adeghilmnoruvy', // g
    'aeilmnortuvy', // h
    'abcdefgklmnopqrstuvxz', // i
    'aeou', // j
    'aehilnouvy', // k
    'abcdefgiklmopstuvy', // l
    'abdeimnopstuyz', // m
    'abcdefghiklmnoprstuvwy', // n
    'abcdefghiklmnoprstuvwxyz', // o
    'aehiloprstuy', // p
    'auv', // q
    'abcdefghijklmnoprstuvwy', // r
    'acehiklmnopqstuvwy', // s
    'abcehilmorstuvwy', // t
    'abcdefgiklmnoprst', // u
    'aeilo', // v
    'aehinor', // w
    'aeioty', // x
    'acdegilmnoprst', // y
    'abeghimouv', // z
  ];

  /// Bits for [password]; [common] are passwords everybody tries first,
  /// lower case.
  static double bits(String password, {Set<String> common = const {}}) {
    final all = password.runes.toList();
    if (all.isEmpty) return 0;
    final runes = all.length > _analysed ? all.sublist(0, _analysed) : all;
    final text = String.fromCharCodes(runes);
    final lower = text.toLowerCase();
    final lowerRunes = lower.runes.toList();
    // A case change that alters the length (rare scripts): no folding.
    final folded = lowerRunes.length == runes.length ? lowerRunes : runes;
    final n = runes.length;

    // In a passphrase a word of the common list is a word like the others
    // (final check, 2026-12-22: four random words were refused whenever
    // one of them was on the list).
    final commonBits =
        _wordCount(folded) >= _passphraseWords ? _listWordBits : _commonBits;

    var cost = _cheapestCut(runes, folded, common, commonBits);
    // Woven strands: `1q2w3e4r` is `1234` and `qwer`, `p.a.s.s` is `pass`
    // and dots, `Aa1!Bb2@Cc3#` is `ABC`, `abc`, `123` and `!@#`. Each
    // strand is priced on its own, plus the choice of how many strands.
    for (var strands = 2; strands <= 4 && n >= strands * 3; strands++) {
      var woven = _log2(strands);
      for (var first = 0; first < strands; first++) {
        woven += _cheapestCut(
          [for (var i = first; i < n; i += strands) runes[i]],
          [for (var i = first; i < n; i += strands) folded[i]],
          common,
          commonBits,
          strand: true,
        );
      }
      if (woven < cost) cost = woven;
    }
    return cost + (all.length - n);
  }

  /// [password] with its usual character swaps undone, lower case: every
  /// reading of it (`1` can be i or l), or nothing when it has no swap or
  /// holds anything but letters and swaps. For the common-password check.
  static List<String> withoutSwaps(String password) {
    final folded = password.toLowerCase().runes.toList();
    return [
      for (final reading in _unswapped(folded) ?? const <List<int>>[])
        String.fromCharCodes(reading),
    ];
  }

  /// The cheapest way to cut [runes] into pieces; the pieces' costs add up.
  ///
  /// In a [strand] (every second, third or fourth character of the
  /// password) letters that happen to read like a word are not one, and
  /// digits that happen to make a year or a date are neither: only the
  /// patterns people do weave count there (a common password, a keyboard
  /// row, a run in order, a repeat), so a random password is not marked
  /// down for the look of its strands.
  static double _cheapestCut(
    List<int> runes,
    List<int> folded,
    Set<String> common,
    double commonBits, {
    bool strand = false,
  }) {
    final n = runes.length;
    final best = List<double>.filled(n + 1, double.infinity);
    best[0] = 0;
    for (var end = 1; end <= n; end++) {
      for (var start = 0; start < end; start++) {
        if (best[start].isInfinite) continue;
        final cost = _pieceBits(
          runes,
          folded,
          start,
          end,
          common,
          commonBits,
          strand: strand,
        );
        if (cost == null) continue;
        final total = best[start] + cost;
        if (total < best[end]) best[end] = total;
      }
    }
    return best[n];
  }

  /// The cost of `runes[start, end)` as one piece, or `null` when it is
  /// not one piece.
  static double? _pieceBits(
    List<int> runes,
    List<int> folded,
    int start,
    int end,
    Set<String> common,
    double commonBits, {
    bool strand = false,
  }) {
    final length = end - start;
    final piece = folded.sublist(start, end);
    double? cost;
    void offer(double? candidate) {
      if (candidate == null) return;
      final current = cost;
      if (current == null || candidate < current) cost = candidate;
    }

    if (length == 1) {
      final rune = piece.first;
      if (_separators.runes.contains(rune)) {
        offer(_separatorBits);
      } else if (!_isLetter(rune) && !_isDigit(rune)) {
        offer(_symbolBits);
      }
    }
    if (piece.every(_isDigit)) offer(_digitsBits(piece, strand: strand));
    if (piece.every(_isLetter)) {
      offer(
        _lettersBits(piece, strand: strand) + _caseBits(runes, start, end),
      );
    }
    if (length >= 3) {
      final word = String.fromCharCodes(piece);
      if (common.contains(word)) {
        offer(commonBits + _caseBits(runes, start, end));
      }
      if (_isKeyboardRun(word)) {
        offer(4 + _log2(length) + _caseBits(runes, start, end));
      }
      final steps = _keyboardSteps(word);
      if (steps != null) {
        offer(4 + steps * _keyboardStepBits + _caseBits(runes, start, end));
      }
      if (_isOrdered(piece)) {
        offer(_digitBits + 2.3 + _log2(length) + _caseBits(runes, start, end));
      }
      if (_saidBefore(folded, start, end)) offer(_repeatBits);
      // A word in its usual disguise: the word, and a bit per swap.
      final readings = _unswapped(piece);
      if (readings != null) {
        final swapped = piece.where(_swaps.containsKey).length;
        final swaps = swapped * _swapBits;
        final capitals = _caseBits(runes, start, end);
        // A word that is not on the list counts as a disguised word only
        // when it stands as one: a whole stretch of letters with a swap
        // here and there, capitals at the front at most. Any five
        // characters of a random mix would otherwise read as one.
        final wholeWord = !strand &&
            length >= 5 &&
            swapped * 3 <= length &&
            capitals <= 1 &&
            !_hasNeighbouringSwaps(piece) &&
            _standsAlone(runes, start, end);
        for (final reading in readings) {
          if (common.contains(String.fromCharCodes(reading))) {
            offer(commonBits + swaps + capitals);
          }
          if (wholeWord && _readsLikeAWord(reading)) {
            offer(reading.length * _wordLetterBits + swaps + capitals);
          }
        }
      }
      if (_isWrittenDate(piece)) offer(_dateBits);
      if (_isPhoneNumber(piece)) offer(_phoneBits);
    }
    return cost;
  }

  /// The readings of [piece] with its swaps undone: only for a piece of
  /// ASCII letters and swap characters that has both, at least two real
  /// letters, and no more swaps than letters. `1` doubles the readings, so
  /// at most three of them are tried both ways.
  static List<List<int>>? _unswapped(List<int> piece) {
    var letters = 0;
    var swaps = 0;
    var ones = 0;
    for (final rune in piece) {
      if (_isAsciiLetter(rune)) {
        letters++;
      } else if (_swaps.containsKey(rune)) {
        swaps++;
        if (_swaps[rune]!.length > 1) ones++;
      } else {
        return null;
      }
    }
    if (swaps == 0 || letters < 2 || swaps > letters) return null;
    final both = ones <= 3;
    var readings = <List<int>>[[]];
    for (final rune in piece) {
      final stands = _swaps[rune];
      if (stands == null) {
        for (final reading in readings) {
          reading.add(rune);
        }
      } else if (stands.length == 1 || !both) {
        for (final reading in readings) {
          reading.add(stands.first);
        }
      } else {
        readings = [
          for (final reading in readings)
            for (final letter in stands) [...reading, letter],
        ];
      }
    }
    return readings;
  }

  /// Whether `runes[start, end)` is a stretch of its own: it begins the
  /// password, follows something that is not a small letter, or begins
  /// with a capital; and no letter follows it but a capital.
  static bool _standsAlone(List<int> runes, int start, int end) {
    bool isSmall(int rune) => _isLetter(rune) && !_isCapital(rune);
    final begins =
        start == 0 || !isSmall(runes[start - 1]) || _isCapital(runes[start]);
    final ends = end == runes.length || !isSmall(runes[end]);
    return begins && ends;
  }

  static bool _isCapital(int rune) {
    final char = String.fromCharCode(rune);
    return char != char.toLowerCase();
  }

  static bool _hasNeighbouringSwaps(List<int> piece) {
    for (var i = 1; i < piece.length; i++) {
      if (_swaps.containsKey(piece[i]) && _swaps.containsKey(piece[i - 1])) {
        return true;
      }
    }
    return false;
  }

  /// `15.05.1990`, `1990-05-15`, `5/5/90`: two or three numbers that make
  /// a date, with one of `. / -` between them.
  static bool _isWrittenDate(List<int> piece) {
    if (piece.length < 6 || piece.length > 10) return false;
    final parts = <List<int>>[[]];
    int? separator;
    for (final rune in piece) {
      if (_isDigit(rune)) {
        parts.last.add(rune - 0x30);
      } else if (rune == 0x2e || rune == 0x2f || rune == 0x2d) {
        if (separator != null && separator != rune) return false;
        separator = rune;
        parts.add([]);
      } else {
        return false;
      }
    }
    if (parts.length != 3) return false;
    if (parts.any((part) => part.isEmpty || part.length > 4)) return false;
    int value(List<int> part) => part.fold(0, (sum, digit) => sum * 10 + digit);
    bool isYear(List<int> part) =>
        part.length == 2 ||
        (part.length == 4 && value(part) >= 1900 && value(part) <= 2099);
    bool isDayMonth(List<int> a, List<int> b) =>
        a.length <= 2 && b.length <= 2 && _isDayMonth(value(a), value(b));
    return (isYear(parts[2]) && isDayMonth(parts[0], parts[1])) ||
        (parts[0].length == 4 &&
            isYear(parts[0]) &&
            isDayMonth(parts[1], parts[2]));
  }

  /// A phone number with its country code: a plus sign and ten to thirteen
  /// digits, written together or with spaces, dashes, dots or brackets
  /// between them (`+995 577 34 91 82`, `+995(577)349182`). Whoever
  /// guesses knows the country and the operator prefixes, so it is worth
  /// less than its digits.
  static bool _isPhoneNumber(List<int> piece) {
    if (piece.first != 0x2b) return false;
    if (piece.length > 22 || !_isDigit(piece.last)) return false;
    var digits = 0;
    for (var i = 1; i < piece.length; i++) {
      if (_isDigit(piece[i])) {
        digits++;
      } else if (!_phoneSeparators.runes.contains(piece[i])) {
        return false;
      }
    }
    return digits >= 10 && digits <= 13;
  }

  /// How many words a passphrase reading of [folded] sees: every run of
  /// three letters or more is one, and a long run written without spaces
  /// is one word per five letters (twelve letters and more).
  static int _wordCount(List<int> folded) {
    var words = 0;
    var run = 0;
    void close() {
      if (run >= 12) {
        words += run ~/ 5;
      } else if (run >= 3) {
        words++;
      }
      run = 0;
    }

    for (final rune in folded) {
      if (_isLetter(rune)) {
        run++;
      } else {
        close();
      }
    }
    close();
    return words;
  }

  static bool _isDigit(int rune) => rune >= 0x30 && rune <= 0x39;

  static bool _isAsciiLetter(int rune) => rune >= 0x61 && rune <= 0x7a;

  /// Letters of any script; ASCII symbols and digits are not.
  static bool _isLetter(int rune) {
    if (rune < 0x80) {
      return _isAsciiLetter(rune) || (rune >= 0x41 && rune <= 0x5a);
    }
    final char = String.fromCharCode(rune);
    return char.toLowerCase() != char.toUpperCase() ||
        // Scripts without case (Georgian, Arabic, CJK…): not punctuation.
        RegExp(r'\p{L}', unicode: true).hasMatch(char);
  }

  /// One capital at the front, or all capitals, is one more guess; every
  /// other capital is a choice of its own.
  static double _caseBits(List<int> runes, int start, int end) {
    var capitals = 0;
    for (var i = start; i < end; i++) {
      final char = String.fromCharCode(runes[i]);
      if (char != char.toLowerCase()) capitals++;
    }
    if (capitals == 0) return 0;
    final first = String.fromCharCode(runes[start]);
    final firstOnly = capitals == 1 && first != first.toLowerCase();
    if (firstOnly || capitals == end - start) return 1;
    return math.min(capitals * 1.5, (end - start).toDouble());
  }

  static double _lettersBits(List<int> piece, {bool strand = false}) {
    // One or two letters between other things are as good as random.
    if (piece.length <= 2) return piece.length * 4.7;
    if (strand) return piece.length * _randomLetterBits;
    if (!piece.every(_isAsciiLetter)) {
      return piece.length * _otherLetterBits;
    }
    return piece.length *
        (_readsLikeWords(piece) ? _wordLetterBits : _randomLetterBits);
  }

  /// Vowels in ordinary proportion and no long cluster of either kind.
  static bool _readsLikeWords(List<int> piece) {
    var vowels = 0;
    var vowelRun = 0;
    var consonantRun = 0;
    for (final rune in piece) {
      if (_vowels.runes.contains(rune)) {
        vowels++;
        vowelRun++;
        consonantRun = 0;
        if (vowelRun > 3) return false;
      } else {
        consonantRun++;
        vowelRun = 0;
        if (consonantRun > 4) return false;
      }
    }
    final share = vowels / piece.length;
    return share >= 0.2 && share <= 0.7;
  }

  /// The stricter test for a word behind swaps: [_readsLikeWords], and
  /// every letter is followed by one that follows it in words
  /// ([_wordPairs]).
  static bool _readsLikeAWord(List<int> piece) {
    if (!_readsLikeWords(piece)) return false;
    for (var i = 1; i < piece.length; i++) {
      final before = piece[i - 1] - 0x61;
      if (before < 0 || before >= _wordPairs.length) return false;
      if (!_wordPairs[before].codeUnits.contains(piece[i])) return false;
    }
    return true;
  }

  static double _digitsBits(List<int> piece, {bool strand = false}) {
    final digits = [for (final rune in piece) rune - 0x30];
    final n = digits.length;
    var cost = n * _digitBits;
    void offer(double candidate) {
      if (candidate < cost) cost = candidate;
    }

    if (n >= 3 && _isOrdered(piece)) offer(_digitBits + 2.3 + _log2(n));
    // 1990, 2025: a year.
    if (!strand && n == 4 && _isYear(digits, 0)) offer(7);
    // A date with a two-digit or a four-digit year, in any usual order.
    // Neither in a strand: nobody weaves a date into every second
    // character, and random digits make one often.
    if (!strand && n == 6 && _isShortDate(digits)) offer(15);
    if (!strand && n == 8 && _isLongDate(digits)) offer(15.5);
    // 112233: every digit said twice.
    if (n >= 6 && n.isEven) {
      var doubled = true;
      for (var i = 0; i < n; i += 2) {
        if (digits[i] != digits[i + 1]) doubled = false;
      }
      if (doubled) {
        final single = [for (var i = 0; i < n; i += 2) piece[i]];
        offer(_digitsBits(single) + 1);
      }
    }
    // 010203, 102030: two-digit numbers in even steps.
    if (n >= 6 && n.isEven) {
      final pairs = [
        for (var i = 0; i < n; i += 2) digits[i] * 10 + digits[i + 1],
      ];
      final step = pairs[1] - pairs[0];
      var even = true;
      for (var i = 2; i < pairs.length; i++) {
        if (pairs[i] - pairs[i - 1] != step) even = false;
      }
      if (even) offer(6.6 + 3 + _log2(pairs.length));
    }
    return cost;
  }

  static bool _isYear(List<int> digits, int at) {
    final year = digits[at] * 1000 +
        digits[at + 1] * 100 +
        digits[at + 2] * 10 +
        digits[at + 3];
    return year >= 1900 && year <= 2099;
  }

  static bool _isDayMonth(int a, int b) =>
      (a >= 1 && a <= 31 && b >= 1 && b <= 12) ||
      (a >= 1 && a <= 12 && b >= 1 && b <= 31);

  static int _two(List<int> digits, int at) => digits[at] * 10 + digits[at + 1];

  static bool _isShortDate(List<int> digits) =>
      _isDayMonth(_two(digits, 0), _two(digits, 2)) ||
      _isDayMonth(_two(digits, 2), _two(digits, 4));

  static bool _isLongDate(List<int> digits) =>
      (_isYear(digits, 4) && _isDayMonth(_two(digits, 0), _two(digits, 2))) ||
      (_isYear(digits, 0) && _isDayMonth(_two(digits, 4), _two(digits, 6)));

  /// The same step from each character to the next: `abc`, `987`, `2468`,
  /// `aaa`.
  static bool _isOrdered(List<int> piece) {
    if (piece.length < 3) return false;
    final step = piece[1] - piece[0];
    if (step.abs() > 2) return false;
    for (var i = 2; i < piece.length; i++) {
      if (piece[i] - piece[i - 1] != step) return false;
    }
    return true;
  }

  static bool _isKeyboardRun(String word) {
    for (final row in _keyboardRows) {
      if (row.contains(word)) return true;
      if (row.split('').reversed.join().contains(word)) return true;
    }
    return false;
  }

  /// A walk over the keyboard in steps of two or three keys (`qw12er34`,
  /// `12qw34er56ty`): how many steps, or `null` when [word] is not one.
  /// Four steps of two or three of three at least, and not digits alone:
  /// three neighbouring pairs in a row happen by chance.
  static int? _keyboardSteps(String word) {
    if (word.runes.every(_isDigit)) return null;
    for (final size in const [2, 3]) {
      final least = size == 2 ? 4 : 3;
      if (word.length < size * least || word.length % size != 0) continue;
      var walk = true;
      for (var at = 0; at < word.length && walk; at += size) {
        walk = _isKeyboardRun(word.substring(at, at + size));
      }
      if (walk) return word.length ~/ size;
    }
    return null;
  }

  /// Whether `folded[start, end)` already stands earlier in the password,
  /// forwards or backwards.
  static bool _saidBefore(List<int> folded, int start, int end) {
    final length = end - start;
    if (start < length) return false;
    for (var at = 0; at + length <= start; at++) {
      var same = true;
      var mirrored = true;
      for (var i = 0; i < length; i++) {
        if (folded[at + i] != folded[start + i]) same = false;
        if (folded[at + i] != folded[end - 1 - i]) mirrored = false;
        if (!same && !mirrored) break;
      }
      if (same || mirrored) return true;
    }
    return false;
  }

  static double _log2(int value) => math.log(value) / math.ln2;
}
