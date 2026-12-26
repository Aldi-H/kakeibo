import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Hub screen listing upcoming Kakeibo Phase 5 modules and account actions.
class MoreHubScreen extends ConsumerWidget {
  const MoreHubScreen({super.key});

  static const List<_UpcomingModule> _modules = [
    _UpcomingModule(
      title: 'Credit Cards',
      description: 'Track limits, billing cycles, liabilities, and repayments.',
      icon: Icons.credit_card_rounded,
    ),
    _UpcomingModule(
      title: 'Investments',
      description: 'Manage stocks, lots, mutual funds, bonds, and valuations.',
      icon: Icons.trending_up_rounded,
    ),
    _UpcomingModule(
      title: 'Multi-Currency',
      description: 'IDR base currency with JPY, USD, SGD, and MYR FX history.',
      icon: Icons.currency_exchange_rounded,
    ),
    _UpcomingModule(
      title: 'Reports & History',
      description: 'Monthly comparisons, category trends, and 5-year archive.',
      icon: Icons.bar_chart_rounded,
    ),
    _UpcomingModule(
      title: 'Categories & Settings',
      description: 'Customize categories, optional budgeting, and preferences.',
      icon: Icons.settings_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAuthUserProvider);
    final profile = ref.watch(userProfileProvider).value;
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              KakeiboCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: context.colorScheme.primaryContainer,
                      child: Icon(
                        Icons.person_outline_rounded,
                        color: context.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.fullName ??
                                user?.fullName ??
                                'Kakeibo Account',
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (user?.email != null && user!.email.isNotEmpty)
                            Text(
                              user.email,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: authState.isLoading
                          ? null
                          : () => ref
                              .read(authControllerProvider.notifier)
                              .signOut(),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Upcoming Modules',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              for (final module in _modules) ...[
                KakeiboCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          module.icon,
                          color: context.colorScheme.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              module.title,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              module.description,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: const Text('Planned'),
                        labelStyle: context.textTheme.labelSmall,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _UpcomingModule {
  const _UpcomingModule({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}
