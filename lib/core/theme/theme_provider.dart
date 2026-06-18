import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';

/// Holds the user's chosen [ThemeMode]. Starts on [ThemeMode.system].
///
/// Kept as a Riverpod [Notifier] so the theme can be driven from anywhere
/// (settings screen, a debug toggle, etc.) without plumbing callbacks.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;

  void toggle() {
    state = switch (state) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.system => ThemeMode.dark,
    };
  }
}

/// The current theme mode (system / light / dark).
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// The light [ThemeData]. A provider so it can later vary (e.g. brand override
/// per pool) without touching widgets.
final lightThemeProvider = Provider<ThemeData>((ref) => AppTheme.light);

/// The dark [ThemeData].
final darkThemeProvider = Provider<ThemeData>((ref) => AppTheme.dark);
