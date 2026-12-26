import 'package:kakeibo/core/data/base_supabase_repository.dart';
import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:kakeibo/features/auth/data/dtos/user_profile_dto.dart';
import 'package:kakeibo/features/auth/domain/models/user_profile.dart';
import 'package:kakeibo/features/auth/domain/repositories/profile_repository.dart';

/// Supabase-backed implementation of [ProfileRepository] reading and updating
/// `public.profiles` under PostgreSQL RLS.
final class SupabaseProfileRepository extends BaseSupabaseRepository
    implements ProfileRepository {
  const SupabaseProfileRepository(super.client);

  @override
  Future<UserProfile?> fetchCurrentProfile() {
    return guard(() async {
      final userId = client.auth.currentUser?.id;
      if (userId == null) {
        return null;
      }

      final row = await client
          .from('profiles')
          .select('id, full_name, base_currency, created_at, updated_at')
          .eq('id', userId)
          .maybeSingle();

      if (row == null) {
        return null;
      }
      return UserProfileDto.fromJson(Map<String, dynamic>.from(row)).toDomain();
    });
  }

  @override
  Future<UserProfile> updateProfile({
    String? fullName,
    String? baseCurrency,
  }) {
    return guard(() async {
      final userId = client.auth.currentUser?.id;
      if (userId == null) {
        throw const AppAuthException(
          'Your session has expired. Please sign in again.',
        );
      }

      final payload = <String, Object?>{};
      if (fullName != null) {
        final trimmed = fullName.trim();
        payload['full_name'] = trimmed.isEmpty ? null : trimmed;
      }
      if (baseCurrency != null) {
        payload['base_currency'] = baseCurrency.trim().toUpperCase();
      }

      final row = await client
          .from('profiles')
          .update(payload)
          .eq('id', userId)
          .select('id, full_name, base_currency, created_at, updated_at')
          .single();

      return UserProfileDto.fromJson(Map<String, dynamic>.from(row)).toDomain();
    });
  }
}
