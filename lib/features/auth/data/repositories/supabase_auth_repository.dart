import 'package:kakeibo/core/data/base_supabase_repository.dart';
import 'package:kakeibo/features/auth/domain/models/auth_user.dart';
import 'package:kakeibo/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Supabase-backed implementation of [AuthRepository].
final class SupabaseAuthRepository extends BaseSupabaseRepository
    implements AuthRepository {
  const SupabaseAuthRepository(super.client);

  @override
  AuthUser? get currentUser => _mapUser(client.auth.currentUser);

  @override
  Stream<AuthUser?> authStateChanges() {
    return client.auth.onAuthStateChange.map(
      (event) => _mapUser(event.session?.user),
    );
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) {
    return guard(() async {
      await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    });
  }

  @override
  Future<AuthSignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  }) {
    return guard(() async {
      final trimmedName = fullName?.trim() ?? '';
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: trimmedName.isNotEmpty ? {'full_name': trimmedName} : null,
      );
      return response.session != null
          ? AuthSignUpOutcome.signedIn
          : AuthSignUpOutcome.emailConfirmationRequired;
    });
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) {
    return guard(() async {
      await client.auth.resetPasswordForEmail(email.trim());
    });
  }

  @override
  Future<void> signOut() {
    return guard(() async {
      await client.auth.signOut();
    });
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
