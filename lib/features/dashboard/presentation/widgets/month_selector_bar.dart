import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:material_ui/material_ui.dart';

/// Month navigation bar allowing users to inspect historical monthly summaries.
class MonthSelectorBar extends StatelessWidget {
  const MonthSelectorBar({
    super.key,
    required this.selectedMonth,
    required this.currentMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectCurrentMonth,
  });

  final MonthPeriod selectedMonth;
  final MonthPeriod currentMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onSelectCurrentMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCurrentMonth = selectedMonth >= currentMonth;

    return KakeiboCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          IconButton(
            key: const Key('dashboard_prev_month_btn'),
            tooltip: 'Previous month',
            onPressed: onPreviousMonth,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selectedMonth.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!isCurrentMonth) ...[
                  const SizedBox(height: 2),
                  InkWell(
                    onTap: onSelectCurrentMonth,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: Text(
                        'Jump to Today',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            key: const Key('dashboard_next_month_btn'),
            tooltip: 'Next month',
            onPressed: isCurrentMonth ? null : onNextMonth,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}
