import 'package:flutter/foundation.dart';

/// A calendar span between two dates: whole years, months and days, plus
/// the exact number of days it covers.
///
/// [years], [months] and [days] are calendar based (see `calendarSpan` in
/// `logic/date_calculator.dart`), while the `total*` getters are derived from
/// the exact day count, so they never depend on "a month is 30 days" style
/// approximations.
@immutable
class DateSpan {
  const DateSpan({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
  });

  static const DateSpan zero = DateSpan(
    years: 0,
    months: 0,
    days: 0,
    totalDays: 0,
  );

  final int years;
  final int months;
  final int days;

  /// Exact number of calendar days covered by the span.
  final int totalDays;

  /// Whole calendar months (years count as 12 months each).
  int get totalMonths => years * 12 + months;

  int get totalWeeks => totalDays ~/ 7;

  /// Days left over after [totalWeeks] full weeks.
  int get remainderDays => totalDays % 7;

  int get totalHours => totalDays * 24;

  int get totalMinutes => totalHours * 60;

  @override
  bool operator ==(Object other) =>
      other is DateSpan &&
      other.years == years &&
      other.months == months &&
      other.days == days &&
      other.totalDays == totalDays;

  @override
  int get hashCode => Object.hash(years, months, days, totalDays);

  @override
  String toString() =>
      'DateSpan($years y, $months m, $days d; $totalDays days total)';
}
