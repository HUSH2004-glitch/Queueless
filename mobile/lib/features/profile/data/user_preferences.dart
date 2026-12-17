import 'package:mobile/core/theme/tokens.dart';

/// Persisted display, accessibility, and voice preferences returned by
/// `GET /api/v1/users/me/preferences` and saved via `PUT /api/v1/users/me/preferences`.
class UserPreferences {
  const UserPreferences({
    this.theme = 'system',
    this.minimalMode = false,
    this.textScale = 1.0,
    this.highContrast = false,
    this.largeButtons = false,
    this.reduceMotion = false,
    this.voiceEnabled = false,
    this.voiceFrequency = 'off',
    this.urduNumerals = false,
  });

  static const defaults = UserPreferences();

  final String theme;
  final bool minimalMode;
  final double textScale;
  final bool highContrast;
  final bool largeButtons;
  final bool reduceMotion;
  final bool voiceEnabled;
  final String voiceFrequency;

  /// Local display option for rendering Urdu-Indic digits (`۰-۹`) when Urdu
  /// is active.
  final bool urduNumerals;

  AppThemeMode get resolvedAppThemeMode {
    if (minimalMode) return AppThemeMode.minimal;
    return AppThemeMode.fromStorage(theme);
  }

  factory UserPreferences.fromJson(
    Map<String, dynamic> json, {
    bool urduNumerals = false,
  }) {
    return UserPreferences(
      theme: (json['theme'] as String?) ?? 'system',
      minimalMode: (json['minimal_mode'] as bool?) ?? false,
      textScale: ((json['text_scale'] as num?) ?? 1.0).toDouble(),
      highContrast: (json['high_contrast'] as bool?) ?? false,
      largeButtons: (json['large_buttons'] as bool?) ?? false,
      reduceMotion: (json['reduce_motion'] as bool?) ?? false,
      voiceEnabled: (json['voice_enabled'] as bool?) ?? false,
      voiceFrequency: (json['voice_frequency'] as String?) ?? 'off',
      urduNumerals: urduNumerals,
    );
  }

  Map<String, Object> toApiJson() => {
    'theme': theme,
    'minimal_mode': minimalMode,
    'text_scale': double.parse(textScale.toStringAsFixed(2)),
    'high_contrast': highContrast,
    'large_buttons': largeButtons,
    'reduce_motion': reduceMotion,
    'voice_enabled': voiceEnabled,
    'voice_frequency': voiceFrequency,
  };

  UserPreferences copyWith({
    String? theme,
    bool? minimalMode,
    double? textScale,
    bool? highContrast,
    bool? largeButtons,
    bool? reduceMotion,
    bool? voiceEnabled,
    String? voiceFrequency,
    bool? urduNumerals,
  }) {
    return UserPreferences(
      theme: theme ?? this.theme,
      minimalMode: minimalMode ?? this.minimalMode,
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      largeButtons: largeButtons ?? this.largeButtons,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      voiceFrequency: voiceFrequency ?? this.voiceFrequency,
      urduNumerals: urduNumerals ?? this.urduNumerals,
    );
  }
}
