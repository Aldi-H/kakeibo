import 'package:kakeibo/features/currencies/domain/models/currency.dart';

/// Read-only repository contract for Kakeibo supported currencies.
abstract interface class CurrencyRepository {
  Future<List<Currency>> fetchSupportedCurrencies();
}
