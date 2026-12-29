import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Base application exception carrying a user-safe message and optional code.
sealed class AppException implements Exception {
  const AppException(
    this.message, {
    this.cause,
    this.code,
  });

  final String message;
  final Object? cause;
  final String? code;

  @override
  String toString() => message;
}

/// Authentication and session failures.
final class AppAuthException extends AppException {
  const AppAuthException(super.message, {super.cause, super.code});
}

/// Authorization / RLS permission failures.
final class AppPermissionException extends AppException {
  const AppPermissionException(super.message, {super.cause, super.code});
}

/// Network connectivity and timeout failures.
final class AppNetworkException extends AppException {
  const AppNetworkException(super.message, {super.cause, super.code});
}

/// Database query, serialization, and unexpected server failures.
final class AppDataException extends AppException {
  const AppDataException(super.message, {super.cause, super.code});
}

/// Client-side input or database constraint validation failures.
final class AppValidationException extends AppException {
  const AppValidationException(super.message, {super.cause, super.code});
}

/// Maps Supabase, PostgreSQL, network, and parsing errors into user-friendly
/// [AppException] instances without leaking raw stack traces or credentials.
AppException mapSupabaseError(Object error) {
  if (error is AppException) {
    return error;
  }

  if (error is AuthException) {
    final normalized = error.message.toLowerCase();
    if (normalized.contains('invalid login credentials')) {
      return AppAuthException(
        'Invalid email or password. Please try again.',
        cause: error,
        code: error.code,
      );
    }
    if (normalized.contains('email not confirmed')) {
      return AppAuthException(
        'Please confirm your email address before signing in.',
        cause: error,
        code: error.code,
      );
    }
    if (normalized.contains('user already registered') ||
        normalized.contains('already been registered')) {
      return AppAuthException(
        'An account with this email already exists.',
        cause: error,
        code: error.code,
      );
    }
    if (normalized.contains('rate limit') ||
        normalized.contains('too many requests')) {
      return AppAuthException(
        'Too many attempts. Please wait a moment and try again.',
        cause: error,
        code: error.code,
      );
    }
    return AppAuthException(
      error.message.trim().isEmpty
          ? 'Authentication failed. Please try again.'
          : error.message.trim(),
      cause: error,
      code: error.code,
    );
  }

  if (error is PostgrestException) {
    return switch (error.code) {
      '42501' => AppPermissionException(
        'You do not have permission to access this financial data.',
        cause: error,
        code: error.code,
      ),
      'PGRST301' => AppAuthException(
        'Your session has expired. Please sign in again.',
        cause: error,
        code: error.code,
      ),
      '23505' => AppValidationException(
        'A record with the same value already exists.',
        cause: error,
        code: error.code,
      ),
      '23514' => AppValidationException(
        'The submitted values violate a financial data rule. Please review and try again.',
        cause: error,
        code: error.code,
      ),
      '23503' => AppValidationException(
        'A related record could not be found or is still in use.',
        cause: error,
        code: error.code,
      ),
      _ => AppDataException(
        'Unable to load or save financial data right now. Please try again.',
        cause: error,
        code: error.code,
      ),
    };
  }

  if (error is SocketException ||
      error is TimeoutException ||
      error is HttpException ||
      error is HandshakeException) {
    return AppNetworkException(
      'Connection error. Check your internet connection and try again.',
      cause: error,
    );
  }

  if (error is FormatException) {
    return AppDataException(
      'Received unexpected financial data format from the server.',
      cause: error,
    );
  }

  return AppDataException(
    'Something went wrong while processing your request. Please try again.',
    cause: error,
  );
}
