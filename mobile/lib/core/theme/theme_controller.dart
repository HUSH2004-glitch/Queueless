import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

const themeModeStorageKey = 'app_theme_mode';

/// Manages the persisted [AppThemeMode] (`light`, `dark`, `system`, `minimal`)
/// in `SharedPreferences` and applies theme updates immediately.
final themeControllerProvider =
    AsyncNotifierProvider<ThemeController, AppThemeMode>(ThemeController.new);

class ThemeController extends AsyncNotifier<AppThemeMode> {
  @override
  Future<AppThemeMode> build() async {
    final preferences = await SharedPreferences.getInstance();
    return AppThemeMode.fromStorage(preferences.getString(themeModeStorageKey));
  }

  /// Persists and immediately applies [mode].
  Future<void> setMode(AppThemeMode mode) async {
    state = AsyncData(mode);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(themeModeStorageKey, mode.storageValue);
  }

  /// Toggles between [AppThemeMode.light] and [AppThemeMode.dark] using the
  /// sun/moon switch, resolving [AppThemeMode.system] via [platformBrightness].
  Future<void> toggleLightDark(Brightness platformBrightness) async {
    final current = state.asData?.value ?? AppThemeMode.system;
    final currentlyDark = switch (current) {
      AppThemeMode.dark => true,
      AppThemeMode.light => false,
      AppThemeMode.minimal => false,
      AppThemeMode.system => platformBrightness == Brightness.dark,
    };
    await setMode(currentlyDark ? AppThemeMode.light : AppThemeMode.dark);
  }
}

/// Resolves [AppThemeMode] plus optional accessibility [highContrast] override
/// into one of the three concrete visual modes ([light], [dark], [minimal]).
ResolvedVisualMode resolveVisualMode(
  AppThemeMode mode,
  Brightness platformBrightness, {
  bool highContrast = false,
}) {
  if (highContrast || mode == AppThemeMode.minimal) {
    return ResolvedVisualMode.minimal;
  }
  return switch (mode) {
    AppThemeMode.light => ResolvedVisualMode.light,
    AppThemeMode.dark => ResolvedVisualMode.dark,
    AppThemeMode.system =>
      platformBrightness == Brightness.dark
          ? ResolvedVisualMode.dark
          : ResolvedVisualMode.light,
    AppThemeMode.minimal => ResolvedVisualMode.minimal,
  };
}
