import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

const double _wideFourCardBreakpoint = 900.0;
const double _mediumTwoPeekBreakpoint = 560.0;
const double _heroCardHeight = 184.0;

/// Displays **Total Financial Balance**, **Cash & Bank**, **Investments**, and
/// **Credit Cards** as a horizontally scrollable hero carousel on compact/medium
/// viewports, or as a 4-card row on wide viewports.
class NetWorthHeroCard extends StatelessWidget {
  const NetWorthHeroCard({
    super.key,
    required this.summary,
  });

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cards = _buildCards(isDark: isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= _wideFourCardBreakpoint) {
              return SizedBox(
                height: _heroCardHeight,
                child: Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: cards[i]),
                    ],
                  ],
                ),
              );
            }

            final viewportFraction =
                constraints.maxWidth >= _mediumTwoPeekBreakpoint ? 0.52 : 0.88;
            return _HeroBalanceCarousel(
              cards: cards,
              viewportFraction: viewportFraction,
            );
          },
        ),
        if (summary.hasUnconvertedBalances) ...[
          const SizedBox(height: 12),
          _MissingFxBanner(summary: summary),
        ],
      ],
    );
  }

  List<Widget> _buildCards({required bool isDark}) {
    final baseCurrency = summary.baseCurrency;
    final totalAccounts =
        summary.bankAndCashAccounts.length + summary.creditCards.length;
    final liquidCount = summary.bankAndCashAccounts.length;
    final holdingCount = summary.investmentHoldings.length;
    final cardCount = summary.creditCards.length;

    final investmentSubtitle = summary.investmentAssetBreakdown.isNotEmpty
        ? summary.investmentAssetBreakdown
            .take(2)
            .map(
              (item) =>
                  '${item.assetType.label} '
                  '${CurrencyFormatter.formatPercent(item.sharePercentage)}',
            )
            .join(' · ')
        : 'Stocks, mutual funds & bonds';

    final liabilityDisplay = summary.totalCreditCardLiabilities > Decimal.zero
        ? CurrencyFormatter.format(
            -summary.totalCreditCardLiabilities,
            baseCurrency,
          )
        : CurrencyFormatter.format(Decimal.zero, baseCurrency);

    final allCardsInBaseCurrency =
        summary.creditCards.isNotEmpty &&
        summary.creditCards.every(
          (card) => card.currencyCode.toUpperCase() == baseCurrency.toUpperCase(),
        );
    final creditSubtitle = allCardsInBaseCurrency
        ? 'Available credit: ${CurrencyFormatter.format(
            summary.creditCards.fold<Decimal>(
              Decimal.zero,
              (acc, card) => acc + card.availableCredit,
            ),
            baseCurrency,
          )}'
        : 'Outstanding credit card liability';

    return [
      _HeroBalanceCard(
        key: const Key('hero_card_total'),
        label: 'Total Financial Balance',
        amount: CurrencyFormatter.format(summary.totalNetWorth, baseCurrency),
        subtitle: 'Cash & Bank + Investments − Credit Cards',
        footerLabel: 'Net Worth',
        footerMeta:
            '$totalAccounts account${totalAccounts == 1 ? '' : 's'} · '
            '$holdingCount holding${holdingCount == 1 ? '' : 's'}',
        currencyCode: baseCurrency,
        icon: Icons.account_balance_wallet_rounded,
        gradientColors: isDark
            ? const [Color(0xFF0F4C46), Color(0xFF0B2F2C)]
            : const [Color(0xFF0F766E), Color(0xFF115E59)],
        shadowColor: isDark ? null : const Color(0xFF0F766E),
      ),
      _HeroBalanceCard(
        key: const Key('hero_card_cash_bank'),
        label: 'Cash & Bank',
        amount: CurrencyFormatter.format(
          summary.totalLiquidAssets,
          baseCurrency,
        ),
        subtitle:
            'Bank ${CurrencyFormatter.formatCompact(summary.totalBankAssets, baseCurrency)} · '
            'Cash ${CurrencyFormatter.formatCompact(summary.totalCashAssets, baseCurrency)}',
        footerLabel: '$liquidCount active account${liquidCount == 1 ? '' : 's'}',
        currencyCode: baseCurrency,
        icon: Icons.account_balance_rounded,
        gradientColors: isDark
            ? const [Color(0xFF065F46), Color(0xFF043A2C)]
            : const [Color(0xFF047857), Color(0xFF065F46)],
        shadowColor: isDark ? null : const Color(0xFF047857),
      ),
      _HeroBalanceCard(
        key: const Key('hero_card_investments'),
        label: 'Investments',
        amount: CurrencyFormatter.format(
          summary.totalInvestmentValue,
          baseCurrency,
        ),
        subtitle: investmentSubtitle,
        footerLabel:
            '$holdingCount holding${holdingCount == 1 ? '' : 's'} tracked',
        currencyCode: baseCurrency,
        icon: Icons.trending_up_rounded,
        gradientColors: isDark
            ? const [Color(0xFF1E3A8A), Color(0xFF172554)]
            : const [Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
        shadowColor: isDark ? null : const Color(0xFF1D4ED8),
      ),
      _HeroBalanceCard(
        key: const Key('hero_card_credit_cards'),
        label: 'Credit Cards',
        amount: liabilityDisplay,
        amountTint: summary.totalCreditCardLiabilities > Decimal.zero
            ? const Color(0xFFFDE68A)
            : Colors.white,
        subtitle: creditSubtitle,
        footerLabel: '$cardCount active card${cardCount == 1 ? '' : 's'}',
        currencyCode: baseCurrency,
        icon: Icons.credit_card_rounded,
        gradientColors: isDark
            ? const [Color(0xFF78350F), Color(0xFF451A03)]
            : const [Color(0xFFB45309), Color(0xFF92400E)],
        shadowColor: isDark ? null : const Color(0xFFB45309),
      ),
    ];
  }
}

