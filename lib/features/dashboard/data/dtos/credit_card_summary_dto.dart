import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/features/dashboard/domain/models/credit_card_overview.dart';

/// DTO mapping a row from `public.v_credit_card_summaries`.
final class CreditCardSummaryDto {
  const CreditCardSummaryDto({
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

  factory CreditCardSummaryDto.fromJson(Map<String, dynamic> json) {
    return CreditCardSummaryDto(
      creditCardId: json['credit_card_id'] as String,
      accountId: json['account_id'] as String,
      cardName: json['card_name'] as String,
      currencyCode: (json['currency_code'] as String).toUpperCase(),
      creditLimit: DecimalParser.parse(
        json['credit_limit'],
        fallback: Decimal.zero,
      ),
      initialOutstandingBalance: DecimalParser.parse(
        json['initial_outstanding_balance'],
        fallback: Decimal.zero,
      ),
      currentOutstandingBalance: DecimalParser.parse(
        json['current_outstanding_balance'],
        fallback: Decimal.zero,
      ),
      availableCredit: DecimalParser.parse(
        json['available_credit'],
        fallback: Decimal.zero,
      ),
      utilizationPercentage: DecimalParser.parse(
        json['utilization_percentage'],
        fallback: Decimal.zero,
      ),
      billingDay: (json['billing_day'] as num?)?.toInt(),
      dueDay: (json['due_day'] as num?)?.toInt(),
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }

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

  CreditCardOverview toDomain() {
    return CreditCardOverview(
      creditCardId: creditCardId,
      accountId: accountId,
      cardName: cardName,
      currencyCode: currencyCode,
      creditLimit: creditLimit,
      initialOutstandingBalance: initialOutstandingBalance,
      currentOutstandingBalance: currentOutstandingBalance,
      availableCredit: availableCredit,
      utilizationPercentage: utilizationPercentage,
      billingDay: billingDay,
      dueDay: dueDay,
      isActive: isActive,
    );
  }
}
