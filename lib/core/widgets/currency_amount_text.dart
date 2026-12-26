import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:material_ui/material_ui.dart';

/// Displays an exact [Decimal] monetary amount using tabular figures.
class CurrencyAmountText extends StatelessWidget {
  const CurrencyAmountText({
    super.key,
    required this.amount,
    required this.currencyCode,
    this.style,
    this.color,
    this.showPlusSign = false,
    this.compact = false,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final Decimal amount;
  final String currencyCode;
  final TextStyle? style;
  final Color? color;
  final bool showPlusSign;
  final bool compact;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final formatted = compact
        ? CurrencyFormatter.formatCompact(
            amount,
            currencyCode,
            showPlusSign: showPlusSign,
          )
        : CurrencyFormatter.format(
            amount,
            currencyCode,
            showPlusSign: showPlusSign,
          );

    final baseStyle = style ?? Theme.of(context).textTheme.bodyMedium;
    final resolvedStyle = tabularFigures(
      color != null ? baseStyle?.copyWith(color: color) : baseStyle,
    );

    return Text(
      formatted,
      style: resolvedStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
