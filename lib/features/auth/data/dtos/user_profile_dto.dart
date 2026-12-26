import 'package:kakeibo/features/auth/domain/models/user_profile.dart';

/// DTO mapping a row from `public.profiles`.
final class UserProfileDto {
  const UserProfileDto({
    required this.id,
    this.fullName,
    required this.baseCurrency,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    final rawName = json['full_name'];
    final rawCurrency = json['base_currency'];
    final rawCreatedAt = json['created_at'];
    final rawUpdatedAt = json['updated_at'];

    return UserProfileDto(
      id: json['id'] as String,
      fullName: rawName is String && rawName.trim().isNotEmpty
          ? rawName.trim()
          : null,
      baseCurrency: rawCurrency is String && rawCurrency.trim().isNotEmpty
          ? rawCurrency.trim().toUpperCase()
          : 'IDR',
      createdAt: rawCreatedAt is String
          ? DateTime.parse(rawCreatedAt)
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: rawUpdatedAt is String
          ? DateTime.parse(rawUpdatedAt)
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  final String id;
  final String? fullName;
  final String baseCurrency;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile toDomain() {
    return UserProfile(
      id: id,
      fullName: fullName,
      baseCurrency: baseCurrency,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
