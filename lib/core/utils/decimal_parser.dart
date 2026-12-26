import 'package:decimal/decimal.dart';

/// Exact numeric parsing and safe percentage helpers backed by [Decimal].
///
/// PostgreSQL returns `NUMERIC(20,4)`, `NUMERIC(20,10)`, and `NUMERIC(24,8)`
/// values via PostgREST as JSON numbers or strings. Parsing directly into
/// [Decimal] avoids IEEE-754 floating-point rounding drift.
abstract final class DecimalParser {
  static final Decimal _hundred = Decimal.fromInt(100);

  /// Parses [value] into a [Decimal].
  ///
  /// When [value] is `null`, returns [fallback] if provided; otherwise throws
  /// a [FormatException].
  static Decimal parse(Object? value, {Decimal? fallback}) {
    if (value == null) {
      if (fallback != null) {
        return fallback;
      }
      throw const FormatException('Expected numeric value, got null.');
    }

    if (value is Decimal) {
      return value;
    }

    if (value is int) {
      return Decimal.fromInt(value);
    }

    if (value is double) {
      if (!value.isFinite) {
        throw FormatException('Expected finite numeric value, got $value.');
      }
      return Decimal.parse(value.toString());
    }

    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        if (fallback != null) {
          return fallback;
        }
        throw const FormatException('Expected numeric string, got empty text.');
      }
      final parsed = Decimal.tryParse(trimmed);
      if (parsed != null) {
        return parsed;
      }
      if (fallback != null) {
        return fallback;
      }
      throw FormatException('Invalid decimal value: "$value".');
    }

    if (fallback != null) {
      return fallback;
    }
    throw FormatException(
      'Unsupported numeric value type: ${value.runtimeType}.',
    );
  }

  /// Attempts to parse [value] into a [Decimal], returning `null` if [value]
  /// is `null` or cannot be parsed cleanly.
  static Decimal? tryParse(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is Decimal) {
      return value;
    }

    if (value is int) {
      return Decimal.fromInt(value);
    }

    if (value is double) {
      if (!value.isFinite) {
        return null;
      }
      return Decimal.tryParse(value.toString());
    }

    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        return null;
      }
      return Decimal.tryParse(trimmed);
    }

    return null;
  }

  /// Computes `(numerator * 100) / denominator` rounded to [scale] decimal
  /// places using [Decimal] arithmetic.
  ///
  /// Returns `null` when [denominator] is zero. Repeating rational fractions
  /// (such as `1 / 3`) are safely converted with finite intermediate precision.
  static Decimal? percentage({
    required Decimal numerator,
    required Decimal denominator,
    int scale = 1,
  }) {
    if (denominator == Decimal.zero) {
      return null;
    }

    final intermediateScale = scale + 4;
    final ratio = (numerator * _hundred) / denominator;
    return ratio
        .toDecimal(scaleOnInfinitePrecision: intermediateScale)
        .round(scale: scale);
  }
}
