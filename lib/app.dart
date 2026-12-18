import 'package:flutter/material.dart';

import 'controllers/age_controller.dart';
import 'controllers/difference_controller.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

class DatoraApp extends StatelessWidget {
  const DatoraApp({
    super.key,
    this.clock,
    this.ageController,
    this.differenceController,
  });

  final Clock? clock;
  final AgeController? ageController;
  final DifferenceController? differenceController;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Datora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeScreen(
        clock: clock,
        ageController: ageController,
        differenceController: differenceController,
      ),
    );
  }
}
