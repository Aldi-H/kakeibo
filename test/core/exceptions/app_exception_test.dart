import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mapSupabaseError', () {
    test('passes through existing AppException instances', () {
      const original = AppValidationException('Already mapped');
      expect(mapSupabaseError(original), same(original));
    });

    test('maps AuthException cases to friendly messages', () {
      final invalid = mapSupabaseError(
        const AuthException('Invalid login credentials'),
      );
      expect(invalid, isA<AppAuthException>());
      expect(invalid.message, contains('Invalid email or password'));

      final unconfirmed = mapSupabaseError(
        const AuthException('Email not confirmed'),
      );
      expect(unconfirmed, isA<AppAuthException>());
      expect(unconfirmed.message, contains('confirm your email'));

      final duplicate = mapSupabaseError(
        const AuthException('User already registered'),
      );
      expect(duplicate, isA<AppAuthException>());
      expect(duplicate.message, contains('already exists'));

      final rateLimit = mapSupabaseError(
        const AuthException('Too many requests'),
      );
      expect(rateLimit, isA<AppAuthException>());
      expect(rateLimit.message, contains('Too many attempts'));
    });

    test('maps PostgrestException codes to typed exceptions', () {
      expect(
        mapSupabaseError(
          const PostgrestException(message: 'denied', code: '42501'),
        ),
        isA<AppPermissionException>(),
      );
      expect(
        mapSupabaseError(
          const PostgrestException(message: 'jwt expired', code: 'PGRST301'),
        ),
        isA<AppAuthException>(),
      );
      expect(
        mapSupabaseError(
          const PostgrestException(message: 'duplicate', code: '23505'),
        ),
        isA<AppValidationException>(),
      );
      expect(
        mapSupabaseError(
          const PostgrestException(message: 'check failed', code: '23514'),
        ),
        isA<AppValidationException>(),
      );
      expect(
        mapSupabaseError(
          const PostgrestException(message: 'fk violation', code: '23503'),
        ),
        isA<AppValidationException>(),
      );
      expect(
        mapSupabaseError(
          const PostgrestException(message: 'other', code: 'XX000'),
        ),
        isA<AppDataException>(),
      );
    });

    test('maps network, format, and unknown exceptions cleanly', () {
      expect(
        mapSupabaseError(const SocketException('offline')),
        isA<AppNetworkException>(),
      );
      expect(
        mapSupabaseError(TimeoutException('timed out')),
        isA<AppNetworkException>(),
      );
      expect(
        mapSupabaseError(const HttpException('connection closed')),
        isA<AppNetworkException>(),
      );
      expect(
        mapSupabaseError(const HandshakeException('tls failed')),
        isA<AppNetworkException>(),
      );
      expect(
        mapSupabaseError(const FormatException('bad json')),
        isA<AppDataException>(),
      );
      expect(
        mapSupabaseError(StateError('unexpected')),
        isA<AppDataException>(),
      );
    });
  });
}
