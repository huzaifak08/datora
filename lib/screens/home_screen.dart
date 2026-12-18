import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/age_controller.dart';
import '../controllers/difference_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/age_view.dart';
import '../widgets/difference_view.dart';
import '../widgets/mode_toggle.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.clock,
    this.ageController,
    this.differenceController,
  });

  /// Optional clock, used by tests to freeze time.
  final Clock? clock;

  /// Optional controllers, so tests can inject state. When omitted the screen
  /// creates (and disposes) its own.
  final AgeController? ageController;
  final DifferenceController? differenceController;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AgeController _age =
      widget.ageController ?? AgeController(clock: widget.clock);
  late final DifferenceController _difference =
      widget.differenceController ?? DifferenceController(clock: widget.clock);

  CalculatorMode _mode = CalculatorMode.age;

  /// +1 when moving right (Age -> Difference), -1 when moving left.
  int _direction = 1;

  static const double _maxContentWidth = 560;

  @override
  void dispose() {
    if (widget.ageController == null) _age.dispose();
    if (widget.differenceController == null) _difference.dispose();
    super.dispose();
  }

  void _setMode(CalculatorMode mode) {
    setState(() {
      _direction = mode.index > _mode.index ? 1 : -1;
      _mode = mode;
    });
  }

  void _reset() {
    HapticFeedback.mediumImpact();
    _age.reset();
    _difference.reset();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Everything is back to defaults'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 600 ? 24.0 : 16.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        titleSpacing: 0,
        title: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: Row(
                children: [
                  const Expanded(child: _Header()),
                  IconButton.filledTonal(
                    tooltip: 'Reset',
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt_rounded),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            8,
            horizontal,
            32 + bottomInset,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ModeToggle(mode: _mode, onChanged: _setMode),
                  const SizedBox(height: 24),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final incoming = child.key == ValueKey(_mode);
                      final dx = (incoming ? 0.08 : -0.08) * _direction;
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(dx, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      children: [...previous, ?current],
                    ),
                    child: switch (_mode) {
                      CalculatorMode.age => AgeView(
                        key: const ValueKey(CalculatorMode.age),
                        controller: _age,
                      ),
                      CalculatorMode.difference => DifferenceView(
                        key: const ValueKey(CalculatorMode.difference),
                        controller: _difference,
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const DatoraLogo(size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Datora',
                style: context.text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  height: 1.1,
                ),
              ),
              Text('Every day counts.', style: context.text.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

/// The rounded gradient "D" mark used in the header.
class DatoraLogo extends StatelessWidget {
  const DatoraLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: context.appColors.heroGradient,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: context.colors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'D',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.55,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          Positioned(
            top: size * 0.14,
            right: size * 0.14,
            child: Icon(
              Icons.star_rounded,
              size: size * 0.26,
              color: AppPalette.amber,
            ),
          ),
        ],
      ),
    );
  }
}
