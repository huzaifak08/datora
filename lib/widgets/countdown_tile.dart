import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// One countdown unit (days, hours, minutes or seconds). Each digit slides
/// in from above independently when it changes.
class CountdownTile extends StatelessWidget {
  const CountdownTile({
    super.key,
    required this.value,
    required this.label,
    this.minDigits = 2,
  });

  final int value;
  final String label;
  final int minDigits;

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final digits = value.toString().padLeft(minDigits, '0');
    final style = context.text.headlineMedium?.copyWith(
      color: app.onAccentContainer,
      fontFeatures: tabularFigures,
      height: 1.1,
    );
    return Semantics(
      label: '${formatNumber(value)} $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: app.accentContainer,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          border: Border.all(color: app.accent.withValues(alpha: 0.45)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: ClipRect(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < digits.length; i++)
                      _Digit(
                        // Key by position from the right so units stay put
                        // when the number of digits changes.
                        key: ValueKey(digits.length - i),
                        digit: digits[i],
                        style: style,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: context.text.labelSmall?.copyWith(
                color: app.onAccentContainer.withValues(alpha: 0.75),
                letterSpacing: 1,
              ),
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _Digit extends StatelessWidget {
  const _Digit({super.key, required this.digit, required this.style});

  final String digit;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        final isIncoming = child.key == ValueKey(digit);
        final offset = Tween<Offset>(
          begin: isIncoming ? const Offset(0, -0.7) : const Offset(0, 0.7),
          end: Offset.zero,
        ).animate(animation);
        return ClipRect(
          child: SlideTransition(
            position: offset,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );
      },
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.center, children: [...previous, ?current]),
      child: Text(digit, key: ValueKey(digit), style: style),
    );
  }
}
