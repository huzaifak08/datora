import 'package:intl/intl.dart';

import '../models/date_span.dart';

final DateFormat _dayMonthYear = DateFormat('d MMM y', 'en_US');
final DateFormat _weekday = DateFormat('EEEE', 'en_US');
final NumberFormat _thousands = NumberFormat.decimalPattern('en_US');

/// "14 Aug 2001"
String formatDate(DateTime date) => _dayMonthYear.format(date);

/// "Tuesday"
String formatWeekday(DateTime date) => _weekday.format(date);

/// "14 Aug 2001 · Tuesday"
String formatDateWithWeekday(DateTime date) =>
    '${formatDate(date)} · ${formatWeekday(date)}';

/// "1,234,567"
String formatNumber(num value) => _thousands.format(value);

/// Singular or plural unit for [count]: "1 day", "2 days".
String unitFor(int count, String singular, [String? plural]) =>
    count == 1 ? singular : (plural ?? '${singular}s');

/// "3 days", "1 year", "12,345 hours"
String pluralize(int count, String singular, [String? plural]) =>
    '${formatNumber(count)} ${unitFor(count, singular, plural)}';

/// "24 years, 4 months, 4 days"
String formatSpan(DateSpan span) => [
  pluralize(span.years, 'year'),
  pluralize(span.months, 'month'),
  pluralize(span.days, 'day'),
].join(', ');

/// "118 weeks, 3 days"
String formatWeeksAndDays(DateSpan span) =>
    '${pluralize(span.totalWeeks, 'week')}, '
    '${pluralize(span.remainderDays, 'day')}';

/// Ordinal suffix: 1st, 2nd, 3rd, 4th, 11th, 21st...
String ordinal(int n) {
  final mod100 = n % 100;
  if (mod100 >= 11 && mod100 <= 13) return '${n}th';
  return switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  };
}

/// Prefixes "a" or "an": "a Saturday".
String withArticle(String word) {
  const vowels = 'AEIOUaeiou';
  return vowels.contains(word[0]) ? 'an $word' : 'a $word';
}

/// Two-digit zero padding for countdown values.
String twoDigits(int n) => n.toString().padLeft(2, '0');
