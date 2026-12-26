import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakeibo/core/config/app_provider_observer.dart';
import 'package:kakeibo/core/config/supabase_config.dart';
import 'package:kakeibo/core/router/app_router.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? configurationError;
  try {
    await SupabaseConfig.initialize();
  } on StateError catch (error) {
    configurationError = error.message;
  }

  runApp(
    ProviderScope(
      observers: const [AppProviderObserver()],
      child: KakeiboApp(
        isSupabaseConfigured: configurationError == null,
        configurationError: configurationError,
      ),
    ),
  );
}

class KakeiboApp extends StatelessWidget {
  const KakeiboApp({
    super.key,
    required this.isSupabaseConfigured,
    this.configurationError,
  });

  final bool isSupabaseConfigured;
  final String? configurationError;

  @override
  Widget build(BuildContext context) {
    if (!isSupabaseConfigured) {
      return MaterialApp(
        title: 'Kakeibo',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: _ConfigurationRequiredPage(
          configurationError: configurationError,
        ),
      );
    }

    return const _ConfiguredKakeiboApp();
  }
}

class _ConfiguredKakeiboApp extends ConsumerWidget {
  const _ConfiguredKakeiboApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Kakeibo',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}

class _ConfigurationRequiredPage extends StatelessWidget {
  const _ConfigurationRequiredPage({
    this.configurationError,
  });

  final String? configurationError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusMessage =
        configurationError ??
        'Run Kakeibo with --dart-define-from-file=.env.json to connect Supabase.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kakeibo'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 48,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Supabase configuration required',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                statusMessage,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
