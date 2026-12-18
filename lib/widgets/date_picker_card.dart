import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_card.dart';

/// Tappable card that shows a date and opens the Material date picker.
class DatePickerCard extends StatelessWidget {
  const DatePickerCard({
    super.key,
    required this.label,
    required this.icon,
    required this.date,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.placeholder = 'Tap to choose a date',
    this.helpText,
    this.badge,
    this.initialPickerDate,
  });

  final String label;
  final IconData icon;
  final DateTime? date;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final String placeholder;
  final String? helpText;

  /// Optional small chip, e.g. "Today".
  final String? badge;

  /// Where the picker opens when no date is set yet. Defaults to today.
  final DateTime? initialPickerDate;

  Future<void> _pick(BuildContext context) async {
    final initial = date ?? initialPickerDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _clamp(initial),
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText ?? label,
      initialEntryMode: DatePickerEntryMode.calendar,
    );
    if (picked != null) onChanged(picked);
  }

  DateTime _clamp(DateTime d) {
    if (d.isBefore(firstDate)) return firstDate;
    if (d.isAfter(lastDate)) return lastDate;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = date;
    return AppCard(
      onTap: () => _pick(context),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      semanticLabel: value == null
          ? '$label, not set'
          : '$label, ${formatDateWithWeekday(value)}',
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Icon(icon, color: colors.onPrimaryContainer),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: context.text.labelMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      _Badge(badge!),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SizeTransition(
                      sizeFactor: animation,
                      alignment: AlignmentDirectional.topStart,
                      child: child,
                    ),
                  ),
                  child: value == null
                      ? Text(
                          placeholder,
                          key: const ValueKey('placeholder'),
                          style: context.text.titleMedium?.copyWith(
                            color: context.appColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : Text.rich(
                          key: ValueKey(value),
                          TextSpan(
                            children: [
                              TextSpan(text: formatDate(value)),
                              TextSpan(
                                text: '  ·  ${formatWeekday(value)}',
                                style: TextStyle(
                                  color: context.appColors.muted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          style: context.text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.edit_calendar_rounded, color: colors.primary, size: 22),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: context.appColors.accentContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: context.text.labelSmall?.copyWith(
          color: context.appColors.onAccentContainer,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
