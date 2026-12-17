import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/auth/data/user_profile.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ApiAuthRepository(
    api: ref.watch(apiClientProvider),
    tokens: ref.watch(tokenStorageProvider),
  );
});

abstract interface class AuthRepository {
  Future<UserProfile?> restoreSession();
  Future<UserProfile> login(String email, String password);
  Future<UserProfile> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
  });
  Future<UserProfile> updateLanguage(String language);
  Future<UserProfile> updateAccessibilityPreferences(
    AccessibilityPreferences preferences,
  );
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository({
    required ApiClient api,
    required TokenStorage tokens,
  }) : _apiClient = api,
       _tokenStorage = tokens;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  @override
  Future<UserProfile?> restoreSession() async {
    final token = await _tokenStorage.read();
    if (token == null || token.isEmpty) return null;

    try {
      return UserProfile.fromJson(await _apiClient.get('users/me'));
    } on ApiException catch (error) {
      if (error.kind != ApiFailureKind.unauthorized) rethrow;
      await _tokenStorage.delete();
      return null;
    }
  }

  @override
  Future<UserProfile> login(String email, String password) async {
    final response = await _apiClient.post(
      'auth/login',
      data: {'email': email.trim(), 'password': password},
    );
    final token = response['access_token'];
    final userData = response['user'];
    if (token is! String || userData is! Map<String, dynamic>) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    final user = UserProfile.fromJson(userData);
    await _tokenStorage.write(token);
    return user;
  }

  @override
  Future<UserProfile> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
  }) async {
    final response = await _apiClient.post(
      'auth/register',
      data: {
        'email': email.trim(),
        'password': password,
        'full_name': fullName.trim(),
        'role': role,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      },
    );
    return UserProfile.fromJson(response);
  }

  @override
  Future<UserProfile> updateLanguage(String language) async {
    final response = await _apiClient.patch(
      'users/me',
      data: {'language': language},
    );
    return UserProfile.fromJson(response);
  }

  @override
  Future<UserProfile> updateAccessibilityPreferences(
    AccessibilityPreferences preferences,
  ) async {
    final response = await _apiClient.patch(
      'users/me',
      data: {'accessibility_preferences': preferences.toJson()},
    );
    return UserProfile.fromJson(response);
  }

  @override
  Future<void> logout() => _tokenStorage.delete();
}
