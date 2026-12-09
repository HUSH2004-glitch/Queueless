class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.language,
    required this.isActive,
    this.phone,
  });

  final String id;
  final String email;
  final String fullName;
  final String role;
  final String language;
  final bool isActive;
  final String? phone;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: json['role'] as String,
      language: json['language'] as String,
      isActive: json['is_active'] as bool,
      phone: json['phone'] as String?,
    );
  }
}
