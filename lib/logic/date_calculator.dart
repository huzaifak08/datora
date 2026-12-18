/// Pure date logic for Datora.
///
/// Nothing in this file reads the clock: every function receives "today" or
/// "now" as a parameter so it can be unit tested with fixed dates.
///
/// Date-only values are normalised with [dateOnly] to UTC midnight. UTC has no
/// daylight-saving shifts, so the difference between two such values is always
/// a whole number of 24-hour days. The only place local wall-clock time is
/// used is the live countdown, which counts down to *local* midnight of the
/// next birthday.
library;

import 'package:flutter/foundation.dart';

import '../models/date_span.dart';

// ---------------------------------------------------------------------------
// Basics
// ---------------------------------------------------------------------------

/// Strips the time (and time zone) from [d], keeping its calendar date.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

bool isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

int daysInMonth(int year, int month) {
  const lengths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  if (month == DateTime.february && isLeapYear(year)) return 29;
  return lengths[month - 1];
}

/// Exact number of calendar days from [from] to [to] (negative if [to] is
/// earlier). Times of day are ignored.
int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

DateTime addDays(DateTime d, int days) {
  final base = dateOnly(d);
  return DateTime.utc(base.year, base.month, base.day + days);
}

/// Adds [months] calendar months to [d]. If the resulting month is too short
/// for the original day, the day is clamped to that month's last day
/// (e.g. 31 Jan + 1 month = 28 Feb, or 29 Feb in a leap year).
DateTime addMonths(DateTime d, int months) {
  final monthIndex = d.year * 12 + (d.month - 1) + months;
  final year = monthIndex ~/ 12;
  final month = monthIndex % 12 + 1;
  final day = d.day.clamp(1, daysInMonth(year, month));
  return DateTime.utc(year, month, day);
}

// ---------------------------------------------------------------------------
// Calendar spans
// ---------------------------------------------------------------------------

/// The calendar span from [from] to [to] in years, months and days.
///
/// This is calculated by calendar, never by dividing days by 365 or 30:
///
/// 1. Count the whole months M such that `addMonths(from, M) <= to`.
///    Because [addMonths] clamps to the end of short months, a month is
///    complete once the same day-of-month is reached, *or the last day of the
///    month when that day does not exist*.
/// 2. The remaining days are the exact days from that anchor to [to], so days
///    are effectively borrowed from the real length of the previous month.
///
/// Examples:
/// * 31 Jan 2025 -> 1 Mar 2025 = 1 month, 1 day
///   (31 Jan + 1 month is clamped to 28 Feb, then 1 more day).
/// * 15 Mar 2020 -> 14 Mar 2021 = 11 months, 27 days (Feb 2021 has 28 days).
/// * 29 Feb 2000 -> 28 Feb 2001 = 1 year exactly. This implements the
///   Feb 29 birthday rule: in non-leap years a Feb 29 birthday is counted on
///   28 Feb.
///
/// [from] must not be after [to].
DateSpan calendarSpan(DateTime from, DateTime to) {
  final a = dateOnly(from);
  final b = dateOnly(to);
  assert(!a.isAfter(b), 'calendarSpan expects from <= to');

  var totalMonths = (b.year - a.year) * 12 + (b.month - a.month);
  if (addMonths(a, totalMonths).isAfter(b)) totalMonths--;

  final anchor = addMonths(a, totalMonths);
  return DateSpan(
    years: totalMonths ~/ 12,
    months: totalMonths % 12,
    days: daysBetween(anchor, b),
    totalDays: daysBetween(a, b),
  );
}

/// Age on [on] of someone born on [birthDate], or `null` if [on] is before
/// the birth date.
DateSpan? ageOn(DateTime birthDate, DateTime on) {
  if (dateOnly(on).isBefore(dateOnly(birthDate))) return null;
  return calendarSpan(birthDate, on);
}

/// Result of [dateDifference].
@immutable
class DifferenceResult {
  const DifferenceResult({required this.span, required this.isReversed});

  final DateSpan span;

  /// True when the end date is before the start date. The span is still the
  /// absolute difference.
  final bool isReversed;
}

/// Difference between [start] and [end]. If [end] is before [start] the dates
/// are swapped so the result is the absolute difference, and
/// [DifferenceResult.isReversed] is set.
///
/// With [includeEndDate] the later date itself is counted, which adds one day.
DifferenceResult dateDifference(
  DateTime start,
  DateTime end, {
  bool includeEndDate = false,
}) {
  final s = dateOnly(start);
  final e = dateOnly(end);
  final reversed = e.isBefore(s);
  final from = reversed ? e : s;
  var to = reversed ? s : e;
  if (includeEndDate) to = addDays(to, 1);
  return DifferenceResult(span: calendarSpan(from, to), isReversed: reversed);
}

// ---------------------------------------------------------------------------
// Working days
// ---------------------------------------------------------------------------

/// Number of working days (Monday to Friday) between two dates.
///
/// The earlier date is counted and the later date is not, unless
/// [includeEndDate] is true. The order of the arguments does not matter.
int workingDaysBetween(
  DateTime start,
  DateTime end, {
  bool includeEndDate = false,
}) {
  var a = dateOnly(start);
  var b = dateOnly(end);
  if (b.isBefore(a)) {
    final t = a;
    a = b;
    b = t;
  }
  if (includeEndDate) b = addDays(b, 1);

  final total = daysBetween(a, b); // days in the half-open range [a, b)
  final fullWeeks = total ~/ 7;
  var count = fullWeeks * 5;
  // Walk the remaining 0-6 days.
  var weekday = a.weekday; // Monday = 1 ... Sunday = 7
  for (var i = 0; i < total % 7; i++) {
    if (weekday <= DateTime.friday) count++;
    weekday = weekday % 7 + 1;
  }
  return count;
}

