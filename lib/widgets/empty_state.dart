import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';

/// Friendly placeholder shown before a date is picked.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final app = context.appColors;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      child: Column(
        children: [
          SizedBox(
            width: 136,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft blob.
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        colors.primaryContainer,
                        colors.primaryContainer.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                // Calendar "page".
                Container(
                  width: 72,
                  height: 76,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: app.cardShadow,
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 20,
                        decoration: BoxDecoration(
                          gradient: app.heroGradient,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(18),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Icon(icon, size: 32, color: colors.primary),
                      ),
                    ],
                  ),
                ),
                // Sparkles.
                Positioned(
                  top: 6,
                  right: 14,
                  child: Icon(Icons.auto_awesome, size: 22, color: app.accent),
                ),
                Positioned(
                  bottom: 12,
                  left: 14,
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 16,
                    color: colors.primary.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium,
          ),
        ],
      ),
    );
  }
}
