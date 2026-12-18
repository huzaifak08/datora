import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand palette and theme for Datora.
abstract final class AppPalette {
  /// Warm sunset coral/rose used as the Material 3 seed.
  static const Color seed = Color(0xFFF2637E);

  /// Golden amber accent for highlights and the countdown tiles.
  static const Color amber = Color(0xFFFFB547);
  static const Color amberDeep = Color(0xFFE8930C);

  static const Color sunsetOrange = Color(0xFFFF8A5B);
  static const Color rose = Color(0xFFF2637E);
  static const Color plum = Color(0xFFB2457E);

  static const String fontFamily = 'PlusJakartaSans';
}

/// Extra colors that are not part of [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.heroGradient,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.cardShadow,
    required this.muted,
  });

  final LinearGradient heroGradient;
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color cardShadow;
  final Color muted;

  static const AppColors light = AppColors(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppPalette.sunsetOrange, AppPalette.rose, AppPalette.plum],
      stops: [0, 0.55, 1],
    ),
    accent: AppPalette.amber,
    onAccent: Color(0xFF3D2600),
    accentContainer: Color(0xFFFFF0D6),
    onAccentContainer: Color(0xFF5C3A00),
    cardShadow: Color(0x1A8A2C3F),
    muted: Color(0xFF7D6A6D),
  );

  static const AppColors dark = AppColors(
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFE0703F), Color(0xFFD2445F), Color(0xFF7E2E62)],
      stops: [0, 0.55, 1],
    ),
    accent: AppPalette.amber,
    onAccent: Color(0xFF3D2600),
    accentContainer: Color(0xFF3F2E12),
    onAccentContainer: Color(0xFFFFDDA6),
    cardShadow: Color(0x66000000),
    muted: Color(0xFFB4A2A5),
  );

  @override
  AppColors copyWith({
    LinearGradient? heroGradient,
    Color? accent,
    Color? onAccent,
    Color? accentContainer,
    Color? onAccentContainer,
    Color? cardShadow,
    Color? muted,
  }) {
    return AppColors(
      heroGradient: heroGradient ?? this.heroGradient,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
      cardShadow: cardShadow ?? this.cardShadow,
      muted: muted ?? this.muted,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
      onAccentContainer: Color.lerp(
        onAccentContainer,
        other.onAccentContainer,
        t,
      )!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

/// Tabular figures keep ticking digits from shifting horizontally.
const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

/// Shared radii on the 8pt grid.
abstract final class AppRadius {
  static const double card = 24;
  static const double tile = 16;
  static const double pill = 999;
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.seed,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
        ).copyWith(
          tertiary: AppPalette.amber,
          onTertiary: const Color(0xFF3D2600),
          surface: isDark ? const Color(0xFF1A1113) : const Color(0xFFFFF8F7),
        );
    final appColors = isDark ? AppColors.dark : AppColors.light;
    final textTheme = _textTheme(scheme, appColors);

    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppPalette.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [appColors],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlay,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: cardShape,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Icon(Icons.check_rounded)
              : null,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      datePickerTheme: _datePickerTheme(scheme, textTheme),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: textTheme.labelLarge,
          shape: const StadiumBorder(),
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme, AppColors app) {
    final base =
        (scheme.brightness == Brightness.dark
                ? Typography.material2021().white
                : Typography.material2021().black)
            .apply(
              fontFamily: AppPalette.fontFamily,
              bodyColor: scheme.onSurface,
              displayColor: scheme.onSurface,
            );
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -2,
        height: 1,
        fontFeatures: tabularFigures,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
        height: 1,
        fontFeatures: tabularFigures,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        fontFeatures: tabularFigures,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: tabularFigures,
      ),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: base.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      bodyMedium: base.bodyMedium?.copyWith(color: app.muted),
      bodySmall: base.bodySmall?.copyWith(color: app.muted),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      labelMedium: base.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: app.muted,
        letterSpacing: 0.4,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: app.muted,
      ),
    );
  }

  static DatePickerThemeData _datePickerTheme(
    ColorScheme scheme,
    TextTheme text,
  ) {
    return DatePickerThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
      ),
      headerBackgroundColor: scheme.primary,
      headerForegroundColor: scheme.onPrimary,
      headerHeadlineStyle: text.headlineMedium?.copyWith(
        color: scheme.onPrimary,
      ),
      headerHelpStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
      weekdayStyle: text.labelMedium,
      dayStyle: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      yearStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.onPrimary
            : scheme.primary,
      ),
      todayBorder: BorderSide(color: scheme.primary, width: 1.5),
      dayShape: WidgetStateProperty.all(const CircleBorder()),
      rangePickerBackgroundColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      cancelButtonStyle: TextButton.styleFrom(
        foregroundColor: scheme.onSurfaceVariant,
        textStyle: text.labelLarge,
      ),
      confirmButtonStyle: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        textStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
