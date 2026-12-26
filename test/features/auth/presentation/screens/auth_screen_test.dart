import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/features/auth/domain/models/auth_user.dart';
import 'package:kakeibo/features/auth/domain/repositories/auth_repository.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:kakeibo/features/auth/presentation/screens/auth_screen.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingAuthRepository implements AuthRepository {
  final _controller = StreamController<AuthUser?>.broadcast();

  String? lastSignInEmail;
  String? lastResetEmail;
  Object? signInError;

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (signInError != null) {
      throw signInError!;
    }
    lastSignInEmail = email;
  }

  @override
  Future<AuthSignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    return AuthSignUpOutcome.emailConfirmationRequired;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    lastResetEmail = email;
  }

  @override
  Future<void> signOut() async {}

  Future<void> dispose() => _controller.close();
}

Widget _wrap(AuthRepository repo) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: const AuthScreen(),
    ),
  );
}

void main() {
  testWidgets('validates empty sign-in form fields', (
    WidgetTester tester,
  ) async {
    final repo = _RecordingAuthRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_wrap(repo));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
  });

  testWidgets('toggles to Create Account and validates mismatched passwords', (
    WidgetTester tester,
  ) async {
    final repo = _RecordingAuthRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_wrap(repo));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Full Name (optional)'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'aldi@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'secret2',
    );
    final submitButton = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('submits valid credentials and surfaces auth error banner', (
    WidgetTester tester,
  ) async {
    final repo = _RecordingAuthRepository()
      ..signInError = const AppAuthException(
        'Invalid email or password. Please try again.',
      );
    addTearDown(repo.dispose);

    await tester.pumpWidget(_wrap(repo));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'aldi@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(
      find.text('Invalid email or password. Please try again.'),
      findsOneWidget,
    );

    repo.signInError = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(repo.lastSignInEmail, 'aldi@example.com');
  });

  testWidgets('opens forgot password dialog and sends reset email', (
    WidgetTester tester,
  ) async {
    final repo = _RecordingAuthRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_wrap(repo));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'reset@example.com',
    );
    await tester.tap(find.text('Send link'));
    await tester.pumpAndSettle();

    expect(repo.lastResetEmail, 'reset@example.com');
    expect(
      find.textContaining('Password reset email sent to reset@example.com'),
      findsOneWidget,
    );
  });
}
