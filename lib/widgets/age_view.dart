import 'package:flutter/material.dart';

import '../controllers/age_controller.dart';
import '../logic/date_calculator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'countdown_card.dart';
import 'date_picker_card.dart';
import 'empty_state.dart';
import 'result_card.dart';
import 'stats_grid.dart';

/// Age mode: birth date, "age at" date, hero age, birthday countdown, stats.
class AgeView extends StatelessWidget {
  const AgeView({super.key, required this.controller});

  final AgeController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final birth = controller.birthDate;
        final age = controller.age;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DatePickerCard(
              key: const ValueKey('birth-date-card'),
              label: 'Date of birth',
              icon: Icons.cake_rounded,
              date: birth,
              firstDate: AgeController.minDate,
              lastDate: controller.today,
              helpText: 'Select your date of birth',
              placeholder: 'Pick your birth date',
              initialPickerDate: DateTime(2000),
              onChanged: controller.setBirthDate,
            ),
            const SizedBox(height: 12),
            DatePickerCard(
              key: const ValueKey('age-at-card'),
              label: 'Age at',
              icon: Icons.event_available_rounded,
              date: controller.ageAt,
              firstDate: birth ?? AgeController.minDate,
              lastDate: AgeController.maxAgeAtDate,
              helpText: 'Calculate age on',
              badge: controller.isAgeAtToday ? 'Today' : null,
              onChanged: controller.setAgeAt,
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              layoutBuilder: _topLayout,
              child: birth == null || age == null
                  ? const EmptyState(
                      key: ValueKey('age-empty'),
                      icon: Icons.cake_outlined,
                      title: 'Pick your birth date to begin',
                      message:
                          "We'll work out your exact age, count down to your "
                          'next birthday and dig up a few fun facts.',
                    )
                  : _Results(
                      key: const ValueKey('age-results'),
                      controller: controller,
                      birth: birth,
                    ),
            ),
          ],
        );
      },
    );
  }
}

Widget _topLayout(Widget? current, List<Widget> previous) =>
    Stack(alignment: Alignment.topCenter, children: [...previous, ?current]);

class _Results extends StatelessWidget {
  const _Results({super.key, required this.controller, required this.birth});

  final AgeController controller;
  final DateTime birth;

  @override
  Widget build(BuildContext context) {
    final age = controller.age!;
    final ageAt = controller.ageAt;
    final zodiac = zodiacSignFor(birth);
    final label = controller.isAgeAtToday
        ? 'Your age today'
        : 'Age on ${formatDate(ageAt)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultCard(
          label: label,
          span: age,
          footer:
              'Born on ${withArticle(formatWeekday(birth))} · '
              '${formatNumber(age.totalDays)} days of you',
        ),
        const SizedBox(height: 24),
        const SectionLabel('Next birthday'),
        CountdownCard(
          key: ValueKey(birth),
          birthDate: birth,
          clock: controller.clock,
        ),
        const SizedBox(height: 24),
        SectionLabel(
          'Fun stats',
          trailing: Text(
            'Tap to copy',
            style: context.text.labelSmall?.copyWith(letterSpacing: 0.2),
          ),
        ),
        StatsGrid(
          key: ValueKey((birth, ageAt)),
          items: [
            StatItem(
              icon: Icons.calendar_month_rounded,
              label: 'Total months',
              value: formatNumber(age.totalMonths),
            ),
            StatItem(
              icon: Icons.view_week_rounded,
              label: 'Total weeks',
              value: formatNumber(age.totalWeeks),
            ),
            StatItem(
              icon: Icons.today_rounded,
              label: 'Total days',
              value: formatNumber(age.totalDays),
            ),
            StatItem(
              icon: Icons.schedule_rounded,
              label: 'Total hours',
              value: formatNumber(age.totalHours),
            ),
            StatItem(
              icon: Icons.timer_outlined,
              label: 'Total minutes',
              value: formatNumber(age.totalMinutes),
            ),
            StatItem(
              icon: Icons.wb_sunny_rounded,
              label: 'Born on a',
              value: formatWeekday(birth),
              copyText: 'Born on ${withArticle(formatWeekday(birth))}',
              highlight: true,
            ),
            StatItem(
              icon: Icons.auto_awesome_rounded,
              label: 'Zodiac sign',
              value: '${zodiac.symbol}  ${zodiac.label}',
              copyText: 'Zodiac sign: ${zodiac.label}',
              highlight: true,
            ),
          ],
        ),
      ],
    );
  }
}
