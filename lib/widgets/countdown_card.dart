import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/age_controller.dart' show Clock;
import '../logic/date_calculator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'birthday_celebration.dart';
import 'countdown_tile.dart';
import 'progress_ring.dart';

/// Live countdown to the next birthday, ticking every second.
class CountdownCard extends StatefulWidget {
  const CountdownCard({
    super.key,
    required this.birthDate,
    required this.clock,
  });

  final DateTime birthDate;
  final Clock clock;

  @override
  State<CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends State<CountdownCard> {
  Timer? _timer;
  late DateTime _now = widget.clock();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = widget.clock());
    });
  }

  @override
  void didUpdateWidget(CountdownCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _now = widget.clock();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final birth = widget.birthDate;
    final today = dateOnly(_now);
    final birthdayToday = isBirthdayToday(birth, today);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: birthdayToday
          ? _celebration(birth, today)
          : _countdown(context, birth),
    );
  }

  Widget _celebration(DateTime birth, DateTime today) {
    final following = nextBirthday(birth, addDays(today, 1));
    final days = daysBetween(today, following);
    return BirthdayCelebration(
      key: const ValueKey('celebration'),
      age: today.year - birth.year,
      nextBirthdayLine:
          'Next one in ${pluralize(days, 'day')} · '
          'a ${formatWeekday(following)}',
    );
  }

  Widget _countdown(BuildContext context, DateTime birth) {
    final app = context.appColors;
    final text = context.text;
    final next = nextBirthday(birth, _now);
    final turning = next.year - birth.year;
    final remaining = timeUntilNextBirthday(birth, _now);
    final progress = birthdayYearProgress(birth, _now);
    final weekday = formatWeekday(next);

    return AppCard(
      key: const ValueKey('countdown'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProgressRing(
                progress: progress,
                size: 96,
                strokeWidth: 9,
                trackColor: app.accentContainer,
                colors: [app.accent, AppPalette.sunsetOrange, app.accent],
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).floor()}%',
                      style: text.titleLarge?.copyWith(
                        fontFeatures: tabularFigures,
                      ),
                    ),
                    Text('of the way', style: text.labelSmall),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "You'll turn $turning on ${withArticle(weekday)}",
                      key: const ValueKey('next-birthday-line'),
                      style: text.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(formatDateWithWeekday(next), style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: CountdownTile(
                  value: remaining.inDays,
                  label: unitFor(remaining.inDays, 'day'),
                  minDigits: 1,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CountdownTile(
                  value: remaining.inHours % 24,
                  label: 'hrs',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CountdownTile(
                  value: remaining.inMinutes % 60,
                  label: 'min',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CountdownTile(
                  value: remaining.inSeconds % 60,
                  label: 'sec',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
