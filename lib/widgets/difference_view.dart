import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/difference_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'date_picker_card.dart';
import 'empty_state.dart';
import 'result_card.dart';
import 'stats_grid.dart';

/// Date Difference mode: start/end dates, swap, include end date, results.
class DifferenceView extends StatefulWidget {
  const DifferenceView({super.key, required this.controller});

  final DifferenceController controller;

  @override
  State<DifferenceView> createState() => _DifferenceViewState();
}

class _DifferenceViewState extends State<DifferenceView> {
  double _swapTurns = 0;

  void _swap() {
    HapticFeedback.selectionClick();
    setState(() => _swapTurns += 0.5);
    widget.controller.swap();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final result = c.result;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DatePickerCard(
              key: const ValueKey('start-date-card'),
              label: 'Start date',
              icon: Icons.flag_rounded,
              date: c.start,
              firstDate: DifferenceController.minDate,
              lastDate: DifferenceController.maxDate,
              placeholder: 'Pick a start date',
              initialPickerDate: c.today,
              onChanged: c.setStart,
            ),
            _SwapRow(turns: _swapTurns, onPressed: _swap),
            DatePickerCard(
              key: const ValueKey('end-date-card'),
              label: 'End date',
              icon: Icons.sports_score_rounded,
              date: c.end,
              firstDate: DifferenceController.minDate,
              lastDate: DifferenceController.maxDate,
              badge: c.end == c.today ? 'Today' : null,
              onChanged: c.setEnd,
            ),
            const SizedBox(height: 12),
            _IncludeEndToggle(
              value: c.includeEndDate,
              onChanged: c.setIncludeEndDate,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: result != null && result.isReversed
                  ? const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: _ReversedHint(),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, ?current],
              ),
              child: result == null
                  ? const EmptyState(
                      key: ValueKey('diff-empty'),
                      icon: Icons.date_range_outlined,
                      title: 'Pick a start date to begin',
                      message:
                          'See the exact years, months and days between any '
                          'two dates, plus working days.',
                    )
                  : Column(
                      key: const ValueKey('diff-results'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ResultCard(
                          label: 'Difference',
                          span: result.span,
                          footer:
                              '${formatDate(result.isReversed ? c.end : c.start!)}'
                              '  →  '
                              '${formatDate(result.isReversed ? c.start! : c.end)}'
                              '${c.includeEndDate ? '  (inclusive)' : ''}',
                        ),
                        const SizedBox(height: 24),
                        SectionLabel(
                          'Breakdown',
                          trailing: Text(
                            'Tap to copy',
                            style: context.text.labelSmall?.copyWith(
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        StatsGrid(
                          key: ValueKey((c.start, c.end, c.includeEndDate)),
                          items: [
                            StatItem(
                              icon: Icons.today_rounded,
                              label: 'Total days',
                              value: formatNumber(result.span.totalDays),
                            ),
                            StatItem(
                              icon: Icons.view_week_rounded,
                              label: 'Weeks and days',
                              value: formatWeeksAndDays(result.span),
                            ),
                            StatItem(
                              icon: Icons.calendar_month_rounded,
                              label: 'Total months',
                              value: formatNumber(result.span.totalMonths),
                            ),
                            StatItem(
                              icon: Icons.schedule_rounded,
                              label: 'Total hours',
                              value: formatNumber(result.span.totalHours),
                            ),
                            StatItem(
                              icon: Icons.work_outline_rounded,
                              label: 'Working days (Mon–Fri)',
                              value: formatNumber(c.workingDays ?? 0),
                              highlight: true,
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _SwapRow extends StatelessWidget {
  const _SwapRow({required this.turns, required this.onPressed});

  final double turns;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Divider(color: colors.outlineVariant, indent: 24)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AnimatedRotation(
              turns: turns,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              child: IconButton.filled(
                tooltip: 'Swap dates',
                onPressed: onPressed,
                style: IconButton.styleFrom(
                  backgroundColor: context.appColors.accent,
                  foregroundColor: context.appColors.onAccent,
                  shape: const CircleBorder(),
                ),
                icon: const Icon(Icons.swap_vert_rounded),
              ),
            ),
          ),
          Expanded(child: Divider(color: colors.outlineVariant, endIndent: 24)),
        ],
      ),
    );
  }
}

class _IncludeEndToggle extends StatelessWidget {
  const _IncludeEndToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Include end date', style: context.text.titleSmall),
                Text('Adds 1 day to the result', style: context.text.bodySmall),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ReversedHint extends StatelessWidget {
  const _ReversedHint();

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: app.accentContainer,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: app.onAccentContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'End date is before start date. Showing the absolute difference.',
              style: context.text.bodySmall?.copyWith(
                color: app.onAccentContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
