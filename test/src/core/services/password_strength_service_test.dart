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

  test('assess returns strong for complex password', () {
    final result = service.assess('Strong!2Password');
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
      'Strong!2Password',
      'rivers under lime',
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
}
