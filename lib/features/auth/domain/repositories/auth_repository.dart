import 'package:kakeibo/features/auth/domain/models/auth_user.dart';

/// Abstraction for user authentication and session state.
abstract interface class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> authStateChanges();

  Future<void> signIn({
    required String email,
    required String password,
  });

  Future<AuthSignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  });

  Future<void> sendPasswordResetEmail({
    required String email,
  });

  Future<void> signOut();
}
