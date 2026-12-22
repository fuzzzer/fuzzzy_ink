import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/core/services/password_strength_service/password_strength_service.dart';
import 'package:fuzzzy_ink/src/fuzzy_vault/data/models/password_strength.dart';

void main() {
  late PasswordStrengthService service;

  setUp(() {
    service = PasswordStrengthService();
  });

  test('assess returns weak for empty password', () {
    final result = service.assess('');
    expect(result.score, 0);
    expect(result.level, PasswordStrengthLevel.weak);
    expect(result.criteriaResults.values.every((v) => v == false), isTrue);
  });

  test('assess returns strong for a long random password', () {
    final result = service.assess(r'Kx9#mQ2$vL7pTz4&');
    expect(result.level, PasswordStrengthLevel.strong);
    expect(result.criteriaResults['Length >= 8'], isTrue);
    expect(result.criteriaResults['Has uppercase'], isTrue);
    expect(result.criteriaResults['Has lowercase'], isTrue);
    expect(result.criteriaResults['Has numbers'], isTrue);
    expect(result.criteriaResults['Has special characters'], isTrue);
  });

  test('assess deducts points for common patterns', () {
    final result1 = service.assess('password123');
    expect(result1.score, lessThan(40));
    expect(result1.level, PasswordStrengthLevel.weak);
  });

  group('the bar for new passwords (security analysis round 1, 2026-12-21)',
      () {
    for (final password in [
      'Xy7!',
      r'aB3$',
      'Ab1!',
      'Summer',
      'Hunter',
      'Dallas',
      'Mike1!',
      'Tr0ub4dor&3',
      'summersummer',
      'abcabcabcabc',
      'aaaaaaaabbbb',
      'password1234',
      'abcdefghijkl',
    ]) {
      test('refuses "$password"', () {
        expect(service.isStrongEnough(password), isFalse);
      });
    }

    for (final password in [
      'correct horse battery staple',
      r'Kx9#mQ2$vL7p',
    ]) {
      test('takes "$password"', () {
        expect(service.isStrongEnough(password), isTrue);
      });
    }

    test('under 8 characters is weak, under 12 at most fair', () {
      expect(service.assess('Kx9#mQ2').level, PasswordStrengthLevel.weak);
      expect(service.assess(r'Kx9#mQ2$vL7').level, PasswordStrengthLevel.fair);
      expect(service.isTooShort(r'Kx9#mQ2$vL7'), isTrue);
      expect(service.isTooShort(r'Kx9#mQ2$vL7p'), isFalse);
    });
  });

  // Twelve characters are not strength: the level comes from an estimate
  // of the guesses a password takes (`PasswordGuessEstimate`).
  group('real strength, not length (security analysis round 2, 2026-12-22)',
      () {
    for (final password in [
      // The eight the analysis found accepted.
      '112233445566',
      '135791357913',
      '0102030405060',
      '199020052010',
      'summerholiday',
      'mynameistamar',
      'tamartamar12',
      'londonlondon1',
      // And their kind: digits only, a phone number, dates, a keyboard
      // row, words with a year, three plain words, a common word dressed
      // up.
      '840295731628',
      '995551234567',
      '25121990250319',
      'qwertyuiopasdf',
      'password2026!!',
      'Tbilisi2024!Home',
      'rivers under lime',
      'Strong!2Password',
      'sunshine-sunshine-1',
      'abcdefghijklmnop',
    ]) {
      test('refuses "$password"', () {
        expect(service.isStrongEnough(password), isFalse);
        expect(
          service.guessBits(password),
          lessThan(PasswordStrengthService.goodBits),
        );
      });
    }

    for (final password in [
      'correct horse battery staple',
      'four random common words',
      'umbrella-kiwi-tractor-flute',
      r'Kx9#mQ2$vL7p',
      r'aB3$xY9!kQ2#',
      'xkqzvbntwmfp',
      '8402957316284',
      'N0t-A-W0rd-At-All',
      'თბილისი ჩემი ლამაზი ქალაქია',
    ]) {
      test('takes "$password"', () {
        expect(service.isStrongEnough(password), isTrue);
      });
    }

    test('the length rule still holds for a random short one', () {
      expect(service.guessBits(r'Kx9#mQ2$vL7'), greaterThan(40));
      expect(service.isStrongEnough(r'Kx9#mQ2$vL7'), isFalse);
    });

    test('saying it again, forwards or backwards, adds almost nothing', () {
      final once = service.guessBits('correct horse');
      final twice = service.guessBits('correct horse correct horse');
      final mirrored = service.guessBits('correct horse esroh tcerroc');
      expect(twice - once, lessThan(8));
      expect(mirrored - once, lessThan(10));
    });

    test('more of the same kind of choice is more', () {
      expect(
        service.guessBits('correct horse battery staple'),
        greaterThan(service.guessBits('correct horse battery')),
      );
      expect(
        service.guessBits('84029573162841'),
        greaterThan(service.guessBits('8402957316284')),
      );
    });

    test('a very long password is measured without a long wait', () {
      // Round 3 added the strand readings: still far inside the bound.
      final watch = Stopwatch()..start();
      final long =
          List.generate(4000, (i) => 'kq7#x'[(i * 7 + i ~/ 5) % 5]).join();
      expect(service.guessBits(long), greaterThan(60));
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });
  });

  // Patterns between the characters: woven strands, the usual swaps,
  // written dates, phone numbers, keyboard rows of the home market.
  group('well-known patterns (security analysis round 3, 2026-12-22)', () {
    for (final password in [
      // Every string the analysis found accepted.
      '1q2w3e4r5t6y',
      'q1w2e3r4t5y6',
      'a1b2c3d4e5f6',
      'z1x2c3v4b5n6',
      'P@ssw0rd2024!',
      r'P@$$w0rd1234',
      'N0v3mb3r2024',
      'J0hnSm1th1990',
      'h3ll0w0rld123',
      'l3tm31n2024!',
      r'!@#$%^&*()_+',
      'p.a.s.s.w.o.r.d',
      'i.l.o.v.e.y.o.u',
      'a.b.c.d.e.f.g',
      'Aa1!Bb2@Cc3#',
      '+447911853620',
      '15.05.1990 22.11.2015',
      'thequickbrownfoxjumps',
      // Georgian: two plain words, a phrase of three, the top keyboard
      // row and on into the next.
      'გამარჯობა საქართველო',
      'თბილისი ჩემი ქალაქია',
      'ქწერტყუიოპასდფგჰ',
      // And their kind.
      '+995577349182',
      '15/05/1990-tamar',
      r'qwertyuiop[]\',
      'q1w2e3r4t5y6u7',
      'zaq12wsxZAQ!',
      'Qq123456789!',
      'aA1!aA1!aA1!',
      'abcABC123!@#',
      'x1y2z3x1y2z3',
      'm1n2b3v4c5x6',
      '1-2-3-4-5-6-7',
      '12-34-56-78-90',
      'T3stT3stT3st1',
      's3cr3tp4ssw0rd',
      'tamar tamar tamar',
      // Two of its three words are among the most used passwords.
      'purple-monkey-dishwasher',
    ]) {
      test('refuses "$password"', () {
        expect(service.isStrongEnough(password), isFalse);
        expect(
          service.guessBits(password),
          lessThan(PasswordStrengthService.goodBits),
        );
      });
    }

    // Random ones keep what they deserve: the new readings must not mark
    // down a password for the look of its strands or for a digit that
    // could stand for a letter.
    for (final password in [
      r'Kx9#mQ2$vL7p',
      r'aB3$xY9!kQ2#',
      'Vf3!pQz8#Lm2',
      'k7m2p9x4q1w8',
      'hjR4vN8sQ2zL',
      'gT5-rW9-kL2-pX7',
      'xkqzvbntwmfp',
      'correct horse battery staple',
      'მე მიყვარს ჩემი ქალაქი',
    ]) {
      test('takes "$password"', () {
        expect(service.isStrongEnough(password), isTrue);
      });
    }

    test('a common password in its usual disguise is that password', () {
      for (final password in ['P@ssw0rd', r'Pa$$word', 'l3tm31n', 'Adm1n']) {
        expect(
          service.assess(password).score,
          0,
          reason: password,
        );
      }
    });

    test('the bundled list is lower case, without doubles by construction', () {
      expect(commonPasswords.length, greaterThan(400));
      for (final word in commonPasswords) {
        expect(word, word.toLowerCase());
        expect(word.runes.length, greaterThanOrEqualTo(3), reason: word);
      }
    });

    test(
        'an existing password is never measured: the gate has no caller '
        'on an unlock path', () {
      // Pinned from the source: unlocking calls no strength check.
      for (final path in [
        'lib/src/fuzzy_auth/bloc/fuzzy_auth_store/fuzzy_auth_cubit.dart',
        'lib/src/fuzzy_auth/data/repositories/chat_auth_repository.dart',
      ]) {
        final source = File(path).readAsStringSync();
        expect(source, isNot(contains('isStrongEnough')), reason: path);
        expect(
          source,
          isNot(contains('PasswordStrengthService')),
          reason: path,
        );
      }
    });
  });
}
