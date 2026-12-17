import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ApiProfileRepository(ref.watch(apiClientProvider));
});

abstract interface class ProfileRepository {
  Future<UserPreferences> getPreferences();
  Future<UserPreferences> updatePreferences(UserPreferences preferences);
  Future<UserProfile> updateProfile({required String fullName, String? phone});
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._api);

  final ApiClient _api;

  @override
  Future<UserPreferences> getPreferences() async {
    final json = await _api.get('users/me/preferences');
    return UserPreferences.fromJson(json);
  }

  @override
  Future<UserPreferences> updatePreferences(UserPreferences preferences) async {
    final json = await _api.put(
      'users/me/preferences',
      data: preferences.toApiJson(),
    );
    return UserPreferences.fromJson(
      json,
      urduNumerals: preferences.urduNumerals,
    );
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    String? phone,
  }) async {
    final trimmedPhone = phone?.trim();
    final json = await _api.patch(
      'users/me',
      data: {
        'full_name': fullName.trim(),
        'phone': (trimmedPhone == null || trimmedPhone.isEmpty)
            ? null
            : trimmedPhone,
      },
    );
    return UserProfile.fromJson(json);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.post(
      'users/me/change-password',
      data: {'current_password': currentPassword, 'new_password': newPassword},
    );
  }
}
