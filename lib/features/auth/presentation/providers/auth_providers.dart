import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakeibo/core/config/supabase_config.dart';
import 'package:kakeibo/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:kakeibo/features/auth/data/repositories/supabase_profile_repository.dart';
import 'package:kakeibo/features/auth/domain/models/auth_user.dart';
import 'package:kakeibo/features/auth/domain/models/user_profile.dart';
import 'package:kakeibo/features/auth/domain/repositories/auth_repository.dart';
import 'package:kakeibo/features/auth/domain/repositories/profile_repository.dart';

/// Dependency provider for [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(SupabaseConfig.client);
});

/// Dependency provider for [ProfileRepository].
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return SupabaseProfileRepository(SupabaseConfig.client);
});

/// Emits authentication state changes from the active [AuthRepository].
final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Current authenticated user snapshot.
final currentAuthUserProvider = Provider<AuthUser?>((ref) {
  final streamed = ref.watch(authStateProvider);
  if (streamed.hasValue) {
    return streamed.value;
  }
  return ref.watch(authRepositoryProvider).currentUser;
});

/// Loads the signed-in user's profile row from `public.profiles`.
final userProfileProvider = FutureProvider.autoDispose<UserProfile?>((ref) {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) {
    return null;
  }
  return ref.watch(profileRepositoryProvider).fetchCurrentProfile();
});

/// Riverpod 3 controller for sign-in, sign-up, password reset, and sign-out.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password),
    );
    state = result;
    return !result.hasError;
  }

  Future<AuthSignUpOutcome?> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    state = const AsyncLoading();
    AuthSignUpOutcome? outcome;
    final result = await AsyncValue.guard(() async {
      outcome = await ref
          .read(authRepositoryProvider)
          .signUp(email: email, password: password, fullName: fullName);
    });
    state = result;
    return result.hasError ? null : outcome;
  }

  Future<bool> sendPasswordResetEmail({required String email}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .sendPasswordResetEmail(email: email),
    );
    state = result;
    return !result.hasError;
  }

  Future<bool> signOut() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signOut(),
    );
    state = result;
    return !result.hasError;
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
