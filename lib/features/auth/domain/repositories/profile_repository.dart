import 'package:kakeibo/features/auth/domain/models/user_profile.dart';

/// Repository contract for reading and updating the signed-in user's profile.
abstract interface class ProfileRepository {
  Future<UserProfile?> fetchCurrentProfile();

  Future<UserProfile> updateProfile({
    String? fullName,
    String? baseCurrency,
  });
}
