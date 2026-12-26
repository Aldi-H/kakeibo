import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/features/currencies/data/dtos/currency_dto.dart';

void main() {
  group('CurrencyDto', () {
    test('parses integer and string decimal_places accurately', () {
      final idr = CurrencyDto.fromJson({
        'code': 'idr',
        'name': 'Indonesian Rupiah',
        'symbol': 'Rp',
        'decimal_places': 0,
      }).toDomain();

      expect(idr.code, 'IDR');
      expect(idr.name, 'Indonesian Rupiah');
      expect(idr.symbol, 'Rp');
      expect(idr.decimalPlaces, 0);

      final usd = CurrencyDto.fromJson({
        'code': 'USD',
        'name': 'US Dollar',
        'symbol': r'$',
        'decimal_places': '2',
      }).toDomain();

      expect(usd.decimalPlaces, 2);
    });

    test('throws FormatException when decimal_places is missing', () {
      expect(
        () => CurrencyDto.fromJson({
          'code': 'JPY',
          'name': 'Japanese Yen',
          'symbol': '¥',
          'decimal_places': null,
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
