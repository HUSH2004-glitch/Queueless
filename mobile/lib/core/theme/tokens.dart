import 'package:flutter/material.dart';

/// User-selectable theme modes persisted locally in [SharedPreferences].
enum AppThemeMode {
  light('light'),
  dark('dark'),
  system('system'),
  minimal('minimal');

  const AppThemeMode(this.storageValue);

  final String storageValue;

  static AppThemeMode fromStorage(String? value) {
    return switch (value) {
      'light' => AppThemeMode.light,
      'dark' => AppThemeMode.dark,
      'system' => AppThemeMode.system,
      'minimal' => AppThemeMode.minimal,
      _ => AppThemeMode.system,
    };
  }
}

/// Resolved concrete visual mode after evaluating [AppThemeMode], platform
/// brightness, and accessibility high-contrast overrides.
enum ResolvedVisualMode { light, dark, minimal }

/// 4-point spacing scale used across all neumorphic layouts.
abstract final class NeuSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
  static const double s56 = 56;
}

/// Corner radii tokens for cards, buttons, controls, and pills.
abstract final class NeuRadii {
  static const double control = 12;
  static const double button = 16;
  static const double card = 20;
  static const double pill = 999;
}

/// Minimum interactive touch target dimensions.
abstract final class NeuTouchTargets {
  static const double standard = 48;
  static const double minimal = 56;
}

/// Bundled local font family identifiers (no runtime network downloads).
abstract final class NeuFonts {
  static const String ui = 'Inter';
  static const String mono = 'JetBrainsMono';
  static const String urdu = 'NotoNaskhArabic';
}

/// A foreground/background pair verified by the automated WCAG contrast suite.
@immutable
class ColorContrastPair {
  const ColorContrastPair({
    required this.name,
    required this.foreground,
    required this.background,
    this.minimumRatio = 4.5,
  });

  final String name;
  final Color foreground;
  final Color background;
  final double minimumRatio;
}

/// Functionalist Neumorphism design tokens attached as a [ThemeExtension].
@immutable
class QueuelessTokens extends ThemeExtension<QueuelessTokens> {
  const QueuelessTokens({
    required this.mode,
    required this.canvas,
    required this.surfaceRaised,
    required this.surfaceInset,
    required this.highlight,
    required this.lowlight,
    required this.border,
    required this.borderWidth,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.cta,
    required this.onCta,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.ledBg,
    required this.ledAmber,
    required this.ledMuted,
    required this.minTouchTarget,
    required this.minTextScale,
    this.reduceMotion = false,
  });

  final ResolvedVisualMode mode;
  final Color canvas;
  final Color surfaceRaised;
  final Color surfaceInset;
  final Color highlight;
  final Color lowlight;
  final Color border;
  final double borderWidth;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color cta;
  final Color onCta;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onDanger;
  final Color ledBg;
  final Color ledAmber;
  final Color ledMuted;
  final double minTouchTarget;
  final double minTextScale;
  final bool reduceMotion;

  bool get isMinimal => mode == ResolvedVisualMode.minimal;
  bool get isDark => mode == ResolvedVisualMode.dark;

  /// Light neumorphic tokens.
  ///
  /// Accent, success, warning, danger, and CTA are tuned just enough from raw
  /// starting shades so every foreground/background pair clears WCAG AA (4.5:1)
  /// on both `#EFECE6` canvas and `#E5E1D9` inset wells.
  static const light = QueuelessTokens(
    mode: ResolvedVisualMode.light,
    canvas: Color(0xFFEFECE6),
    surfaceRaised: Color(0xFFEFECE6),
    surfaceInset: Color(0xFFE5E1D9),
    highlight: Color(0xFFFFFFFF),
    lowlight: Color(0xFFCBC5BA),
    border: Color(0xFFD6D0C5),
    borderWidth: 0,
    text: Color(0xFF1F2328),
    muted: Color(0xFF5A6068),
    accent: Color(0xFF076D60),
    onAccent: Color(0xFFFFFFFF),
    cta: Color(0xFFAD3607),
    onCta: Color(0xFFFFFFFF),
    success: Color(0xFF0E6F31),
    warning: Color(0xFF9A4707),
    danger: Color(0xFFB91C1C),
    onDanger: Color(0xFFFFFFFF),
    ledBg: Color(0xFF1A120A),
    ledAmber: Color(0xFFFBBF24),
    ledMuted: Color(0xFFF59E0B),
    minTouchTarget: NeuTouchTargets.standard,
    minTextScale: 1.0,
  );

