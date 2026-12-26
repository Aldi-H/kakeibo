import 'package:decimal/decimal.dart';

class _CurrencySpec {
  const _CurrencySpec({
    required this.symbol,
    required this.decimals,
    required this.groupSeparator,
    required this.decimalSeparator,
  });

  final String symbol;
  final int decimals;
  final String groupSeparator;
  final String decimalSeparator;
}

/// Precision-preserving formatter for Kakeibo monetary values, quantities,
/// and percentages.
///
/// Formats directly from [Decimal] strings so `NUMERIC(20,4)` and
/// `NUMERIC(24,8)` values never lose precision through `double` conversion.
abstract final class CurrencyFormatter {
  static const Map<String, _CurrencySpec> _specs = {
    'IDR': _CurrencySpec(
      symbol: 'Rp ',
      decimals: 0,
      groupSeparator: '.',
      decimalSeparator: ',',
    ),
    'JPY': _CurrencySpec(
      symbol: '¥',
      decimals: 0,
      groupSeparator: ',',
      decimalSeparator: '.',
    ),
    'USD': _CurrencySpec(
      symbol: r'$',
      decimals: 2,
      groupSeparator: ',',
      decimalSeparator: '.',
    ),
    'SGD': _CurrencySpec(
      symbol: r'S$',
      decimals: 2,
      groupSeparator: ',',
      decimalSeparator: '.',
    ),
    'MYR': _CurrencySpec(
      symbol: 'RM ',
      decimals: 2,
      groupSeparator: ',',
      decimalSeparator: '.',
    ),
  };

  static final Decimal _thousand = Decimal.fromInt(1000);
  static final Decimal _million = Decimal.fromInt(1000000);
  static final Decimal _billion = Decimal.fromInt(1000000000);
  static final Decimal _trillion = Decimal.parse('1000000000000');

  /// Formats [amount] in [currencyCode] without converting to `double`.
  ///
  /// Examples:
  /// - `IDR`: `Rp 15.250.000`, `-Rp 450.000`, `+Rp 1.000.000`
  /// - `JPY`: `¥120,000`
  /// - `USD`: `$1,250.50`
  /// - `SGD`: `S$850.00`
  /// - `MYR`: `RM 3,200.00`
  static String format(
    Decimal amount,
    String currencyCode, {
    bool showPlusSign = false,
  }) {
    final normalizedCode = currencyCode.trim().toUpperCase();
    final spec = _specs[normalizedCode] ??
        _CurrencySpec(
          symbol: '$normalizedCode ',
          decimals: 2,
          groupSeparator: ',',
          decimalSeparator: '.',
        );

    final rounded = amount.round(scale: spec.decimals);
    final isNegative = rounded < Decimal.zero;
    final isPositive = rounded > Decimal.zero;
    final absFixed = rounded.abs().toStringAsFixed(spec.decimals);
    final grouped = _applySeparators(
      absFixed,
      groupSeparator: spec.groupSeparator,
      decimalSeparator: spec.decimalSeparator,
    );

    final sign = isNegative
        ? '-'
        : (showPlusSign && isPositive ? '+' : '');
    return '$sign${spec.symbol}$grouped';
  }

  /// Formats [amount] into a compact string for tight badges or chart labels
  /// using exact [Decimal] division.
  static String formatCompact(
    Decimal amount,
    String currencyCode, {
    bool showPlusSign = false,
  }) {
    final normalizedCode = currencyCode.trim().toUpperCase();
    final spec = _specs[normalizedCode] ??
        _CurrencySpec(
          symbol: '$normalizedCode ',
          decimals: 2,
          groupSeparator: ',',
          decimalSeparator: '.',
        );

    final abs = amount.abs();
    final String body;
    if (abs >= _trillion) {
      body = '${_compactScaled(abs, _trillion)}T';
    } else if (abs >= _billion) {
      body = '${_compactScaled(abs, _billion)}B';
    } else if (abs >= _million) {
      body = '${_compactScaled(abs, _million)}M';
    } else if (abs >= _thousand) {
      body = '${_compactScaled(abs, _thousand)}K';
    } else {
      body = _applySeparators(
        abs.round(scale: spec.decimals).toStringAsFixed(spec.decimals),
        groupSeparator: spec.groupSeparator,
        decimalSeparator: spec.decimalSeparator,
      );
    }

    final sign = amount < Decimal.zero
        ? '-'
        : (showPlusSign && amount > Decimal.zero ? '+' : '');
    return '$sign${spec.symbol}$body';
  }

  /// Formats investment units or stock lots without forcing rounding.
  ///
  /// Trims only trailing fractional zeros (e.g., `100.0000` -> `100`,
  /// `12.5000` -> `12.5`, `0.00452100` -> `0.004521`).
  static String formatQuantity(Decimal value) {
    final isNegative = value < Decimal.zero;
    final raw = value.abs().toString();
    final parts = raw.split('.');
    final integerGrouped = _groupInteger(parts[0], ',');

    if (parts.length == 1) {
      return isNegative ? '-$integerGrouped' : integerGrouped;
    }

    final trimmedFraction = parts[1].replaceFirst(RegExp(r'0+$'), '');
    final formatted = trimmedFraction.isEmpty
        ? integerGrouped
        : '$integerGrouped.$trimmedFraction';
    return isNegative ? '-$formatted' : formatted;
  }

  /// Formats a percentage value (already scaled 0..100).
  static String formatPercent(
    Decimal value, {
    bool showPlusSign = false,
    int decimals = 1,
  }) {
    final rounded = value.round(scale: decimals);
    final sign = rounded < Decimal.zero
        ? ''
        : (showPlusSign && rounded > Decimal.zero ? '+' : '');
    return '$sign${rounded.toStringAsFixed(decimals)}%';
  }

  static String _compactScaled(Decimal abs, Decimal divisor) {
    final scaled = (abs / divisor)
        .toDecimal(scaleOnInfinitePrecision: 4)
        .round(scale: 1);
    final fixed = scaled.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  static String _applySeparators(
    String fixedValue, {
    required String groupSeparator,
    required String decimalSeparator,
  }) {
    final parts = fixedValue.split('.');
    final groupedInt = _groupInteger(parts[0], groupSeparator);
    if (parts.length == 1 || parts[1].isEmpty) {
      return groupedInt;
    }
    return '$groupedInt$decimalSeparator${parts[1]}';
  }

  static String _groupInteger(String digits, String separator) {
    if (digits.length <= 3) {
      return digits;
    }
    final buffer = StringBuffer();
    final length = digits.length;
    for (var i = 0; i < length; i++) {
      if (i > 0 && (length - i) % 3 == 0) {
        buffer.write(separator);
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
