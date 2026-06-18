import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Builds the light and dark [ThemeData] for the app.
///
/// Design intent: *neutral*. Material 3 under the hood for its layout and
/// accessibility wins, but deliberately toned down — flat surfaces, restrained
/// elevation, a single 14px corner radius, and greys carrying the structure so
/// the brand green reads as an accent rather than a flood-fill.
abstract final class AppTheme {
  AppTheme._();

  static const double radius = 14;
  static const Radius _radius = Radius.circular(radius);
  static const BorderRadius borderRadius = BorderRadius.all(_radius);

  static ThemeData get light => _build(_lightScheme, Brightness.light);
  static ThemeData get dark => _build(_darkScheme, Brightness.dark);

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.brand600,
    onPrimary: AppColors.neutral0,
    primaryContainer: AppColors.brand100,
    onPrimaryContainer: AppColors.brand900,
    secondary: AppColors.neutral600,
    onSecondary: AppColors.neutral0,
    secondaryContainer: AppColors.neutral100,
    onSecondaryContainer: AppColors.neutral800,
    tertiary: AppColors.side2,
    onTertiary: AppColors.neutral0,
    error: AppColors.danger,
    onError: AppColors.neutral0,
    surface: AppColors.neutral0,
    onSurface: AppColors.neutral900,
    surfaceContainerLowest: AppColors.neutral0,
    surfaceContainerLow: AppColors.neutral50,
    surfaceContainer: AppColors.neutral100,
    surfaceContainerHigh: AppColors.neutral100,
    surfaceContainerHighest: AppColors.neutral200,
    onSurfaceVariant: AppColors.neutral500,
    outline: AppColors.neutral300,
    outlineVariant: AppColors.neutral200,
    inverseSurface: AppColors.neutral900,
    onInverseSurface: AppColors.neutral50,
    inversePrimary: AppColors.brand300,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.brand400,
    onPrimary: AppColors.neutral900,
    primaryContainer: AppColors.brand800,
    onPrimaryContainer: AppColors.brand100,
    secondary: AppColors.neutral300,
    onSecondary: AppColors.neutral900,
    secondaryContainer: AppColors.neutral700,
    onSecondaryContainer: AppColors.neutral100,
    tertiary: AppColors.side2,
    onTertiary: AppColors.neutral0,
    error: AppColors.danger,
    onError: AppColors.neutral0,
    surface: AppColors.neutral900,
    onSurface: AppColors.neutral50,
    surfaceContainerLowest: AppColors.neutral900,
    surfaceContainerLow: AppColors.neutral800,
    surfaceContainer: AppColors.neutral800,
    surfaceContainerHigh: AppColors.neutral700,
    surfaceContainerHighest: AppColors.neutral700,
    onSurfaceVariant: AppColors.neutral400,
    outline: AppColors.neutral600,
    outlineVariant: AppColors.neutral700,
    inverseSurface: AppColors.neutral50,
    onInverseSurface: AppColors.neutral900,
    inversePrimary: AppColors.brand700,
  );

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
    );

    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: scheme.outline),
          shape: const RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
