import 'dart:io';
import 'dart:math';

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
        'the app password and the safe password take anything except an '
        'empty one (owner decision, 2026-12-23)', () {
      expect(service.isAccepted(''), isFalse);
      for (final password in [
        'a',
        ' ',
        '1234',
        'password',
        'qwerty',
        'aaaa',
        'ნ',
        r'Kx9#mQ2$vL7pR4',
      ]) {
        expect(service.isAccepted(password), isTrue, reason: password);
      }
    });

    group('which passwords are advice and which are a rule', () {
      const definedIn = 'lib/src/core/services/password_strength_service/'
          'password_strength_service.dart';

      List<String> filesWith(String call) => Directory('lib/src')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file.readAsStringSync().contains(call))
          .map((file) => file.path.replaceAll(r'\', '/'))
          .where((path) => path != definedIn)
          .map((path) => path.split('/').last)
          .toList()
        ..sort();

      test(
          'a password that locks something leaving the device must reach '
          'Good: locked text, locked files, the saved history file', () {
        expect(filesWith('isStrongEnough('), [
          'basic_encryption_cubit.dart',
          'custom_file_processing_cubit.dart',
          'history_export_sheet.dart',
          'lock_flow_cubit.dart',
        ]);
      });

      test(
          'only the app password and the safe password take any non-empty '
          'password', () {
        expect(filesWith('isAccepted('), [
          'fuzzy_user_auth_preferences_cubit.dart',
          'master_password_recovery_cubit.dart',
          'master_password_setup_cubit.dart',
          'new_password_fields.dart',
          'vault_crypto_repository.dart',
        ]);
      });

      test(
          'the meter says "You can still use it." only where the fields '
          'for those two passwords show it', () {
        expect(filesWith('isAdvice: true'), [
          'new_password_fields.dart',
        ]);
        // Those fields are used by the master password and the safe pages
        // only.
        expect(filesWith('NewPasswordFields('), [
          'change_master_password_page.dart',
          'master_password_recovery_page.dart',
          'master_password_setup_page.dart',
          'new_password_fields.dart',
          'safe_opens_with_page.dart',
          'vault_recovery_form.dart',
        ]);
      });

      test('opening a locked item measures nothing', () {
        // Pinned from the source: the two cubits that lock with a password
        // call the gate once each, on the locking path.
        final basics = File(
          'lib/src/fuzzy_basics/bloc/basic_encryption_cubit/'
          'basic_encryption_cubit.dart',
        ).readAsStringSync();
        expect('isStrongEnough('.allMatches(basics).length, 1);
        expect(
          basics.indexOf('isStrongEnough('),
          lessThan(basics.indexOf('Future<void> decryptText')),
        );
        final files = File(
          'lib/src/fuzzy_basics/bloc/custom_file_processing_cubit/'
          'custom_file_processing_cubit.dart',
        ).readAsStringSync();
        expect(
          files,
          contains(
            'processingOption is FileEncryptionOption &&\n'
            '        !passwordStrengthService.isStrongEnough(customKey)',
          ),
        );
        for (final path in [
          'lib/src/fuzzzy_ink/bloc/open_flow_cubit/open_flow_cubit.dart',
        ]) {
          expect(
            File(path).readAsStringSync(),
            isNot(contains('isStrongEnough')),
            reason: path,
          );
        }
      });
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

  // The readings of round 3 also marked down passwords that are random.
  // They are kept to what people write, and nothing that was refused came
  // back.
  group('patterns without a price on random ones (final check, 2026-12-22)',
      () {
    for (final password in [
      // Refused by the round-three rules, of the kind of its list: these
      // rested on the loose readings that are gone, and stay refused.
      'qw12er34ty56',
      '12qw34er56ty',
      'qwe123rty456',
      '1qa2ws3ed4rf',
      'y6t5r4e3w2q1',
      'M!ck3yM0use1',
      'Tr0ub4dor&3xyz',
      'S3cur1ty2024!',
      'Pr1nc3ss1990',
      'W3lc0me2024!',
      'Ch@ngeM3N0w!',
      'D3c3mb3r2026!',
      'Adm1n1str@t0r',
      r'$uperm@n2024',
      'B@tum12024!!',
      'G1org1G1org1',
      'Passw0rd!Passw0rd!',
      'i-l-o-v-e-u-2-0-2-4',
      'p_a_s_s_w_0_r_d',
      'pas.swo.rd1.234',
      'aaa111bbb222',
      'abcd1234efgh',
      '15may1990tamar',
      '15.05.90 22.11.15',
      '1990-05-15T22:11',
      'internationalization',
      'correcthorsebatterystaple',
      'giorgigiorgi1990',
      'Giorgi Giorgi Giorgi',
      'მე მიყვარს საქართველო',
      // A list word is a word like the others only among four or more:
      // three words, or four that are all on the list, stay under the bar.
      'purple-monkey-dishwasher',
      'monkey dragon master shadow',
      'summer dragon holiday',
      // A phone number written with separators is still a phone number.
      '+995 577 34 91 82',
      '+995-577-349-182',
      '+995(577)349182',
      '+44 7911 853620',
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
      // The examples of the final check: a random mix whose pieces read
      // like disguised words, and random words of which some are on the
      // common list.
      'n1xfek8pv3dl',
      'hazel yarn socket silver',
      'wagon eagle piano coffee unicorn',
      'dolphin ivory kayak wizard',
      'thunder-magnet-apple-spider',
      'coffee candle window thunder',
      // A plus sign and a few digits are no phone number.
      'kq+7 3zt-91 xw',
    ]) {
      test('takes "$password"', () {
        expect(service.isStrongEnough(password), isTrue);
      });
    }

    // The same random passwords every run. The floors sit a little under
    // what this estimate takes (in brackets: the estimate before round 3,
    // then round 3, of 1000 with the final check's seed), far above what
    // round 3 took.
    const lower = 'abcdefghijklmnopqrstuvwxyz';
    const upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const digits = '0123456789';
    const words = [
      'apple',
      'river',
      'stone',
      'cloud',
      'tiger',
      'lemon',
      'piano',
      'candle',
      'forest',
      'window',
      'silver',
      'rocket',
      'garden',
      'bridge',
      'pencil',
      'marble',
      'button',
      'coffee',
      'jungle',
      'mirror',
      'planet',
      'ribbon',
      'saddle',
      'tunnel',
      'violet',
      'walnut',
      'yellow',
      'zipper',
      'anchor',
      'basket',
      'camera',
      'dragonfly',
      'engine',
      'falcon',
      'guitar',
      'hammer',
      'island',
      'jacket',
      'kettle',
      'ladder',
      'magnet',
      'needle',
      'orange',
      'pepper',
      'quartz',
      'rabbit',
      'sailor',
      'ticket',
      'umbrella',
      'valley',
      'wizard',
      'yogurt',
      'zebra',
      'acorn',
      'blanket',
      'cactus',
      'dolphin',
      'elbow',
      'feather',
      'glacier',
      'harbor',
      'iceberg',
      'jigsaw',
      'kitten',
      'lantern',
      'meadow',
      'nickel',
      'oyster',
      'parrot',
      'quiver',
      'raven',
      'spider',
      'thunder',
      'unicorn',
      'velvet',
      'whistle',
      'xylophone',
      'yonder',
      'zenith',
      'almond',
      'bucket',
      'copper',
      'dagger',
      'ember',
      'fossil',
      'gravel',
      'helmet',
      'insect',
      'jersey',
      'kernel',
      'lizard',
      'mitten',
      'napkin',
      'otter',
      'pillow',
      'quill',
      'radish',
      'socket',
      'turnip',
      'urchin',
      'vessel',
      'wagon',
      'yarn',
      'zinc',
      'arrow',
      'bamboo',
      'cradle',
      'donkey',
      'eagle',
      'fiddle',
      'goblet',
      'hazel',
      'ivory',
      'juniper',
      'kayak',
      'locket',
      'muffin',
      'nutmeg',
      'onion',
      'puddle',
    ];
    String characters(Random random, String from, int count) => [
          for (var i = 0; i < count; i++) from[random.nextInt(from.length)],
        ].join();
    String phrase(Random random, int count, String between) => [
          for (var i = 0; i < count; i++) words[random.nextInt(words.length)],
        ].join(between);
    final controls = <String, (String Function(Random), double)>{
      // (816, 712)
      '12 characters of every kind': (
        (random) => characters(
              random,
              '$lower$upper$digits!@#\$%^&*()-_=+',
              12,
            ),
        0.78,
      ),
      // (538, 357)
      '12 letters of both cases and digits': (
        (random) => characters(random, '$lower$upper$digits', 12),
        0.48,
      ),
      // (436, 176)
      '12 small letters and digits': (
        (random) => characters(random, '$lower$digits', 12),
        0.33,
      ),
      // (909, 737)
      '16 small letters and digits': (
        (random) => characters(random, '$lower$digits', 16),
        0.86,
      ),
      // (721, 589)
      '14 digits': ((random) => characters(random, digits, 14), 0.63),
      // (989, 884)
      'four random words with spaces': (
        (random) => phrase(random, 4, ' '),
        0.95,
      ),
      // (964, 725)
      'four random words written together': (
        (random) => phrase(random, 4, ''),
        0.87,
      ),
      // (1000, 998)
      'five random words with spaces': (
        (random) => phrase(random, 5, ' '),
        0.99,
      ),
    };
    for (final MapEntry(key: kind, value: (make, floor)) in controls.entries) {
      test('takes most of: $kind', () {
        final random = Random(20261222);
        const tries = 500;
        var taken = 0;
        for (var i = 0; i < tries; i++) {
          if (service.isStrongEnough(make(random))) taken++;
        }
        expect(taken / tries, greaterThanOrEqualTo(floor), reason: kind);
      });
    }
  });
}
