import 'package:kakeibo/core/config/supabase_config.dart';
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
    KakeiboApp(
      isSupabaseConfigured: configurationError == null,
      configurationError: configurationError,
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
    return MaterialApp(
      title: 'Kakeibo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.teal),
      ),
      home: _BootstrapStatusPage(
        isSupabaseConfigured: isSupabaseConfigured,
        configurationError: configurationError,
      ),
    );
  }
}

class _BootstrapStatusPage extends StatelessWidget {
  const _BootstrapStatusPage({
    required this.isSupabaseConfigured,
    this.configurationError,
  });

  final bool isSupabaseConfigured;
  final String? configurationError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusIcon = isSupabaseConfigured
        ? Icons.cloud_done_outlined
        : Icons.warning_amber_rounded;
    final statusTitle = isSupabaseConfigured
        ? 'Supabase configured'
        : 'Supabase configuration required';
    final statusMessage =
        configurationError ??
        'Kakeibo is connected to your configured Supabase Cloud project.';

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
                statusIcon,
                size: 48,
                color: isSupabaseConfigured
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                statusTitle,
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
