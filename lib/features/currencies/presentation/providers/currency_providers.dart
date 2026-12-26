import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakeibo/core/config/supabase_config.dart';
import 'package:kakeibo/features/currencies/data/repositories/supabase_currency_repository.dart';
import 'package:kakeibo/features/currencies/domain/models/currency.dart';
import 'package:kakeibo/features/currencies/domain/repositories/currency_repository.dart';

/// Dependency provider for [CurrencyRepository].
final currencyRepositoryProvider = Provider<CurrencyRepository>((ref) {
  return SupabaseCurrencyRepository(SupabaseConfig.client);
});

/// Loads supported currencies from `public.currencies`.
final supportedCurrenciesProvider =
    FutureProvider.autoDispose<List<Currency>>((ref) {
      return ref.watch(currencyRepositoryProvider).fetchSupportedCurrencies();
    });
