import 'package:flutter/material.dart';

import '../models/date_span.dart';
import '../theme/app_theme.dart';
import '../utils/clipboard.dart';
import '../utils/formatters.dart';
import 'app_card.dart';

/// Number that counts up (or down) to [value] whenever it changes.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  final int value;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text(formatNumber(v.round()), style: style, maxLines: 1),
    );
  }
}

/// The gradient "hero" card that shows a calendar span big:
/// "24 years" as the dominant number, then months and days.
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.label,
    required this.span,
    this.footer,
  });

  final String label;
  final DateSpan span;

  /// Optional line under the numbers, e.g. "Born on a Tuesday".
  final String? footer;

  @override
  Widget build(BuildContext context) {
    const onHero = Colors.white;
    final text = context.text;
    final copyText = formatSpan(span);
    return AppCard(
      gradient: context.appColors.heroGradient,
      onTap: () => copyToClipboard(context, copyText),
      semanticLabel: '$label: $copyText. Double tap to copy.',
      padding: EdgeInsets.zero,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Soft decorative circles.
          Positioned(
            right: -48,
            top: -56,
            child: _Glow(size: 160, opacity: 0.14),
          ),
          Positioned(
            right: 40,
            bottom: -72,
            child: _Glow(size: 120, opacity: 0.10),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label.toUpperCase(),
                          style: text.labelSmall?.copyWith(
                            color: onHero.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: onHero.withValues(alpha: 0.75),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        CountUpText(
                          key: const ValueKey('hero-years'),
                          value: span.years,
                          style: text.displayLarge?.copyWith(
                            color: onHero,
                            fontSize: 88,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          unitFor(span.years, 'year'),
                          style: text.headlineSmall?.copyWith(
                            color: onHero.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Chip(value: span.months, unit: 'month'),
                      _Chip(value: span.days, unit: 'day'),
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      footer!,
                      style: text.bodyMedium?.copyWith(
                        color: onHero.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.value, required this.unit});

  final int value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          CountUpText(
            value: value,
            style: text.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(width: 6),
          Text(
            unitFor(value, unit),
            style: text.titleSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: opacity),
        ),
      ),
    );
  }
}
