import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/config/supabase_config.dart';

String _buildJwtWithRole(String role) {
  final header = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
  final payload = base64Url.encode(utf8.encode('{"role":"$role"}'));
  return '$header.$payload.signature';
}

void main() {
  group('SupabaseConfig.validate', () {
    test('accepts valid https URL and publishable key', () {
      expect(
        () => SupabaseConfig.validate(
          url: 'https://example.supabase.co',
          publishableKey: 'sb_publishable_example_key',
        ),
        returnsNormally,
      );
    });

    test('accepts localhost http URL for local Supabase development', () {
      expect(
        () => SupabaseConfig.validate(
          url: 'http://127.0.0.1:54321',
          publishableKey: 'sb_publishable_example_key',
        ),
        returnsNormally,
      );
    });

    test('throws when URL is empty', () {
      expect(
        () => SupabaseConfig.validate(
          url: '   ',
          publishableKey: 'sb_publishable_example_key',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('throws when URL is not https or local http', () {
      expect(
        () => SupabaseConfig.validate(
          url: 'http://example.supabase.co',
          publishableKey: 'sb_publishable_example_key',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('throws when publishable key is empty', () {
      expect(
        () => SupabaseConfig.validate(
          url: 'https://example.supabase.co',
          publishableKey: '',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects sb_secret_ keys', () {
      expect(
        () => SupabaseConfig.validate(
          url: 'https://example.supabase.co',
          publishableKey: 'sb_secret_should_never_be_in_flutter',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects legacy service_role JWT keys', () {
      expect(
        () => SupabaseConfig.validate(
          url: 'https://example.supabase.co',
          publishableKey: _buildJwtWithRole('service_role'),
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
