import 'package:decimal/decimal.dart';

/// Credit card overview sourced from `public.v_credit_card_summaries`.
///
/// Follows the positive-debt convention: [currentOutstandingBalance] >= 0
/// is the liability owed and [availableCredit] = `creditLimit - currentOutstandingBalance`.
final class CreditCardOverview {
  const CreditCardOverview({
    required this.creditCardId,
    required this.accountId,
    required this.cardName,
    required this.currencyCode,
    required this.creditLimit,
    required this.initialOutstandingBalance,
    required this.currentOutstandingBalance,
    required this.availableCredit,
    required this.utilizationPercentage,
    required this.isActive,
    this.billingDay,
    this.dueDay,
  });

  final String creditCardId;
  final String accountId;
  final String cardName;
  final String currencyCode;
  final Decimal creditLimit;
  final Decimal initialOutstandingBalance;
  final Decimal currentOutstandingBalance;
  final Decimal availableCredit;
  final Decimal utilizationPercentage;
  final int? billingDay;
  final int? dueDay;
  final bool isActive;
}
