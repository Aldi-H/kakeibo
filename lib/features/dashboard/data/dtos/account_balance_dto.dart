import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';

/// DTO mapping a row from `public.v_account_balances`.
final class AccountBalanceDto {
  const AccountBalanceDto({
    required this.id,
    required this.name,
    required this.accountType,
    required this.currencyCode,
    required this.baseCurrency,
    required this.openingBalance,
    required this.currentBalance,
    required this.signedNetWorthBalance,
    required this.isActive,
    this.latestExchangeRate,
    this.rateEffectiveAt,
    this.estimatedBaseBalance,
    this.estimatedBaseNetWorthBalance,
  });

  factory AccountBalanceDto.fromJson(Map<String, dynamic> json) {
    final rateEffectiveAtRaw = json['rate_effective_at'];
    return AccountBalanceDto(
      id: json['id'] as String,
      name: json['name'] as String,
      accountType: AccountType.fromDbValue(json['account_type'] as String),
      currencyCode: (json['currency_code'] as String).toUpperCase(),
      baseCurrency:
          ((json['base_currency'] as String?) ?? 'IDR').toUpperCase(),
      openingBalance: DecimalParser.parse(
        json['opening_balance'],
        fallback: Decimal.zero,
      ),
      currentBalance: DecimalParser.parse(
        json['current_balance'],
        fallback: Decimal.zero,
      ),
      signedNetWorthBalance: DecimalParser.parse(
        json['signed_net_worth_balance'],
        fallback: Decimal.zero,
      ),
      latestExchangeRate: DecimalParser.tryParse(json['latest_exchange_rate']),
      rateEffectiveAt: rateEffectiveAtRaw is String
          ? DateTime.tryParse(rateEffectiveAtRaw)
          : null,
      estimatedBaseBalance: DecimalParser.tryParse(
        json['estimated_base_balance'],
      ),
      estimatedBaseNetWorthBalance: DecimalParser.tryParse(
        json['estimated_base_net_worth_balance'],
      ),
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }

  final String id;
  final String name;
  final AccountType accountType;
  final String currencyCode;
  final String baseCurrency;
  final Decimal openingBalance;
  final Decimal currentBalance;
  final Decimal signedNetWorthBalance;
  final Decimal? latestExchangeRate;
  final DateTime? rateEffectiveAt;
  final Decimal? estimatedBaseBalance;
  final Decimal? estimatedBaseNetWorthBalance;
  final bool isActive;

  AccountBalanceItem toDomain() {
    return AccountBalanceItem(
      id: id,
      name: name,
      accountType: accountType,
      currencyCode: currencyCode,
      baseCurrency: baseCurrency,
      openingBalance: openingBalance,
      currentBalance: currentBalance,
      signedNetWorthBalance: signedNetWorthBalance,
      latestExchangeRate: latestExchangeRate,
      rateEffectiveAt: rateEffectiveAt,
      estimatedBaseBalance: estimatedBaseBalance,
      estimatedBaseNetWorthBalance: estimatedBaseNetWorthBalance,
      isActive: isActive,
    );
  }
}
