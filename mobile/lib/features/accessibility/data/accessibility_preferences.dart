enum AnnouncementFrequency {
  off('off'),
  once('once');

  const AnnouncementFrequency(this.apiValue);

  final String apiValue;

  static AnnouncementFrequency fromApiValue(Object? value) {
    return switch (value) {
      'off' => AnnouncementFrequency.off,
      'once' => AnnouncementFrequency.once,
      _ => throw FormatException('Unknown announcement frequency: $value'),
    };
  }
}

class AccessibilityPreferences {
  const AccessibilityPreferences({
    this.textScale = 1,
    this.highContrast = false,
    this.largeButtons = false,
    this.announcementFrequency = AnnouncementFrequency.off,
  });

  static const defaults = AccessibilityPreferences();

  final double textScale;
  final bool highContrast;
  final bool largeButtons;
  final AnnouncementFrequency announcementFrequency;

  factory AccessibilityPreferences.fromJson(Map<String, dynamic> json) {
    final textScale = json['text_scale'];
    final highContrast = json['high_contrast'];
    final largeButtons = json['large_buttons'];
    if (textScale is! num || highContrast is! bool || largeButtons is! bool) {
      throw const FormatException('Invalid accessibility preferences');
    }
    return AccessibilityPreferences(
      textScale: textScale.toDouble(),
      highContrast: highContrast,
      largeButtons: largeButtons,
      announcementFrequency: AnnouncementFrequency.fromApiValue(
        json['announcement_frequency'],
      ),
    );
  }

  Map<String, Object> toJson() => {
    'text_scale': textScale,
    'high_contrast': highContrast,
    'large_buttons': largeButtons,
    'announcement_frequency': announcementFrequency.apiValue,
  };

  AccessibilityPreferences copyWith({
    double? textScale,
    bool? highContrast,
    bool? largeButtons,
    AnnouncementFrequency? announcementFrequency,
  }) {
    return AccessibilityPreferences(
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      largeButtons: largeButtons ?? this.largeButtons,
      announcementFrequency:
          announcementFrequency ?? this.announcementFrequency,
    );
  }
}
