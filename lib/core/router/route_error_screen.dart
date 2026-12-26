import 'package:go_router/go_router.dart';
import 'package:kakeibo/core/constants/app_routes.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:material_ui/material_ui.dart';

/// Fallback screen displayed by [GoRouter.errorBuilder] for unknown routes.
class RouteErrorScreen extends StatelessWidget {
  const RouteErrorScreen({
    super.key,
    this.error,
  });

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.explore_off_outlined,
                size: 48,
                color: context.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'We could not find that screen.',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.dashboard),
                icon: const Icon(Icons.home_rounded),
                label: const Text('Return Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