// ---------------------------------------------------------------------------
// Birthdays
// ---------------------------------------------------------------------------

/// The date on which someone born on [birthDate] celebrates in [year].
///
/// Feb 29 rule: people born on 29 February celebrate on 28 February in
/// non-leap years. (The day is clamped to the length of the month, which only
/// ever matters for 29 February.)
DateTime birthdayInYear(DateTime birthDate, int year) {
  final day = birthDate.day.clamp(1, daysInMonth(year, birthDate.month));
  return DateTime.utc(year, birthDate.month, day);
}

/// Whether [today] is a birthday (not the day of birth itself).
bool isBirthdayToday(DateTime birthDate, DateTime today) {
  final t = dateOnly(today);
  if (t.year <= birthDate.year) return false;
  return birthdayInYear(birthDate, t.year) == t;
}

/// The next birthday on or after [today]. If today is a birthday, today is
/// returned. The day of birth itself is never treated as a birthday.
DateTime nextBirthday(DateTime birthDate, DateTime today) {
  final t = dateOnly(today);
  var year = t.year;
  if (year <= birthDate.year) year = birthDate.year + 1;
  var candidate = birthdayInYear(birthDate, year);
  if (candidate.isBefore(t)) candidate = birthdayInYear(birthDate, year + 1);
  return candidate;
}

/// The birthday (or day of birth) immediately before the next birthday
/// returned by [nextBirthday].
DateTime previousBirthday(DateTime birthDate, DateTime today) {
  final next = nextBirthday(birthDate, today);
  final prevYear = next.year - 1;
  if (prevYear <= birthDate.year) return dateOnly(birthDate);
  return birthdayInYear(birthDate, prevYear);
}

/// The age someone will turn on their [nextBirthday].
int ageTurningNext(DateTime birthDate, DateTime today) =>
    nextBirthday(birthDate, today).year - birthDate.year;

/// Local midnight at the start of [date]'s calendar day. This is what the
/// live countdown counts down to.
DateTime localMidnight(DateTime date) =>
    DateTime(date.year, date.month, date.day);

/// Time left from [now] (local wall-clock time) until local midnight of the
/// next birthday. Never negative.
Duration timeUntilNextBirthday(DateTime birthDate, DateTime now) {
  final next = nextBirthday(birthDate, now);
  final remaining = localMidnight(next).difference(now);
  return remaining.isNegative ? Duration.zero : remaining;
}

/// How much of the time between the previous and next birthday has passed,
/// from 0.0 to 1.0, using local wall-clock time [now].
double birthdayYearProgress(DateTime birthDate, DateTime now) {
  final start = localMidnight(previousBirthday(birthDate, now));
  final end = localMidnight(nextBirthday(birthDate, now));
  final total = end.difference(start).inSeconds;
  if (total <= 0) return 1;
  final elapsed = now.difference(start).inSeconds;
  return (elapsed / total).clamp(0.0, 1.0);
}

// ---------------------------------------------------------------------------
// Zodiac
// ---------------------------------------------------------------------------

/// Western (tropical) zodiac signs.
enum ZodiacSign {
  capricorn('Capricorn', '♑'),
  aquarius('Aquarius', '♒'),
  pisces('Pisces', '♓'),
  aries('Aries', '♈'),
  taurus('Taurus', '♉'),
  gemini('Gemini', '♊'),
  cancer('Cancer', '♋'),
  leo('Leo', '♌'),
  virgo('Virgo', '♍'),
  libra('Libra', '♎'),
  scorpio('Scorpio', '♏'),
  sagittarius('Sagittarius', '♐');

  const ZodiacSign(this.label, this.symbol);

  final String label;
  final String symbol;
}

/// First day (month, day) of each sign, in calendar order.
const List<(int, int, ZodiacSign)> _zodiacStarts = [
  (1, 20, ZodiacSign.aquarius), // 20 Jan - 18 Feb
  (2, 19, ZodiacSign.pisces), // 19 Feb - 20 Mar
  (3, 21, ZodiacSign.aries), // 21 Mar - 19 Apr
  (4, 20, ZodiacSign.taurus), // 20 Apr - 20 May
  (5, 21, ZodiacSign.gemini), // 21 May - 20 Jun
  (6, 21, ZodiacSign.cancer), // 21 Jun - 22 Jul
  (7, 23, ZodiacSign.leo), // 23 Jul - 22 Aug
  (8, 23, ZodiacSign.virgo), // 23 Aug - 22 Sep
  (9, 23, ZodiacSign.libra), // 23 Sep - 22 Oct
  (10, 23, ZodiacSign.scorpio), // 23 Oct - 21 Nov
  (11, 22, ZodiacSign.sagittarius), // 22 Nov - 21 Dec
  (12, 22, ZodiacSign.capricorn), // 22 Dec - 19 Jan
];

ZodiacSign zodiacSignFor(DateTime date) {
  var sign = ZodiacSign.capricorn; // 1 Jan - 19 Jan
  for (final (month, day, s) in _zodiacStarts) {
    if (date.month > month || (date.month == month && date.day >= day)) {
      sign = s;
    }
  }
  return sign;
}
