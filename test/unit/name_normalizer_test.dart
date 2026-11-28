import 'package:flutter_test/flutter_test.dart';
import 'package:shooting_games/domain/name_normalizer.dart';

void main() {
  group('NameNormalizer Tests', () {
    test(
      'extractTargetLetters extracts uppercase letters and allows many letters',
      () {
        expect(NameNormalizer.extractTargetLetters('Alexander'), 'ALEXANDER');
        expect(
          NameNormalizer.extractTargetLetters(' Shyam-Sundar #1! '),
          'SHYAMSUNDAR',
        );
        expect(NameNormalizer.extractTargetLetters('Mary-Jane'), 'MARYJANE');
      },
    );

    test('extractTargetLetters allows up to 12 characters', () {
      final longName = 'ChristopherAlex';
      final extracted = NameNormalizer.extractTargetLetters(longName);
      expect(extracted.length, 12);
    });

    test('isValid accepts one to twelve target letters', () {
      expect(NameNormalizer.isValid('A'), isTrue);
      expect(NameNormalizer.isValid('AKS'), isTrue);
      expect(NameNormalizer.isValid('Alexander'), isTrue);
      expect(NameNormalizer.isValid('ChristopherAlex'), isFalse);
      expect(NameNormalizer.isValid(''), isFalse);
      expect(NameNormalizer.isValid('   '), isFalse);
      expect(NameNormalizer.isValid('12345'), isFalse);
      expect(NameNormalizer.isValid('!@#\$%^&*()'), isFalse);
    });

    test(
      'validate accepts short names and rejects names over twelve letters',
      () {
        expect(NameNormalizer.validate(''), 'Please enter your username');
        expect(NameNormalizer.validate('   '), 'Please enter your username');
        expect(
          NameNormalizer.validate('1234'),
          'Username must contain letters (A-Z)',
        );
        expect(NameNormalizer.validate('AKS'), isNull);
        expect(NameNormalizer.validate('Alexander'), isNull);
        expect(
          NameNormalizer.validate('ChristopherAlex'),
          'Name cannot exceed 12 letters',
        );
      },
    );

    test('cleanDisplayName trims and normalizes internal spaces', () {
      expect(NameNormalizer.cleanDisplayName('  Alex   Smith  '), 'Alex Smith');
    });
  });
}
