import 'package:datora/app.dart';
import 'package:datora/controllers/age_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Freeze "now" so the test is deterministic.
  DateTime fixedClock() => DateTime(2026, 12, 18, 10, 30);

  Future<void> pumpApp(WidgetTester tester, AgeController controller) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DatoraApp(clock: fixedClock, ageController: controller),
    );
  }

  testWidgets('shows the empty state before a birth date is picked', (
    tester,
  ) async {
    final controller = AgeController(clock: fixedClock);
    addTearDown(controller.dispose);
    await pumpApp(tester, controller);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Datora'), findsOneWidget);
    expect(find.text('Pick your birth date to begin'), findsOneWidget);
  });

  testWidgets('shows age and next birthday weekday for an injected date', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = AgeController(clock: fixedClock);
    addTearDown(controller.dispose);
    await pumpApp(tester, controller);

    controller.setBirthDate(DateTime(2001, 8, 14));
    // Let the count-up and switch animations finish.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    // Hero card: 25 years, 4 months, 4 days.
    expect(
      find.bySemanticsLabel(RegExp(r'25 years, 4 months, 4 days')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('hero-years')),
        matching: find.text('25'),
      ),
      findsOneWidget,
    );

    // Countdown card: 14 Aug 2027 is a Saturday.
    expect(find.text("You'll turn 26 on a Saturday"), findsOneWidget);

    // Selected birth date shows with its weekday.
    expect(find.textContaining('14 Aug 2001'), findsOneWidget);

    semantics.dispose();
  });

  testWidgets('switching to Date Difference shows its empty state', (
    tester,
  ) async {
    final controller = AgeController(clock: fixedClock);
    addTearDown(controller.dispose);
    await pumpApp(tester, controller);

    await tester.tap(find.text('Date Difference'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Pick a start date to begin'), findsOneWidget);
    expect(find.text('Include end date'), findsOneWidget);
  });
}
