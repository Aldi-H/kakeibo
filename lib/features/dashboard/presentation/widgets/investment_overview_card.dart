import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/core/widgets/empty_state_view.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/core/widgets/section_header.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';
import 'package:material_ui/material_ui.dart';

/// Displays current investment valuations, actual asset mix, and top holdings.
///
/// Intentionally omits target allocations or investment goals per project spec.
class InvestmentOverviewCard extends StatelessWidget {
  const InvestmentOverviewCard({
    super.key,
    required this.summary,
  });

  final DashboardSummary summary;

  static const int _maxVisibleHoldings = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;
    final holdings = summary.investmentHoldings;
    final breakdown = summary.investmentAssetBreakdown;
    final visibleHoldings = holdings.take(_maxVisibleHoldings).toList();
    final remainingCount = holdings.length - visibleHoldings.length;

    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Investment Overview',
            subtitle: 'Manual portfolio valuation (${summary.baseCurrency})',
            trailing: Text(
              CurrencyFormatter.formatCompact(
                summary.totalInvestmentValue,
                summary.baseCurrency,
              ),
              style: tabularFigures(
                theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.investment,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (holdings.isEmpty)
            const EmptyStateView(
              compact: true,
              icon: Icons.trending_up_rounded,
              title: 'No holdings tracked yet',
              message:
                  'Add stocks, mutual funds, or bonds to monitor your total portfolio value.',
            )
          else ...[
            if (breakdown.isNotEmpty) ...[
              _AssetMixBar(
                breakdown: breakdown,
                palette: colors.chartPalette,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < breakdown.length; i++)
                    _AllocationChip(
                      allocation: breakdown[i],
                      color: colors.chartPalette[i % colors.chartPalette.length],
                      baseCurrency: summary.baseCurrency,
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            for (var i = 0; i < visibleHoldings.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: 0.45),
                ),
              _HoldingRow(holding: visibleHoldings[i]),
            ],
            if (remainingCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                '+$remainingCount more holding${remainingCount == 1 ? '' : 's'}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _AssetMixBar extends StatelessWidget {
  const _AssetMixBar({
    required this.breakdown,
    required this.palette,
  });

  final List<AssetTypeAllocation> breakdown;
  final List<Color> palette;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 10,
        child: Row(
          children: [
            for (var i = 0; i < breakdown.length; i++)
              Expanded(
                flex: _flexForShare(breakdown[i].sharePercentage),
                child: Container(
                  color: palette[i % palette.length],
                ),
              ),
          ],
        ),
      ),
    );
  }

  int _flexForShare(Decimal share) {
    final parsed = double.tryParse(share.toString()) ?? 0;
    final scaled = (parsed * 10).round();
    return scaled < 1 ? 1 : scaled;
  }
}

class _AllocationChip extends StatelessWidget {
  const _AllocationChip({
    required this.allocation,
    required this.color,
    required this.baseCurrency,
  });

  final AssetTypeAllocation allocation;
  final Color color;
  final String baseCurrency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            '${allocation.assetType.label} '
            '${CurrencyFormatter.formatPercent(allocation.sharePercentage)}',
            style: tabularFigures(
              theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({required this.holding});

  final InvestmentHoldingItem holding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;

    final metaParts = <String>[holding.assetType.label];
    if (holding.lots != null) {
      metaParts.add('${CurrencyFormatter.formatQuantity(holding.lots!)} lots');
    } else if (holding.quantity != null) {
      metaParts.add(
        '${CurrencyFormatter.formatQuantity(holding.quantity!)} units',
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        holding.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (holding.ticker != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: colors.investmentContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          holding.ticker!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.investment,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  metaParts.join(' · '),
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
                  holding.currentValue,
                  holding.currencyCode,
                ),
                style: tabularFigures(
                  theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (holding.isForeignCurrency) ...[
                const SizedBox(height: 2),
                if (holding.hasMissingFxRate)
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
                    '≈ ${CurrencyFormatter.format(holding.estimatedBaseValue!, holding.baseCurrency)}',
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
