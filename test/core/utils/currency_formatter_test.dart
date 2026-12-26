import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter.format', () {
    test('formats all 5 seeded Kakeibo currencies accurately', () {
      expect(
        CurrencyFormatter.format(Decimal.parse('15250000'), 'IDR'),
        'Rp 15.250.000',
      );
      expect(
        CurrencyFormatter.format(Decimal.parse('120000'), 'JPY'),
        '¥120,000',
      );
      expect(
        CurrencyFormatter.format(Decimal.parse('1250.5'), 'USD'),
        r'$1,250.50',
      );
      expect(
        CurrencyFormatter.format(Decimal.parse('850'), 'SGD'),
        r'S$850.00',
      );
      expect(
        CurrencyFormatter.format(Decimal.parse('3200'), 'MYR'),
        'RM 3,200.00',
      );
    });

    test('handles negative values, explicit plus sign, and huge decimals', () {
      expect(
        CurrencyFormatter.format(Decimal.parse('-450000'), 'IDR'),
        '-Rp 450.000',
      );
      expect(
        CurrencyFormatter.format(
          Decimal.parse('1000000'),
          'IDR',
          showPlusSign: true,
        ),
        '+Rp 1.000.000',
      );
      expect(
        CurrencyFormatter.format(
          Decimal.parse('9999999999999999.1234'),
          'USD',
        ),
        r'$9,999,999,999,999,999.12',
      );
    });
  });

  group('CurrencyFormatter.formatCompact', () {
    test('formats compact scales using Decimal division', () {
      expect(
        CurrencyFormatter.formatCompact(Decimal.parse('15200000'), 'IDR'),
        'Rp 15.2M',
      );
      expect(
        CurrencyFormatter.formatCompact(Decimal.parse('450000'), 'IDR'),
        'Rp 450K',
      );
      expect(
        CurrencyFormatter.formatCompact(Decimal.parse('1200'), 'USD'),
        r'$1.2K',
      );
    });
  });

  group('CurrencyFormatter.formatQuantity', () {
    test('trims trailing zeros without rounding non-zero fractional digits', () {
      expect(
        CurrencyFormatter.formatQuantity(Decimal.parse('100.0000')),
        '100',
      );
      expect(
        CurrencyFormatter.formatQuantity(Decimal.parse('12.5000')),
        '12.5',
      );
      expect(
        CurrencyFormatter.formatQuantity(Decimal.parse('0.00452100')),
        '0.004521',
      );
    });
  });

  group('CurrencyFormatter.formatPercent', () {
    test('formats signed and unsigned percentages', () {
      expect(
        CurrencyFormatter.formatPercent(
          Decimal.parse('12.5'),
          showPlusSign: true,
        ),
        '+12.5%',
      );
      expect(
        CurrencyFormatter.formatPercent(Decimal.parse('-4.2')),
        '-4.2%',
      );
    });
  });
}
