import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Environment-driven Supabase configuration for Kakeibo.
///
/// Provide values via `--dart-define-from-file=.env.json`:
/// ```json
/// {
///   "SUPABASE_URL": "https://<project-ref>.supabase.co",
///   "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
/// }
/// ```
///
/// Never pass a `service_role` or `sb_secret_` key to a Flutter client.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Validates the supplied Supabase URL and publishable key.
  ///
  /// Throws a [StateError] if either value is missing, malformed, or appears
  /// to be a privileged secret / `service_role` key.
  static void validate({
    required String url,
    required String publishableKey,
  }) {
    final trimmedUrl = url.trim();
    final trimmedKey = publishableKey.trim();

    if (trimmedUrl.isEmpty) {
      throw StateError(
        'Missing SUPABASE_URL. Run with --dart-define-from-file=.env.json.',
      );
    }

    final uri = Uri.tryParse(trimmedUrl);
    final isLocalHttp =
        uri != null &&
        uri.scheme == 'http' &&
        (uri.host == 'localhost' || uri.host == '127.0.0.1');
    final isValidHttps =
        uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;

    if (!isValidHttps && !isLocalHttp) {
      throw StateError(
        'Invalid SUPABASE_URL "$trimmedUrl". Expected an https:// URL '
        '(or http://localhost / http://127.0.0.1 for local development).',
      );
    }

    if (trimmedKey.isEmpty) {
      throw StateError(
        'Missing SUPABASE_PUBLISHABLE_KEY. '
        'Run with --dart-define-from-file=.env.json.',
      );
    }

    if (trimmedKey.startsWith('sb_secret_')) {
      throw StateError(
        'Refusing to initialize Flutter with a secret key (sb_secret_*). '
        'Use the publishable key (sb_publishable_*) instead.',
      );
    }

    if (_isServiceRoleJwt(trimmedKey)) {
      throw StateError(
        'Refusing to initialize Flutter with a service_role JWT. '
        'Use the publishable key (sb_publishable_*) instead.',
      );
    }
  }

  /// Validates environment values and initializes the global [Supabase] client.
  static Future<Supabase> initialize({
    String? url,
    String? publishableKey,
  }) async {
    final resolvedUrl = (url ?? SupabaseConfig.url).trim();
    final resolvedKey = (publishableKey ?? SupabaseConfig.publishableKey)
        .trim();

    validate(url: resolvedUrl, publishableKey: resolvedKey);

    return Supabase.initialize(
      url: resolvedUrl,
      publishableKey: resolvedKey,
    );
  }

  /// Convenience accessor for the initialized [SupabaseClient].
  static SupabaseClient get client => Supabase.instance.client;

  static bool _isServiceRoleJwt(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      return false;
    }

    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(decoded);
      if (payload is Map<String, dynamic>) {
        return payload['role'] == 'service_role';
      }
    } on FormatException {
      return false;
    }

    return false;
  }
}
