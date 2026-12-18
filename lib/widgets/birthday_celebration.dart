import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Lightweight looping confetti, painted with a single [CustomPainter].
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.particleCount = 42});

  final int particleCount;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  late final List<_Particle> _particles = _generate(widget.particleCount);

  static List<_Particle> _generate(int count) {
    final random = math.Random(7); // deterministic, so it looks designed
    return List.generate(count, (i) {
      return _Particle(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        speed: 0.6 + random.nextDouble() * 0.8,
        drift: (random.nextDouble() - 0.5) * 0.12,
        size: 5 + random.nextDouble() * 5,
        spin: (random.nextDouble() - 0.5) * 12,
        colorIndex: i % _Particle.palette.length,
        isCircle: random.nextBool(),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect "reduce motion" accessibility settings.
    if (MediaQuery.of(context).disableAnimations) {
      return const SizedBox.expand();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ConfettiPainter(_controller, _particles),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.phase,
    required this.speed,
    required this.drift,
    required this.size,
    required this.spin,
    required this.colorIndex,
    required this.isCircle,
  });

  static const List<Color> palette = [
    AppPalette.amber,
    Color(0xFFFFFFFF),
    Color(0xFFFFD3DC),
    Color(0xFFFFE6A8),
    Color(0xFF9EE6D0),
  ];

  final double x;
  final double phase;
  final double speed;
  final double drift;
  final double size;
  final double spin;
  final int colorIndex;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation, this.particles) : super(repaint: animation);

  final Animation<double> animation;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final paint = Paint();
    for (final p in particles) {
      final progress = (t * p.speed + p.phase) % 1.0;
      final dx =
          (p.x + math.sin((progress + p.phase) * math.pi * 2) * p.drift) *
          size.width;
      final dy = -20 + progress * (size.height + 40);
      final opacity = progress < 0.85 ? 1.0 : (1 - progress) / 0.15;
      paint.color = _Particle.palette[p.colorIndex].withValues(
        alpha: 0.9 * opacity,
      );
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(progress * p.spin);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2.4, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.45,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.particles != particles;
}

/// "Happy Birthday!" card shown when today is the birthday.
class BirthdayCelebration extends StatelessWidget {
  const BirthdayCelebration({
    super.key,
    required this.age,
    required this.nextBirthdayLine,
  });

  final int age;
  final String nextBirthdayLine;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppPalette.amberDeep,
              AppPalette.sunsetOrange,
              context.colors.primary,
            ],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: ConfettiBurst()),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.4, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: const Text('🎂', style: TextStyle(fontSize: 56)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Happy Birthday! 🎉',
                    textAlign: TextAlign.center,
                    style: text.headlineMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You turned $age today. Make it a great one!',
                    textAlign: TextAlign.center,
                    style: text.titleSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.95),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      nextBirthdayLine,
                      textAlign: TextAlign.center,
                      style: text.labelLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
