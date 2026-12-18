import 'package:datora/logic/date_calculator.dart';
import 'package:datora/models/date_span.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void expectSpan(DateSpan span, int years, int months, int days) {
  expect(
    (span.years, span.months, span.days),
    (years, months, days),
    reason: span.toString(),
  );
}

void main() {
  group('basics', () {
    test('leap years', () {
      expect(isLeapYear(2024), isTrue);
      expect(isLeapYear(2026), isFalse);
      expect(isLeapYear(1900), isFalse);
      expect(isLeapYear(2000), isTrue);
      expect(daysInMonth(2024, 2), 29);
      expect(daysInMonth(2025, 2), 28);
    });

    test('dateOnly strips time so DST and late hours do not matter', () {
      expect(
        daysBetween(DateTime(2026, 3, 8, 23, 59), DateTime(2026, 3, 9, 0, 1)),
        1,
      );
      expect(
        daysBetween(DateTime(2026, 10, 31, 1), DateTime(2026, 11, 2, 23)),
        2,
      );
    });

    test('addMonths clamps to the end of short months', () {
      expect(addMonths(d(2025, 1, 31), 1), d(2025, 2, 28));
      expect(addMonths(d(2024, 1, 31), 1), d(2024, 2, 29));
      expect(addMonths(d(2025, 1, 31), 2), d(2025, 3, 31));
      expect(addMonths(d(2025, 11, 30), 3), d(2026, 2, 28));
    });
  });

  group('age', () {
    test('normal age', () {
      final age = ageOn(d(2001, 8, 14), d(2026, 12, 18))!;
      expectSpan(age, 25, 4, 4);
      expect(age.totalDays, 9257);
      expect(age.totalMonths, 304);
      expect(age.totalWeeks, 1322);
      expect(age.totalHours, 9257 * 24);
      expect(age.totalMinutes, 9257 * 24 * 60);
    });

    test('birthday today', () {
      final birth = d(2000, 12, 18);
      final today = d(2026, 12, 18);
      expectSpan(ageOn(birth, today)!, 26, 0, 0);
      expect(isBirthdayToday(birth, today), isTrue);
      expect(nextBirthday(birth, today), today);
      expect(
        timeUntilNextBirthday(birth, DateTime(2026, 12, 18, 9)),
        Duration.zero,
      );
    });

    test('birthday tomorrow', () {
      final birth = d(2000, 12, 19);
      final today = d(2026, 12, 18);
      expectSpan(ageOn(birth, today)!, 25, 11, 29);
      expect(isBirthdayToday(birth, today), isFalse);
      expect(nextBirthday(birth, today), d(2026, 12, 19));
      expect(ageTurningNext(birth, today), 26);
      expect(
        timeUntilNextBirthday(birth, DateTime(2026, 12, 18, 23)),
        const Duration(hours: 1),
      );
    });

    test('the day before a birthday is still the previous age', () {
      final birth = d(1990, 3, 15);
      expectSpan(ageOn(birth, d(2026, 3, 14))!, 35, 11, 27);
      expectSpan(ageOn(birth, d(2026, 3, 15))!, 36, 0, 0);
      expect(isBirthdayToday(birth, d(2026, 3, 14)), isFalse);
    });

    test('birth date after "age at" date gives no age', () {
      expect(ageOn(d(2026, 5, 1), d(2026, 4, 30)), isNull);
    });

    test('day of birth is not treated as a birthday', () {
      final birth = d(2026, 12, 18);
      expectSpan(ageOn(birth, birth)!, 0, 0, 0);
      expect(isBirthdayToday(birth, birth), isFalse);
      expect(nextBirthday(birth, birth), d(2027, 12, 18));
      expect(ageTurningNext(birth, birth), 1);
    });

    test('next birthday rolls over to next year once passed', () {
      final birth = d(2001, 8, 14);
      expect(nextBirthday(birth, d(2026, 12, 18)), d(2027, 8, 14));
      expect(previousBirthday(birth, d(2026, 12, 18)), d(2026, 8, 14));
      expect(ageTurningNext(birth, d(2026, 12, 18)), 26);
    });

    test('birthday year progress', () {
      final birth = d(2001, 1, 1);
      // The day after a birthday: about 1/365 of the way.
      expect(
        birthdayYearProgress(birth, DateTime(2026, 1, 2)),
        closeTo(1 / 365, 0.001),
      );
      expect(
        birthdayYearProgress(birth, DateTime(2026, 7, 2, 12)),
        closeTo(0.5, 0.01),
      );
      // On the birthday itself the ring is full.
      expect(birthdayYearProgress(birth, DateTime(2026, 1, 1, 8)), 1.0);
    });
  });

  group('month-end borrowing', () {
    test('31 Jan -> 1 Mar (non-leap year)', () {
      final span = calendarSpan(d(2025, 1, 31), d(2025, 3, 1));
      expectSpan(span, 0, 1, 1);
      expect(span.totalDays, 29);
    });

    test('31 Jan -> 1 Mar (leap year)', () {
      final span = calendarSpan(d(2024, 1, 31), d(2024, 3, 1));
      expectSpan(span, 0, 1, 1);
      expect(span.totalDays, 30);
    });

    test('borrows the real length of the previous month', () {
      expectSpan(calendarSpan(d(2020, 3, 15), d(2021, 3, 14)), 0, 11, 27);
      expectSpan(calendarSpan(d(2026, 1, 20), d(2026, 3, 5)), 0, 1, 13);
      expectSpan(calendarSpan(d(2026, 3, 31), d(2026, 4, 30)), 0, 1, 0);
      expectSpan(calendarSpan(d(2026, 4, 30), d(2026, 5, 31)), 0, 1, 1);
    });
  });

  group('leap year spans', () {
    test('a leap year has 366 days', () {
      final span = calendarSpan(d(2024, 1, 1), d(2025, 1, 1));
      expectSpan(span, 1, 0, 0);
      expect(span.totalDays, 366);
    });

    test('across 29 Feb', () {
      final span = calendarSpan(d(2024, 2, 28), d(2024, 3, 1));
      expectSpan(span, 0, 0, 2);
      expect(calendarSpan(d(2023, 2, 28), d(2023, 3, 1)).totalDays, 1);
    });

    test('2000 is a leap year, 1900 is not', () {
      expect(calendarSpan(d(2000, 2, 1), d(2000, 3, 1)).totalDays, 29);
      expect(calendarSpan(d(1900, 2, 1), d(1900, 3, 1)).totalDays, 28);
    });
  });

  group('29 Feb birth date', () {
    final birth = d(2000, 2, 29);

    test('in a non-leap year the birthday is 28 Feb', () {
      expect(birthdayInYear(birth, 2001), d(2001, 2, 28));
      expectSpan(ageOn(birth, d(2001, 2, 27))!, 0, 11, 29);
      expectSpan(ageOn(birth, d(2001, 2, 28))!, 1, 0, 0);
      expectSpan(ageOn(birth, d(2001, 3, 1))!, 1, 0, 1);
      expect(isBirthdayToday(birth, d(2025, 2, 28)), isTrue);
      expect(nextBirthday(birth, d(2025, 1, 10)), d(2025, 2, 28));
      expect(ageTurningNext(birth, d(2025, 1, 10)), 25);
    });

    test('in a leap year the birthday is 29 Feb', () {
      expect(birthdayInYear(birth, 2028), d(2028, 2, 29));
      expect(isBirthdayToday(birth, d(2028, 2, 28)), isFalse);
      expect(isBirthdayToday(birth, d(2028, 2, 29)), isTrue);
      expect(nextBirthday(birth, d(2028, 1, 1)), d(2028, 2, 29));
      expectSpan(ageOn(birth, d(2028, 2, 28))!, 27, 11, 30);
      expectSpan(ageOn(birth, d(2028, 2, 29))!, 28, 0, 0);
    });
  });

  group('date difference', () {
    test('end before start uses the absolute difference', () {
      final result = dateDifference(d(2026, 3, 10), d(2026, 1, 1));
      expect(result.isReversed, isTrue);
      expectSpan(result.span, 0, 2, 9);
      expect(result.span.totalDays, 68);

      final forward = dateDifference(d(2026, 1, 1), d(2026, 3, 10));
      expect(forward.isReversed, isFalse);
      expect(forward.span, result.span);
    });

    test('include end date adds one day', () {
      final exclusive = dateDifference(d(2026, 1, 1), d(2026, 12, 31));
      expectSpan(exclusive.span, 0, 11, 30);
      expect(exclusive.span.totalDays, 364);

      final inclusive = dateDifference(
        d(2026, 1, 1),
        d(2026, 12, 31),
        includeEndDate: true,
      );
      expectSpan(inclusive.span, 1, 0, 0);
      expect(inclusive.span.totalDays, 365);
    });

    test('same day', () {
      expect(dateDifference(d(2026, 6, 1), d(2026, 6, 1)).span.totalDays, 0);
      expect(
        dateDifference(
          d(2026, 6, 1),
          d(2026, 6, 1),
          includeEndDate: true,
        ).span.totalDays,
        1,
      );
    });

    test('weeks and remaining days', () {
      final span = dateDifference(d(2024, 1, 1), d(2026, 4, 7)).span;
      expect(span.totalDays, 827);
      expect(span.totalWeeks, 118);
      expect(span.remainderDays, 1);
    });
  });

  group('working days', () {
    // 5 Jan 2026 is a Monday.
    test('one full week', () {
      expect(workingDaysBetween(d(2026, 1, 5), d(2026, 1, 12)), 5);
    });

    test('across a weekend', () {
      // Fri -> Mon counts only Friday.
      expect(workingDaysBetween(d(2026, 1, 9), d(2026, 1, 12)), 1);
      // Thu -> Tue: Thu, Fri, Mon.
      expect(workingDaysBetween(d(2026, 1, 8), d(2026, 1, 13)), 3);
      // Sat -> Mon: none, or Monday when the end date is included.
      expect(workingDaysBetween(d(2026, 1, 10), d(2026, 1, 12)), 0);
      expect(
        workingDaysBetween(
          d(2026, 1, 10),
          d(2026, 1, 12),
          includeEndDate: true,
        ),
        1,
      );
    });

    test('order does not matter', () {
      expect(workingDaysBetween(d(2026, 1, 13), d(2026, 1, 8)), 3);
    });

    test('a whole year', () {
      // 2026 starts on a Thursday: 52 weeks + 1 extra Thursday.
      expect(workingDaysBetween(d(2026, 1, 1), d(2027, 1, 1)), 261);
    });
  });

  group('zodiac boundaries', () {
    final cases = <(int, int, ZodiacSign)>[
      (1, 1, ZodiacSign.capricorn),
      (1, 19, ZodiacSign.capricorn),
      (1, 20, ZodiacSign.aquarius),
      (2, 18, ZodiacSign.aquarius),
      (2, 19, ZodiacSign.pisces),
      (3, 20, ZodiacSign.pisces),
      (3, 21, ZodiacSign.aries),
      (4, 19, ZodiacSign.aries),
      (4, 20, ZodiacSign.taurus),
      (5, 20, ZodiacSign.taurus),
      (5, 21, ZodiacSign.gemini),
      (6, 20, ZodiacSign.gemini),
      (6, 21, ZodiacSign.cancer),
      (7, 22, ZodiacSign.cancer),
      (7, 23, ZodiacSign.leo),
      (8, 22, ZodiacSign.leo),
      (8, 23, ZodiacSign.virgo),
      (9, 22, ZodiacSign.virgo),
      (9, 23, ZodiacSign.libra),
      (10, 22, ZodiacSign.libra),
      (10, 23, ZodiacSign.scorpio),
      (11, 21, ZodiacSign.scorpio),
      (11, 22, ZodiacSign.sagittarius),
      (12, 21, ZodiacSign.sagittarius),
      (12, 22, ZodiacSign.capricorn),
      (12, 31, ZodiacSign.capricorn),
    ];
    for (final (month, day, sign) in cases) {
      test('$day/$month is ${sign.label}', () {
        expect(zodiacSignFor(d(2001, month, day)), sign);
      });
    }

    test('29 Feb is Pisces', () {
      expect(zodiacSignFor(d(2000, 2, 29)), ZodiacSign.pisces);
    });
  });
}
