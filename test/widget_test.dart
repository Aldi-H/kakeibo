import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/main.dart';

void main() {
  testWidgets('Shows configured status when Supabase is initialized', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const KakeiboApp(isSupabaseConfigured: true),
    );

    expect(find.text('Kakeibo'), findsOneWidget);
    expect(find.text('Supabase configured'), findsOneWidget);
  });

  testWidgets('Shows error message when Supabase configuration is missing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const KakeiboApp(
        isSupabaseConfigured: false,
        configurationError: 'Missing SUPABASE_URL.',
      ),
    );

    expect(find.text('Supabase configuration required'), findsOneWidget);
    expect(find.text('Missing SUPABASE_URL.'), findsOneWidget);
  });
}
