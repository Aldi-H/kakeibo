import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/features/auth/data/dtos/user_profile_dto.dart';

void main() {
  group('UserProfileDto', () {
    test('parses valid row and normalizes base currency and name', () {
      final profile = UserProfileDto.fromJson({
        'id': 'user-123',
        'full_name': '  Aldi Himawan  ',
        'base_currency': 'idr',
        'created_at': '2026-12-20T08:00:00Z',
        'updated_at': '2026-12-25T12:30:00Z',
      }).toDomain();

      expect(profile.id, 'user-123');
      expect(profile.fullName, 'Aldi Himawan');
      expect(profile.baseCurrency, 'IDR');
      expect(profile.createdAt, DateTime.utc(2026, 12, 20, 8));
      expect(profile.updatedAt, DateTime.utc(2026, 12, 25, 12, 30));
    });

    test('defaults base currency to IDR and trims blank name to null', () {
      final profile = UserProfileDto.fromJson({
        'id': 'user-456',
        'full_name': '   ',
        'base_currency': null,
        'created_at': '2026-12-20T08:00:00Z',
        'updated_at': '2026-12-20T08:00:00Z',
      }).toDomain();

      expect(profile.fullName, isNull);
      expect(profile.baseCurrency, 'IDR');
    });
  });
}
