import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email validates presence and format', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.email('aldi@example.com'), isNull);
    });

    test('password enforces minimum length', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirmPassword checks equality', () {
      expect(Validators.confirmPassword('', 'secret1'), isNotNull);
      expect(Validators.confirmPassword('secret2', 'secret1'), isNotNull);
      expect(Validators.confirmPassword('secret1', 'secret1'), isNull);
    });

    test('requiredText rejects empty and whitespace-only values', () {
      expect(Validators.requiredText('   ', fieldName: 'Name'), isNotNull);
      expect(Validators.requiredText('BCA', fieldName: 'Name'), isNull);
    });

    test('positiveDecimal rejects empty, invalid, zero, and negative values', () {
      expect(Validators.positiveDecimal(''), isNotNull);
      expect(Validators.positiveDecimal('abc'), isNotNull);
      expect(Validators.positiveDecimal('0'), isNotNull);
      expect(Validators.positiveDecimal('-10'), isNotNull);
      expect(Validators.positiveDecimal('15000.25'), isNull);
    });

    test('nonNegativeDecimal allows zero and rejects negative values', () {
      expect(Validators.nonNegativeDecimal(''), isNotNull);
      expect(Validators.nonNegativeDecimal('abc'), isNotNull);
      expect(Validators.nonNegativeDecimal('-0.01'), isNotNull);
      expect(Validators.nonNegativeDecimal('0'), isNull);
      expect(Validators.nonNegativeDecimal('500'), isNull);
    });
  });
}
