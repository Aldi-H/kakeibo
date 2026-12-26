/// Supported ISO currency metadata sourced from `public.currencies`.
final class Currency {
  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.decimalPlaces,
  });

  final String code;
  final String name;
  final String symbol;
  final int decimalPlaces;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Currency &&
            other.code == code &&
            other.name == name &&
            other.symbol == symbol &&
            other.decimalPlaces == decimalPlaces);
  }

  @override
  int get hashCode => Object.hash(code, name, symbol, decimalPlaces);
}
