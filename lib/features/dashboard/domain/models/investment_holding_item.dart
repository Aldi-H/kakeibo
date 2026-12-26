import 'package:decimal/decimal.dart';

/// Investment instrument classification matching `public.investments.asset_type`.
enum InvestmentAssetType {
  stock('stock', 'Stocks'),
  mutualFund('mutual_fund', 'Mutual Funds'),
  bond('bond', 'Bonds'),
  other('other', 'Other');

  const InvestmentAssetType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static InvestmentAssetType fromDbValue(String value) {
    return switch (value) {
      'stock' => InvestmentAssetType.stock,
      'mutual_fund' => InvestmentAssetType.mutualFund,
      'bond' => InvestmentAssetType.bond,
      'other' => InvestmentAssetType.other,
      _ => InvestmentAssetType.other,
    };
  }
}

/// Read-only investment holding sourced from `public.v_investment_portfolio`.
final class InvestmentHoldingItem {
  const InvestmentHoldingItem({
    required this.holdingId,
    required this.investmentId,
    required this.name,
    required this.assetType,
    required this.currentValue,
    required this.currencyCode,
    required this.baseCurrency,
    required this.updatedAt,
    this.ticker,
    this.quantity,
    this.lots,
    this.latestExchangeRate,
    this.rateEffectiveAt,
    this.estimatedBaseValue,
  });

  final String holdingId;
  final String investmentId;
  final String name;
  final InvestmentAssetType assetType;
  final String? ticker;
  final Decimal? quantity;
  final Decimal? lots;
  final Decimal currentValue;
  final String currencyCode;
  final String baseCurrency;
  final Decimal? latestExchangeRate;
  final DateTime? rateEffectiveAt;
  final Decimal? estimatedBaseValue;
  final DateTime updatedAt;

  bool get isForeignCurrency =>
      currencyCode.toUpperCase() != baseCurrency.toUpperCase();

  bool get hasMissingFxRate =>
      isForeignCurrency && estimatedBaseValue == null;
}

/// Actual portfolio composition by asset type (no target allocations or goals).
final class AssetTypeAllocation {
  const AssetTypeAllocation({
    required this.assetType,
    required this.totalBaseValue,
    required this.holdingCount,
    required this.sharePercentage,
  });

  final InvestmentAssetType assetType;
  final Decimal totalBaseValue;
  final int holdingCount;
  final Decimal sharePercentage;
}
