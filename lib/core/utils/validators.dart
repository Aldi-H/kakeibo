import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';

/// Shared form validators for authentication and financial input fields.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    if (password.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String expected) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Please confirm your password.';
    }
    if (confirm != expected) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? requiredText(String? value, {required String fieldName}) {
    if ((value?.trim() ?? '').isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? positiveDecimal(
    String? value, {
    String fieldName = 'Amount',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldName is required.';
    }
    final parsed = DecimalParser.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid numeric value.';
    }
    if (parsed <= Decimal.zero) {
      return '$fieldName must be greater than zero.';
    }
    return null;
  }

  static String? nonNegativeDecimal(
    String? value, {
    String fieldName = 'Amount',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldName is required.';
    }
    final parsed = DecimalParser.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid numeric value.';
    }
    if (parsed < Decimal.zero) {
      return '$fieldName cannot be negative.';
    }
    return null;
  }
}
