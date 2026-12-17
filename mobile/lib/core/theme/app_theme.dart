import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/theme_controller.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Builds the application [ThemeData] for the requested [AppThemeMode],
/// platform brightness, accessibility overrides, and active [Locale].
ThemeData buildAppTheme({
  AppThemeMode mode = AppThemeMode.light,
  Brightness platformBrightness = Brightness.light,
  bool highContrast = false,
  bool largeButtons = false,
  bool reduceMotion = false,
  Locale? locale,
}) {
  final resolvedMode = resolveVisualMode(
    mode,
    platformBrightness,
    highContrast: highContrast,
  );
  final tokens = QueuelessTokens.forMode(resolvedMode).copyWith(
    reduceMotion: reduceMotion || resolvedMode == ResolvedVisualMode.minimal,
  );
  final isUrdu = locale?.languageCode == 'ur';
  final primaryFont = isUrdu ? NeuFonts.urdu : NeuFonts.ui;
  final fallbackFonts = isUrdu
      ? const [NeuFonts.ui, NeuFonts.mono]
      : const [NeuFonts.urdu, NeuFonts.mono];

  final brightness = resolvedMode == ResolvedVisualMode.dark
      ? Brightness.dark
      : Brightness.light;
  final minTargetHeight = (largeButtons || tokens.isMinimal)
      ? NeuTouchTargets.minimal
      : tokens.minTouchTarget;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: tokens.accent,
    onPrimary: tokens.onAccent,
    secondary: tokens.cta,
    onSecondary: tokens.onCta,
    error: tokens.danger,
    onError: tokens.onDanger,
    surface: tokens.surfaceRaised,
    onSurface: tokens.text,
    surfaceContainerHighest: tokens.surfaceInset,
    onSurfaceVariant: tokens.muted,
    outline: tokens.border,
  );

  TextStyle withAppFonts(TextStyle style) => style.copyWith(
    fontFamily: primaryFont,
    fontFamilyFallback: fallbackFonts,
  );

  final baseTextTheme = ThemeData(brightness: brightness).textTheme;
  final textTheme = baseTextTheme
      .copyWith(
        headlineMedium: withAppFonts(
          TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: tokens.text,
            height: 1.25,
          ),
        ),
        titleLarge: withAppFonts(
          TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: tokens.text,
            height: 1.3,
          ),
        ),
        titleMedium: withAppFonts(
          TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: tokens.text,
            height: 1.35,
          ),
        ),
        bodyLarge: withAppFonts(
          TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: tokens.text,
            height: 1.45,
          ),
        ),
        bodyMedium: withAppFonts(
          TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: tokens.text,
            height: 1.45,
          ),
        ),
        bodySmall: withAppFonts(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: tokens.muted,
            height: 1.4,
          ),
        ),
        labelLarge: withAppFonts(
          TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: tokens.text,
          ),
        ),
        labelMedium: withAppFonts(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: tokens.muted,
          ),
        ),
      )
      .apply(bodyColor: tokens.text, displayColor: tokens.text);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: tokens.canvas,
    fontFamily: primaryFont,
    fontFamilyFallback: fallbackFonts,
    textTheme: textTheme,
    extensions: [tokens],
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.canvas,
      foregroundColor: tokens.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: tokens.surfaceRaised,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NeuRadii.card),
        side: tokens.isMinimal
            ? BorderSide(color: tokens.border, width: tokens.borderWidth)
            : BorderSide.none,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.surfaceInset,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NeuRadii.button),
        borderSide: tokens.isMinimal
            ? BorderSide(color: tokens.border, width: tokens.borderWidth)
            : BorderSide(color: tokens.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NeuRadii.button),
        borderSide: tokens.isMinimal
            ? BorderSide(color: tokens.border, width: tokens.borderWidth)
            : BorderSide(color: tokens.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NeuRadii.button),
        borderSide: BorderSide(color: tokens.accent, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(minTargetHeight),
        backgroundColor: tokens.accent,
        foregroundColor: tokens.onAccent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NeuRadii.button),
          side: tokens.isMinimal
              ? BorderSide(color: tokens.border, width: tokens.borderWidth)
              : BorderSide.none,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size.fromHeight(minTargetHeight),
        foregroundColor: tokens.text,
        side: BorderSide(
          color: tokens.isMinimal ? tokens.border : tokens.muted,
          width: tokens.isMinimal ? tokens.borderWidth : 1.2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NeuRadii.button),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: tokens.surfaceRaised,
      elevation: 0,
      indicatorColor: tokens.surfaceInset,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return withAppFonts(
          TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? tokens.accent : tokens.muted,
          ),
        );
      }),
    ),
    dividerTheme: DividerThemeData(
      color: tokens.isMinimal ? tokens.border : tokens.lowlight,
      thickness: tokens.isMinimal ? 1.5 : 1,
    ),
  );
}

/// Computes the effective [TextScaler], guaranteeing `>= 1.15` in Minimal mode.
TextScaler effectiveTextScaler(
  MediaQueryData media, {
  required double userScale,
  required QueuelessTokens tokens,
}) {
  final systemScale = media.textScaler.scale(1);
  final resolved = math.max(
    math.max(systemScale, userScale),
    tokens.minTextScale,
  );
  return TextScaler.linear(resolved);
}
