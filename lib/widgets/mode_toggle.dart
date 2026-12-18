import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

enum CalculatorMode {
  age('Age', Icons.cake_rounded),
  difference('Date Difference', Icons.date_range_rounded);

  const CalculatorMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Custom pill toggle with a sliding, animated indicator.
class ModeToggle extends StatelessWidget {
  const ModeToggle({super.key, required this.mode, required this.onChanged});

  final CalculatorMode mode;
  final ValueChanged<CalculatorMode> onChanged;

  static const Duration _duration = Duration(milliseconds: 320);
  static const Curve _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isFirst = mode == CalculatorMode.values.first;
    return AnimatedContainer(
      duration: _duration,
      curve: _curve,
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: _duration,
            curve: _curve,
            alignment: isFirst ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: AnimatedContainer(
                duration: _duration,
                curve: _curve,
                decoration: BoxDecoration(
                  gradient: context.appColors.heroGradient,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final m in CalculatorMode.values)
                Expanded(
                  child: _Segment(
                    mode: m,
                    selected: m == mode,
                    onTap: () {
                      if (m == mode) return;
                      HapticFeedback.selectionClick();
                      onChanged(m);
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final CalculatorMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : context.colors.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: ModeToggle._duration,
            style: context.text.labelLarge!.copyWith(color: color),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: ModeToggle._duration,
                  builder: (context, c, _) =>
                      Icon(mode.icon, size: 18, color: c),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    mode.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
