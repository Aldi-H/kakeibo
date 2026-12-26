import 'package:kakeibo/core/data/base_supabase_repository.dart';
import 'package:kakeibo/features/currencies/data/dtos/currency_dto.dart';
import 'package:kakeibo/features/currencies/domain/models/currency.dart';
import 'package:kakeibo/features/currencies/domain/repositories/currency_repository.dart';

/// Supabase-backed implementation of [CurrencyRepository].
final class SupabaseCurrencyRepository extends BaseSupabaseRepository
    implements CurrencyRepository {
  const SupabaseCurrencyRepository(super.client);

  @override
  Future<List<Currency>> fetchSupportedCurrencies() {
    return guard(() async {
      final rows = await client
          .from('currencies')
          .select('code, name, symbol, decimal_places')
          .order('code', ascending: true);

      return rows
          .map(
            (row) => CurrencyDto.fromJson(
              Map<String, dynamic>.from(row),
            ).toDomain(),
          )
          .toList();
    });
  }
}
