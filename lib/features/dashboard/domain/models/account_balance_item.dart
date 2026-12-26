import 'package:decimal/decimal.dart';

/// Account classification matching `public.accounts.account_type`.
enum AccountType {
  bank('bank', 'Bank'),
  cash('cash', 'Cash'),
  creditCard('credit_card', 'Credit Card');

  const AccountType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static AccountType fromDbValue(String value) {
    return switch (value) {
      'bank' => AccountType.bank,
      'cash' => AccountType.cash,
      'credit_card' => AccountType.creditCard,
      _ => throw FormatException('Unknown account_type: "$value".'),
    };
  }
}

/// Read-only account balance item sourced from `public.v_account_balances`.
///
/// Sign convention:
/// - `bank` / `cash`: positive [currentBalance] represents assets.
/// - `creditCard`: positive [currentBalance] represents outstanding debt owed.
final class AccountBalanceItem {
  const AccountBalanceItem({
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

  bool get isForeignCurrency =>
      currencyCode.toUpperCase() != baseCurrency.toUpperCase();

  bool get hasMissingFxRate =>
      isForeignCurrency && estimatedBaseBalance == null;
}
