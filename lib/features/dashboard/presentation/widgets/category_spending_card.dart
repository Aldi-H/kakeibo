import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/core/widgets/empty_state_view.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/core/widgets/section_header.dart';
import 'package:kakeibo/features/dashboard/domain/models/category_spending_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Displays monthly expense breakdown by category with a donut chart.
class CategorySpendingCard extends StatelessWidget {
  const CategorySpendingCard({
    super.key,
    required this.summary,
  });

  final DashboardSummary summary;

  static const int _maxSlices = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;
    final items = summary.categorySpending;
    final total = summary.totalCategorySpending;

    final chartSegments = _buildChartSegments(
      items: items,
      total: total,
      palette: colors.chartPalette,
      otherColor: theme.colorScheme.outlineVariant,
    );

    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Spending by Category',
            subtitle: summary.selectedMonth.label,
            trailing: Text(
              CurrencyFormatter.formatCompact(total, summary.baseCurrency),
              style: tabularFigures(
                theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty || total <= Decimal.zero)
            const EmptyStateView(
              compact: true,
              icon: Icons.donut_large_rounded,
              title: 'No spending recorded',
              message:
                  'Expenses recorded in this month will appear grouped by category.',
            )
          else ...[
            Center(
              child: SizedBox(
                width: 168,
                height: 168,
                child: CustomPaint(
                  painter: _CategoryDonutPainter(
                    segments: chartSegments,
                    trackColor: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.6),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total Spent',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              CurrencyFormatter.formatCompact(
                                total,
                                summary.baseCurrency,
                              ),
                              style: tabularFigures(
                                theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < chartSegments.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: 0.4),
                ),
              _CategoryRow(
                segment: chartSegments[i],
                baseCurrency: summary.baseCurrency,
              ),
            ],
          ],
        ],
      ),
    );
  }

  List<_DonutSegment> _buildChartSegments({
    required List<CategorySpendingItem> items,
    required Decimal total,
    required List<Color> palette,
    required Color otherColor,
  }) {
    if (items.isEmpty || total <= Decimal.zero) {
      return const [];
    }

    final topItems = items.take(_maxSlices).toList();
    final segments = <_DonutSegment>[];

    for (var i = 0; i < topItems.length; i++) {
      final item = topItems[i];
      segments.add(
        _DonutSegment(
          label: item.categoryName,
          transactionCount: item.transactionCount,
          amount: item.totalSpent,
          sharePercentage: item.sharePercentage,
          color: palette[i % palette.length],
        ),
      );
    }

    if (items.length > _maxSlices) {
      var otherAmount = Decimal.zero;
      var otherCount = 0;
      for (var i = _maxSlices; i < items.length; i++) {
        otherAmount += items[i].totalSpent;
        otherCount += items[i].transactionCount;
      }
      if (otherAmount > Decimal.zero) {
        segments.add(
          _DonutSegment(
            label: 'Other (${items.length - _maxSlices})',
            transactionCount: otherCount,
            amount: otherAmount,
            sharePercentage:
                DecimalParser.percentage(
                  numerator: otherAmount,
                  denominator: total,
                ) ??
                Decimal.zero,
            color: otherColor,
          ),
        );
      }
    }

    return segments;
  }
}

final class _DonutSegment {
  const _DonutSegment({
    required this.label,
    required this.transactionCount,
    required this.amount,
    required this.sharePercentage,
    required this.color,
  });

  final String label;
  final int transactionCount;
  final Decimal amount;
  final Decimal sharePercentage;
  final Color color;
}

class _CategoryDonutPainter extends CustomPainter {
  const _CategoryDonutPainter({
    required this.segments,
    required this.trackColor,
  });

  final List<_DonutSegment> segments;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 22.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) {
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    var totalAmount = Decimal.zero;
    for (final segment in segments) {
      if (segment.amount > Decimal.zero) {
        totalAmount += segment.amount;
      }
    }
    if (totalAmount <= Decimal.zero) {
      return;
    }

    var startAngle = -math.pi / 2;
    final gap = segments.length > 1 ? 0.03 : 0.0;

    for (final segment in segments) {
      if (segment.amount <= Decimal.zero) {
        continue;
      }
      final fraction =
          double.tryParse(
            (segment.amount / totalAmount)
                .toDecimal(scaleOnInfinitePrecision: 6)
                .toString(),
          ) ??
          0.0;
      final rawSweep = fraction * math.pi * 2;
      final sweep = math.max(0.0, rawSweep - gap);
      if (sweep <= 0) {
        continue;
      }

      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, startAngle + gap / 2, sweep, false, paint);
      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryDonutPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.trackColor != trackColor;
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.segment,
    required this.baseCurrency,
  });

  final _DonutSegment segment;
  final String baseCurrency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: segment.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  segment.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${segment.transactionCount} tx',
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
                CurrencyFormatter.format(segment.amount, baseCurrency),
                style: tabularFigures(
                  theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                CurrencyFormatter.formatPercent(segment.sharePercentage),
                style: tabularFigures(
                  theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