  /// Dark neumorphic tokens.
  static const dark = QueuelessTokens(
    mode: ResolvedVisualMode.dark,
    canvas: Color(0xFF1D2128),
    surfaceRaised: Color(0xFF1D2128),
    surfaceInset: Color(0xFF171A20),
    highlight: Color(0xFF2A303A),
    lowlight: Color(0xFF14171C),
    border: Color(0xFF2D333E),
    borderWidth: 0,
    text: Color(0xFFE8ECF1),
    muted: Color(0xFFA3ACB8),
    accent: Color(0xFF34D399),
    onAccent: Color(0xFF0B1F17),
    cta: Color(0xFFFB923C),
    onCta: Color(0xFF14171C),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    onDanger: Color(0xFF14171C),
    ledBg: Color(0xFF1A120A),
    ledAmber: Color(0xFFFBBF24),
    ledMuted: Color(0xFFF59E0B),
    minTouchTarget: NeuTouchTargets.standard,
    minTextScale: 1.0,
  );

  /// High-contrast Minimal mode tokens: flat surfaces, 1.5px solid borders,
  /// zero shadows/gradients/glow, 56dp targets, and >= 1.15x text scaling.
  static const minimal = QueuelessTokens(
    mode: ResolvedVisualMode.minimal,
    canvas: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceInset: Color(0xFFF3F4F6),
    highlight: Color(0xFFFFFFFF),
    lowlight: Color(0xFFFFFFFF),
    border: Color(0xFF111827),
    borderWidth: 1.5,
    text: Color(0xFF000000),
    muted: Color(0xFF374151),
    accent: Color(0xFF065F54),
    onAccent: Color(0xFFFFFFFF),
    cta: Color(0xFF9A2E04),
    onCta: Color(0xFFFFFFFF),
    success: Color(0xFF0A5C28),
    warning: Color(0xFF7C3804),
    danger: Color(0xFF991B1B),
    onDanger: Color(0xFFFFFFFF),
    ledBg: Color(0xFF000000),
    ledAmber: Color(0xFFFFD147),
    ledMuted: Color(0xFFFBBF24),
    minTouchTarget: NeuTouchTargets.minimal,
    minTextScale: 1.15,
  );

  static QueuelessTokens forMode(ResolvedVisualMode mode) {
    return switch (mode) {
      ResolvedVisualMode.light => light,
      ResolvedVisualMode.dark => dark,
      ResolvedVisualMode.minimal => minimal,
    };
  }

  /// Reads [QueuelessTokens] from the nearest [Theme], falling back to [light].
  static QueuelessTokens of(BuildContext context) {
    return Theme.of(context).extension<QueuelessTokens>() ?? light;
  }

