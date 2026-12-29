import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';

/// DTO mapping a row from `public.v_investment_portfolio`.
final class InvestmentHoldingDto {
  const InvestmentHoldingDto({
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

  factory InvestmentHoldingDto.fromJson(Map<String, dynamic> json) {
    final rawTicker = json['ticker'];
    final rateEffectiveAtRaw = json['rate_effective_at'];
    final updatedAtRaw = json['updated_at'];

    return InvestmentHoldingDto(
      holdingId: json['holding_id'] as String,
      investmentId: json['investment_id'] as String,
      name: json['name'] as String,
      assetType: InvestmentAssetType.fromDbValue(json['asset_type'] as String),
      ticker: rawTicker is String && rawTicker.trim().isNotEmpty
          ? rawTicker.trim()
          : null,
      quantity: DecimalParser.tryParse(json['quantity']),
      lots: DecimalParser.tryParse(json['lots']),
      currentValue: DecimalParser.parse(
        json['current_value'],
        fallback: Decimal.zero,
      ),
      currencyCode: (json['currency_code'] as String).toUpperCase(),
      baseCurrency:
          ((json['base_currency'] as String?) ?? 'IDR').toUpperCase(),
      latestExchangeRate: DecimalParser.tryParse(json['latest_exchange_rate']),
      rateEffectiveAt: rateEffectiveAtRaw is String
          ? DateTime.tryParse(rateEffectiveAtRaw)
          : null,
      estimatedBaseValue: DecimalParser.tryParse(json['estimated_base_value']),
      updatedAt: updatedAtRaw is String
          ? DateTime.parse(updatedAtRaw)
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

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

  InvestmentHoldingItem toDomain() {
    return InvestmentHoldingItem(
      holdingId: holdingId,
      investmentId: investmentId,
      name: name,
      assetType: assetType,
      ticker: ticker,
      quantity: quantity,
      lots: lots,
      currentValue: currentValue,
      currencyCode: currencyCode,
      baseCurrency: baseCurrency,
      latestExchangeRate: latestExchangeRate,
      rateEffectiveAt: rateEffectiveAt,
      estimatedBaseValue: estimatedBaseValue,
      updatedAt: updatedAt,
    );
  }
}
