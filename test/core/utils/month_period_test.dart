import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/month_period.dart';

void main() {
  group('MonthPeriod', () {
    test('rolls over year boundaries for previous and next months', () {
      const jan2026 = MonthPeriod(2026, 1);
      expect(jan2026.previous, const MonthPeriod(2025, 12));
      expect(jan2026.next, const MonthPeriod(2026, 2));

      const dec2026 = MonthPeriod(2026, 12);
      expect(dec2026.next, const MonthPeriod(2027, 1));
      expect(dec2026.previous, const MonthPeriod(2026, 11));
    });

    test('computes ISO first and last day including leap years', () {
      const leapFeb = MonthPeriod(2024, 2);
      expect(leapFeb.isoFirstDay, '2024-02-01');
      expect(leapFeb.isoLastDay, '2024-02-29');

      const nonLeapFeb = MonthPeriod(2026, 2);
      expect(nonLeapFeb.isoFirstDay, '2026-02-01');
      expect(nonLeapFeb.isoLastDay, '2026-02-28');
    });

    test('parses ISO dates and formats readable labels', () {
      final parsed = MonthPeriod.parseIsoDate('2026-12-01');
      expect(parsed, const MonthPeriod(2026, 12));
      expect(parsed.label, 'December 2026');
      expect(parsed.shortLabel, 'Dec 2026');
      expect(parsed.monthOnlyShort, 'Dec');
    });

    test('supports value equality and comparison operators', () {
      const a = MonthPeriod(2026, 10);
      const b = MonthPeriod(2026, 12);
      const c = MonthPeriod(2027, 1);

      expect(a < b, isTrue);
      expect(b < c, isTrue);
      expect(c > a, isTrue);
      expect(a == const MonthPeriod(2026, 10), isTrue);
      expect(a.hashCode, const MonthPeriod(2026, 10).hashCode);
    });
  });
}
