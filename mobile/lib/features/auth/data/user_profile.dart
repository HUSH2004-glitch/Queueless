import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.language,
    required this.isActive,
    this.phone,
    this.accessibilityPreferences = AccessibilityPreferences.defaults,
  });

  final String id;
  final String email;
  final String fullName;
  final String role;
  final String language;
  final bool isActive;
  final String? phone;
  final AccessibilityPreferences accessibilityPreferences;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: json['role'] as String,
      language: json['language'] as String,
      isActive: json['is_active'] as bool,
      phone: json['phone'] as String?,
      accessibilityPreferences: json['accessibility_preferences'] == null
          ? AccessibilityPreferences.defaults
          : AccessibilityPreferences.fromJson(
              json['accessibility_preferences'] as Map<String, dynamic>,
            ),
    );
  }
}
