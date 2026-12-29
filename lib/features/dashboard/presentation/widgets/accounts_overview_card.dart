import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/core/widgets/empty_state_view.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/core/widgets/section_header.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/credit_card_overview.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Displays bank/cash account balances and credit card liability summaries.
class AccountsOverviewCard extends StatelessWidget {
  const AccountsOverviewCard({
    super.key,
    required this.summary,
    this.onViewAll,
  });

  final DashboardSummary summary;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAnyAccounts =
        summary.bankAndCashAccounts.isNotEmpty || summary.creditCards.isNotEmpty;

    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Accounts & Credit Cards',
            subtitle: 'Active balances & credit utilization',
            trailing: onViewAll == null
                ? null
                : TextButton(
                    onPressed: onViewAll,
                    child: const Text('View all'),
                  ),
          ),
          const SizedBox(height: 12),
          if (!hasAnyAccounts)
            const EmptyStateView(
              compact: true,
              icon: Icons.account_balance_outlined,
              title: 'No accounts yet',
              message:
                  'Add your bank, cash, or credit card accounts to monitor live balances.',
            )
          else ...[
            if (summary.bankAndCashAccounts.isNotEmpty) ...[
              Text(
                'Bank & Cash',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < summary.bankAndCashAccounts.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.45),
                  ),
                _AccountRow(account: summary.bankAndCashAccounts[i]),
              ],
            ],
            if (summary.creditCards.isNotEmpty) ...[
              if (summary.bankAndCashAccounts.isNotEmpty)
                const SizedBox(height: 16),
              Text(
                'Credit Cards',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < summary.creditCards.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _CreditCardRow(card: summary.creditCards[i]),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account});

  final AccountBalanceItem account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;
    final icon = account.accountType == AccountType.bank
        ? Icons.account_balance_rounded
        : Icons.payments_outlined;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${account.accountType.label} · ${account.currencyCode}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(
                  account.currentBalance,
                  account.currencyCode,
                ),
                style: tabularFigures(
                  theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (account.isForeignCurrency) ...[
                const SizedBox(height: 2),
                if (account.hasMissingFxRate)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: colors.warningContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'FX rate needed',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.warning,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  )
                else
                  Text(
                    '≈ ${CurrencyFormatter.format(account.estimatedBaseBalance!, account.baseCurrency)}',
                    style: tabularFigures(
                      theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CreditCardRow extends StatelessWidget {
  const _CreditCardRow({required this.card});

  final CreditCardOverview card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;

    final utilDouble =
        (double.tryParse(card.utilizationPercentage.toString()) ?? 0.0) / 100.0;
    final progressValue = utilDouble.clamp(0.0, 1.0);
    final seventy = Decimal.fromInt(70);
    final ninety = Decimal.fromInt(90);

    final Color barColor;
    if (card.utilizationPercentage >= ninety) {
      barColor = colors.expense;
    } else if (card.utilizationPercentage >= seventy) {
      barColor = colors.warning;
    } else {
      barColor = theme.colorScheme.primary;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.credit_card_rounded,
                size: 18,
                color: colors.liability,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  card.cardName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (card.dueDay != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.liabilityContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Due day ${card.dueDay}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.liability,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Outstanding',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                CurrencyFormatter.format(
                  card.currentOutstandingBalance,
                  card.currencyCode,
                ),
                style: tabularFigures(
                  theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: card.currentOutstandingBalance > Decimal.zero
                        ? colors.liability
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 6,
              backgroundColor: theme.colorScheme.outlineVariant
                  .withValues(alpha: 0.35),
              color: barColor,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Available: ${CurrencyFormatter.format(card.availableCredit, card.currencyCode)} '
                  'of ${CurrencyFormatter.format(card.creditLimit, card.currencyCode)}',
                  style: tabularFigures(
                    theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                CurrencyFormatter.formatPercent(
                  card.utilizationPercentage,
                ),
                style: tabularFigures(
                  theme.textTheme.labelSmall?.copyWith(
                    color: barColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
