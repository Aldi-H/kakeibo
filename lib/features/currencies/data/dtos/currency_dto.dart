import 'package:kakeibo/features/currencies/domain/models/currency.dart';

/// DTO mapping a row from `public.currencies`.
final class CurrencyDto {
  const CurrencyDto({
    required this.code,
    required this.name,
    required this.symbol,
    required this.decimalPlaces,
  });

  factory CurrencyDto.fromJson(Map<String, dynamic> json) {
    final decimalsRaw = json['decimal_places'];
    final decimalPlaces = switch (decimalsRaw) {
      final int value => value,
      final num value => value.toInt(),
      final String value => int.parse(value.trim()),
      _ => throw const FormatException('Missing or invalid decimal_places.'),
    };

    return CurrencyDto(
      code: (json['code'] as String).trim().toUpperCase(),
      name: (json['name'] as String).trim(),
      symbol: (json['symbol'] as String).trim(),
      decimalPlaces: decimalPlaces,
    );
  }

  final String code;
  final String name;
  final String symbol;
  final int decimalPlaces;

  Currency toDomain() {
    return Currency(
      code: code,
      name: name,
      symbol: symbol,
      decimalPlaces: decimalPlaces,
    );
  }
}
