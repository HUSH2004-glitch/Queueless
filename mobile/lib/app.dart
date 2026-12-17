import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/language_provider.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/theme_controller.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/profile/application/profile_preferences_provider.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';

class QueueLessApp extends ConsumerWidget {
  const QueueLessApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authProvider, (previous, next) {
      final user = next.asData?.value;
      if (user != null) {
        ref.read(languageProvider.notifier).syncFromServer(user.language);
      }
    });

    final user = ref.watch(authProvider).asData?.value;
    final accessibility =
        user?.accessibilityPreferences ?? AccessibilityPreferences.defaults;
    final profilePrefs =
        ref.watch(profilePreferencesProvider).asData?.value ??
        UserPreferences.defaults;
    final locale =
        ref.watch(languageProvider).asData?.value ?? const Locale('en');
    final appThemeMode =
        ref.watch(themeControllerProvider).asData?.value ?? AppThemeMode.system;
    final router = ref.watch(appRouterProvider);

    final effectiveHighContrast =
        accessibility.highContrast || profilePrefs.highContrast;
    final effectiveLargeButtons =
        accessibility.largeButtons || profilePrefs.largeButtons;
    final effectiveReduceMotion = profilePrefs.reduceMotion;
    final effectiveScale = math.max(
      accessibility.textScale,
      profilePrefs.textScale,
    );

    final forceMinimal =
        effectiveHighContrast ||
        profilePrefs.minimalMode ||
        appThemeMode == AppThemeMode.minimal;
    final materialThemeMode = forceMinimal
        ? ThemeMode.light
        : switch (appThemeMode) {
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
            AppThemeMode.system => ThemeMode.system,
            AppThemeMode.minimal => ThemeMode.light,
          };

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      themeMode: materialThemeMode,
      theme: buildAppTheme(
        mode: forceMinimal ? AppThemeMode.minimal : AppThemeMode.light,
        platformBrightness: Brightness.light,
        highContrast: effectiveHighContrast,
        largeButtons: effectiveLargeButtons,
        reduceMotion: effectiveReduceMotion,
        locale: locale,
      ),
      darkTheme: buildAppTheme(
        mode: forceMinimal ? AppThemeMode.minimal : AppThemeMode.dark,
        platformBrightness: Brightness.dark,
        highContrast: effectiveHighContrast,
        largeButtons: effectiveLargeButtons,
        reduceMotion: effectiveReduceMotion,
        locale: locale,
      ),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final tokens = QueuelessTokens.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: effectiveTextScaler(
              media,
              userScale: effectiveScale,
              tokens: tokens,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
