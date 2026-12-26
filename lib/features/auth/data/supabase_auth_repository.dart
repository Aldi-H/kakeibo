import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:kakeibo/features/auth/domain/models/auth_user.dart';
import 'package:kakeibo/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Supabase-backed implementation of [AuthRepository].
final class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  AuthUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<AuthUser?> authStateChanges() {
    return _client.auth.onAuthStateChange.map(
      (event) => _mapUser(event.session?.user),
    );
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } catch (error) {
      throw mapSupabaseError(error);
    }
  }

  @override
  Future<AuthSignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final trimmedName = fullName?.trim() ?? '';
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: trimmedName.isNotEmpty ? {'full_name': trimmedName} : null,
      );
      return response.session != null
          ? AuthSignUpOutcome.signedIn
          : AuthSignUpOutcome.emailConfirmationRequired;
    } catch (error) {
      throw mapSupabaseError(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      throw mapSupabaseError(error);
    }
  }

  AuthUser? _mapUser(sb.User? user) {
    if (user == null) {
      return null;
    }
    final metadataName = user.userMetadata?['full_name'];
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName: metadataName is String && metadataName.trim().isNotEmpty
          ? metadataName.trim()
          : null,
    );
  }
}