  /// All foreground/background pairs for contrast ratio verification.
  List<ColorContrastPair> get contrastPairs => [
    ColorContrastPair(
      name: 'text on canvas',
      foreground: text,
      background: canvas,
    ),
    ColorContrastPair(
      name: 'text on surfaceRaised',
      foreground: text,
      background: surfaceRaised,
    ),
    ColorContrastPair(
      name: 'text on surfaceInset',
      foreground: text,
      background: surfaceInset,
    ),
    ColorContrastPair(
      name: 'muted on canvas',
      foreground: muted,
      background: canvas,
    ),
    ColorContrastPair(
      name: 'muted on surfaceRaised',
      foreground: muted,
      background: surfaceRaised,
    ),
    ColorContrastPair(
      name: 'muted on surfaceInset',
      foreground: muted,
      background: surfaceInset,
    ),
    ColorContrastPair(
      name: 'accent on canvas',
      foreground: accent,
      background: canvas,
    ),
    ColorContrastPair(
      name: 'accent on surfaceInset',
      foreground: accent,
      background: surfaceInset,
    ),
    ColorContrastPair(
      name: 'success on canvas',
      foreground: success,
      background: canvas,
    ),
    ColorContrastPair(
      name: 'success on surfaceInset',
      foreground: success,
      background: surfaceInset,
    ),
    ColorContrastPair(
      name: 'warning on canvas',
      foreground: warning,
      background: canvas,
    ),
    ColorContrastPair(
      name: 'warning on surfaceInset',
      foreground: warning,
      background: surfaceInset,
    ),
    ColorContrastPair(
      name: 'danger on canvas',
      foreground: danger,
      background: canvas,
    ),
    ColorContrastPair(
      name: 'danger on surfaceInset',
      foreground: danger,
      background: surfaceInset,
    ),
    ColorContrastPair(
      name: 'cta on canvas',
      foreground: cta,
      background: canvas,
    ),
    ColorContrastPair(
      name: 'cta on surfaceInset',
      foreground: cta,
      background: surfaceInset,
    ),
    ColorContrastPair(
      name: 'onAccent on accent',
      foreground: onAccent,
      background: accent,
    ),
    ColorContrastPair(
      name: 'onDanger on danger',
      foreground: onDanger,
      background: danger,
    ),
    ColorContrastPair(name: 'onCta on cta', foreground: onCta, background: cta),
    ColorContrastPair(
      name: 'ledAmber on ledBg',
      foreground: ledAmber,
      background: ledBg,
    ),
    ColorContrastPair(
      name: 'ledMuted on ledBg',
      foreground: ledMuted,
      background: ledBg,
    ),
    if (isMinimal)
      ColorContrastPair(
        name: 'border on canvas (UI shape)',
        foreground: border,
        background: canvas,
        minimumRatio: 3.0,
      ),
    if (isMinimal)
      ColorContrastPair(
        name: 'border on surfaceInset (UI shape)',
        foreground: border,
        background: surfaceInset,
        minimumRatio: 3.0,
      ),
  ];

  @override
  QueuelessTokens copyWith({
    ResolvedVisualMode? mode,
    Color? canvas,
    Color? surfaceRaised,
    Color? surfaceInset,
    Color? highlight,
    Color? lowlight,
    Color? border,
    double? borderWidth,
    Color? text,
    Color? muted,
    Color? accent,
    Color? onAccent,
    Color? cta,
    Color? onCta,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? ledBg,
    Color? ledAmber,
    Color? ledMuted,
    double? minTouchTarget,
    double? minTextScale,
    bool? reduceMotion,
  }) {
    return QueuelessTokens(
      mode: mode ?? this.mode,
      canvas: canvas ?? this.canvas,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceInset: surfaceInset ?? this.surfaceInset,
      highlight: highlight ?? this.highlight,
      lowlight: lowlight ?? this.lowlight,
      border: border ?? this.border,
      borderWidth: borderWidth ?? this.borderWidth,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      cta: cta ?? this.cta,
      onCta: onCta ?? this.onCta,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      ledBg: ledBg ?? this.ledBg,
      ledAmber: ledAmber ?? this.ledAmber,
      ledMuted: ledMuted ?? this.ledMuted,
      minTouchTarget: minTouchTarget ?? this.minTouchTarget,
      minTextScale: minTextScale ?? this.minTextScale,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }

  @override
  QueuelessTokens lerp(ThemeExtension<QueuelessTokens>? other, double t) {
    if (other is! QueuelessTokens) return this;
    return QueuelessTokens(
      mode: t < 0.5 ? mode : other.mode,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceInset: Color.lerp(surfaceInset, other.surfaceInset, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      lowlight: Color.lerp(lowlight, other.lowlight, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderWidth: t < 0.5 ? borderWidth : other.borderWidth,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      cta: Color.lerp(cta, other.cta, t)!,
      onCta: Color.lerp(onCta, other.onCta, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      ledBg: Color.lerp(ledBg, other.ledBg, t)!,
      ledAmber: Color.lerp(ledAmber, other.ledAmber, t)!,
      ledMuted: Color.lerp(ledMuted, other.ledMuted, t)!,
      minTouchTarget: t < 0.5 ? minTouchTarget : other.minTouchTarget,
      minTextScale: t < 0.5 ? minTextScale : other.minTextScale,
    );
  }
}
