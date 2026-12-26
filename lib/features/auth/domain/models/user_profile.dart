/// User profile and application preferences sourced from `public.profiles`.
final class UserProfile {
  const UserProfile({
    required this.id,
    this.fullName,
    required this.baseCurrency,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? fullName;
  final String baseCurrency;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is UserProfile &&
            other.id == id &&
            other.fullName == fullName &&
            other.baseCurrency == baseCurrency &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt);
  }

  @override
  int get hashCode =>
      Object.hash(id, fullName, baseCurrency, createdAt, updatedAt);
}