class _HeroBalanceCarousel extends StatefulWidget {
  const _HeroBalanceCarousel({
    required this.cards,
    required this.viewportFraction,
  });

  final List<Widget> cards;
  final double viewportFraction;

  @override
  State<_HeroBalanceCarousel> createState() => _HeroBalanceCarouselState();
}

class _HeroBalanceCarouselState extends State<_HeroBalanceCarousel> {
  late PageController _controller;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: widget.viewportFraction);
  }

  @override
  void didUpdateWidget(covariant _HeroBalanceCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewportFraction != widget.viewportFraction) {
      final currentPage = _activeIndex.clamp(0, widget.cards.length - 1);
      _controller.dispose();
      _controller = PageController(
        initialPage: currentPage,
        viewportFraction: widget.viewportFraction,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _jumpToPage(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(
          height: _heroCardHeight,
          child: PageView.builder(
            key: const Key('dashboard_hero_page_view'),
            controller: _controller,
            padEnds: false,
            scrollDirection: Axis.horizontal,
            itemCount: widget.cards.length,
            onPageChanged: (index) {
              if (_activeIndex != index) {
                setState(() => _activeIndex = index);
              }
            },
            itemBuilder: (context, index) {
              final isLast = index == widget.cards.length - 1;
              return Padding(
                padding: EdgeInsets.only(right: isLast ? 0 : 12),
                child: widget.cards[index],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.cards.length; i++)
              GestureDetector(
                key: Key('hero_page_dot_$i'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _jumpToPage(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    width: i == _activeIndex ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == _activeIndex
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeroBalanceCard extends StatelessWidget {
  const _HeroBalanceCard({
    super.key,
    required this.label,
    required this.amount,
    required this.subtitle,
    required this.footerLabel,
    required this.currencyCode,
    required this.icon,
    required this.gradientColors,
    this.footerMeta,
    this.amountTint = Colors.white,
    this.shadowColor,
  });

  final String label;
  final String amount;
  final String subtitle;
  final String footerLabel;
  final String? footerMeta;
  final String currencyCode;
  final IconData icon;
  final List<Color> gradientColors;
  final Color amountTint;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: shadowColor == null
            ? null
            : [
                BoxShadow(
                  color: shadowColor!.withValues(alpha: 0.20),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currencyCode,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  amount,
                  style: tabularFigures(
                    theme.textTheme.headlineMedium?.copyWith(
                      color: amountTint,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    footerLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (footerMeta != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    footerMeta!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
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

class _MissingFxBanner extends StatelessWidget {
  const _MissingFxBanner({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF451A03)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: isDark ? const Color(0xFFFDE68A) : const Color(0xFFB45309),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Excludes ${summary.unconvertedAccountCount + summary.unconvertedHoldingCount} '
              'foreign balance(s) missing FX rates: '
              '${(summary.unconvertedCurrencies.toList()..sort()).join(', ')}.',
              style: theme.textTheme.bodySmall?.copyWith(
                color:
                    isDark ? const Color(0xFFFEF3C7) : const Color(0xFF92400E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
