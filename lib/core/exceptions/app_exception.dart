import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Base application exception with a user-safe message.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// Authentication and session failures.
final class AppAuthException extends AppException {
  const AppAuthException(super.message, {super.cause});
}

/// Network connectivity and timeout failures.
final class AppNetworkException extends AppException {
  const AppNetworkException(super.message, {super.cause});
}

/// Database query, RLS, and serialization failures.
final class AppDataException extends AppException {
  const AppDataException(super.message, {super.cause});
}

/// Client-side input validation failures.
final class AppValidationException extends AppException {
  const AppValidationException(super.message, {super.cause});
}

/// Maps Supabase, network, and unexpected errors into user-friendly exceptions
/// without exposing raw stack traces or tokens.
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
      );
    }
    if (normalized.contains('email not confirmed')) {
      return AppAuthException(
        'Please confirm your email address before signing in.',
        cause: error,
      );
    }
    if (normalized.contains('user already registered') ||
        normalized.contains('already been registered')) {
      return AppAuthException(
        'An account with this email already exists.',
        cause: error,
      );
    }
    return AppAuthException(
      error.message.trim().isEmpty
          ? 'Authentication failed. Please try again.'
          : error.message.trim(),
      cause: error,
    );
  }

  if (error is PostgrestException) {
    if (error.code == '42501') {
      return AppAuthException(
        'You do not have permission to access this financial data.',
        cause: error,
      );
    }
    if (error.code == 'PGRST301') {
      return AppAuthException(
        'Your session has expired. Please sign in again.',
        cause: error,
      );
    }
    return AppDataException(
      'Unable to load financial data from the server. Please try again.',
      cause: error,
    );
  }

  if (error is SocketException || error is TimeoutException) {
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
