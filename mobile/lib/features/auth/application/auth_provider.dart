import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/data/user_profile.dart';

final authProvider = AsyncNotifierProvider<AuthController, UserProfile?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() {
    return ref.watch(authRepositoryProvider).restoreSession();
  }

  Future<UserProfile> login(String email, String password) async {
    final user = await ref.read(authRepositoryProvider).login(email, password);
    state = AsyncData(user);
    return user;
  }

  Future<UserProfile> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
  }) {
    return ref
        .read(authRepositoryProvider)
        .register(
          email: email,
          password: password,
          fullName: fullName,
          role: role,
          phone: phone,
        );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<UserProfile> updateAccessibilityPreferences(
    AccessibilityPreferences preferences,
  ) async {
    final user = await ref
        .read(authRepositoryProvider)
        .updateAccessibilityPreferences(preferences);
    state = AsyncData(user);
    return user;
  }

  void replaceUser(UserProfile user) {
    state = AsyncData(user);
  }
}
