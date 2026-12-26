import 'package:intl/intl.dart';

/// Immutable calendar month value object (`year`, `month` 1..12).
final class MonthPeriod implements Comparable<MonthPeriod> {
  const MonthPeriod(this.year, this.month)
      : assert(month >= 1 && month <= 12, 'month must be between 1 and 12');

  factory MonthPeriod.current([DateTime? now]) {
    final reference = now ?? DateTime.now();
    return MonthPeriod(reference.year, reference.month);
  }

  factory MonthPeriod.fromDate(DateTime date) {
    return MonthPeriod(date.year, date.month);
  }

  /// Parses an ISO date string (`YYYY-MM-DD` or ISO timestamp) into a month.
  factory MonthPeriod.parseIsoDate(String isoDate) {
    final parsed = DateTime.parse(isoDate);
    return MonthPeriod(parsed.year, parsed.month);
  }

  final int year;
  final int month;

  /// Previous calendar month (rolling Jan -> previous year Dec).
  MonthPeriod get previous =>
      month == 1 ? MonthPeriod(year - 1, 12) : MonthPeriod(year, month - 1);

  /// Next calendar month (rolling Dec -> next year Jan).
  MonthPeriod get next =>
      month == 12 ? MonthPeriod(year + 1, 1) : MonthPeriod(year, month + 1);

  /// First day of this month at midnight.
  DateTime get firstDay => DateTime(year, month, 1);

  /// Last calendar day of this month (handles leap years accurately).
  DateTime get lastDay => DateTime(year, month + 1, 0);

  /// ISO `YYYY-MM-01` string matching PostgreSQL `date_trunc('month', ...)`.
  String get isoFirstDay =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-01';

  /// ISO `YYYY-MM-DD` string for the final calendar day of this month.
  String get isoLastDay =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${lastDay.day.toString().padLeft(2, '0')}';

  /// Full label, e.g. `December 2026`.
  String get label => DateFormat.yMMMM('en_US').format(firstDay);

  /// Short label, e.g. `Dec 2026`.
  String get shortLabel => DateFormat.yMMM('en_US').format(firstDay);

  /// Short month abbreviation only, e.g. `Dec`.
  String get monthOnlyShort => DateFormat.MMM('en_US').format(firstDay);

  @override
  int compareTo(MonthPeriod other) {
    final yearDiff = year.compareTo(other.year);
    return yearDiff != 0 ? yearDiff : month.compareTo(other.month);
  }

  bool operator >(MonthPeriod other) => compareTo(other) > 0;
  bool operator >=(MonthPeriod other) => compareTo(other) >= 0;
  bool operator <(MonthPeriod other) => compareTo(other) < 0;
  bool operator <=(MonthPeriod other) => compareTo(other) <= 0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is MonthPeriod && other.year == year && other.month == month);
  }

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => isoFirstDay;
}
