import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/clipboard.dart';
import 'app_card.dart';

/// One small statistic tile.
@immutable
class StatItem {
  const StatItem({
    required this.icon,
    required this.label,
    required this.value,
    this.copyText,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Text copied on tap. Defaults to "label: value".
  final String? copyText;

  /// Uses the amber accent instead of the neutral surface.
  final bool highlight;
}

/// Two-column grid of [StatItem]s that fades and slides in with a stagger.
class StatsGrid extends StatefulWidget {
  const StatsGrid({super.key, required this.items});

  final List<StatItem> items;

  @override
  State<StatsGrid> createState() => _StatsGridState();
}

class _StatsGridState extends State<StatsGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gap = 12.0;
    final count = widget.items.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < count; i++)
              _Staggered(
                animation: _controller,
                index: i,
                count: count,
                child: SizedBox(
                  // A lone last tile spans the full width.
                  width: i == count - 1 && count.isOdd
                      ? constraints.maxWidth
                      : tileWidth,
                  child: _StatTile(item: widget.items[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Staggered extends StatelessWidget {
  const _Staggered({
    required this.animation,
    required this.index,
    required this.count,
    required this.child,
  });

  final Animation<double> animation;
  final int index;
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (index / (count + 2)).clamp(0.0, 0.7);
    final curved = animation.drive(
      CurveTween(
        curve: Interval(
          start,
          (start + 0.45).clamp(0.0, 1.0),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item});

  final StatItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final app = context.appColors;
    final text = context.text;
    final iconBg = item.highlight ? app.accent : colors.secondaryContainer;
    final iconFg = item.highlight ? app.onAccent : colors.onSecondaryContainer;
    return AppCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      color: item.highlight ? app.accentContainer : null,
      onTap: () => copyToClipboard(
        context,
        item.copyText ?? '${item.label}: ${item.value}',
      ),
      semanticLabel: '${item.label}: ${item.value}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, size: 20, color: iconFg),
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                item.value,
                maxLines: 1,
                style: text.titleLarge?.copyWith(
                  fontFeatures: tabularFigures,
                  color: item.highlight ? app.onAccentContainer : null,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: item.highlight
                    ? app.onAccentContainer.withValues(alpha: 0.8)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
