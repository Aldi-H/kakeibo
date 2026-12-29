/// DTO for `public.profiles` summary columns used by the dashboard.
final class UserProfileDto {
  const UserProfileDto({
    this.fullName,
    required this.baseCurrency,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    final rawName = json['full_name'];
    final rawCurrency = json['base_currency'];
    return UserProfileDto(
      fullName: rawName is String && rawName.trim().isNotEmpty
          ? rawName.trim()
          : null,
      baseCurrency: rawCurrency is String && rawCurrency.trim().isNotEmpty
          ? rawCurrency.trim().toUpperCase()
          : 'IDR',
    );
  }

  final String? fullName;
  final String baseCurrency;
}
