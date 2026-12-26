import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';

void main() {
  group('DecimalParser.parse', () {
    test('parses int, double, Decimal, and string values cleanly', () {
      expect(DecimalParser.parse(42), Decimal.fromInt(42));
      expect(DecimalParser.parse(12.34), Decimal.parse('12.34'));
      expect(
        DecimalParser.parse(Decimal.parse('99.0001')),
        Decimal.parse('99.0001'),
      );
      expect(
        DecimalParser.parse('  1234567890123456.1234  '),
        Decimal.parse('1234567890123456.1234'),
      );
      expect(
        DecimalParser.parse('0.00452100'),
        Decimal.parse('0.004521'),
      );
    });

    test('handles null with fallback and throws without fallback', () {
      expect(
        DecimalParser.parse(null, fallback: Decimal.zero),
        Decimal.zero,
      );
      expect(
        () => DecimalParser.parse(null),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException on invalid strings or non-finite doubles', () {
      expect(
        () => DecimalParser.parse('not-a-number'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => DecimalParser.parse(double.nan),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => DecimalParser.parse(double.infinity),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('DecimalParser.tryParse', () {
    test('returns null on null, empty, invalid, or non-finite input', () {
      expect(DecimalParser.tryParse(null), isNull);
      expect(DecimalParser.tryParse('   '), isNull);
      expect(DecimalParser.tryParse('abc'), isNull);
      expect(DecimalParser.tryParse(double.nan), isNull);
      expect(DecimalParser.tryParse(Object()), isNull);
    });
  });

  group('DecimalParser.percentage', () {
    test('returns null when denominator is zero', () {
      expect(
        DecimalParser.percentage(
          numerator: Decimal.fromInt(50),
          denominator: Decimal.zero,
        ),
        isNull,
      );
    });

    test('handles repeating fractions safely without throwing', () {
      expect(
        DecimalParser.percentage(
          numerator: Decimal.fromInt(1),
          denominator: Decimal.fromInt(3),
          scale: 1,
        ),
        Decimal.parse('33.3'),
      );
      expect(
        DecimalParser.percentage(
          numerator: Decimal.fromInt(2),
          denominator: Decimal.fromInt(3),
          scale: 1,
        ),
        Decimal.parse('66.7'),
      );
    });

    test('preserves negative sign for decreases', () {
      expect(
        DecimalParser.percentage(
          numerator: Decimal.fromInt(-25),
          denominator: Decimal.fromInt(100),
          scale: 1,
        ),
        Decimal.parse('-25.0'),
      );
    });
  });
}
