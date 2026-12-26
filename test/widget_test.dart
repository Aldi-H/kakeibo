import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/auth/domain/models/auth_user.dart';
import 'package:kakeibo/features/auth/domain/repositories/auth_repository.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:kakeibo/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:kakeibo/main.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._user);

  final AuthUser? _user;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {}

  @override
  Future<AuthSignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    return AuthSignUpOutcome.signedIn;
  }

  @override
  Future<void> signOut() async {}

  Future<void> dispose() => _controller.close();
}

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardRawData> fetchDashboardData({
    required MonthPeriod month,
  }) async {
    return const DashboardRawData(
      userFullName: 'Aldi',
      baseCurrency: 'IDR',
      accounts: [],
      creditCards: [],
      monthlyCashflows: [],
      categorySpending: [],
      investmentHoldings: [],
      budgetProgress: [],
    );
  }
}

void main() {
  testWidgets('Shows error message when Supabase configuration is missing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: KakeiboApp(
          isSupabaseConfigured: false,
          configurationError: 'Missing SUPABASE_URL.',
        ),
      ),
    );

    expect(find.text('Supabase configuration required'), findsOneWidget);
    expect(find.text('Missing SUPABASE_URL.'), findsOneWidget);
  });

  testWidgets('Redirects unauthenticated users to Sign In screen', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepository(null);
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const KakeiboApp(isSupabaseConfigured: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kakeibo'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
  });

  testWidgets('Routes authenticated users directly to Dashboard screen', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepository(
      const AuthUser(id: 'u1', email: 'aldi@example.com', fullName: 'Aldi'),
    );
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
          dashboardRepositoryProvider.overrideWithValue(
            _FakeDashboardRepository(),
          ),
          dashboardCurrentMonthProvider.overrideWithValue(
            const MonthPeriod(2026, 12),
          ),
        ],
        child: const KakeiboApp(isSupabaseConfigured: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total Financial Balance'), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
  });
}
