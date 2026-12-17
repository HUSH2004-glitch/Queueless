import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/theme_controller.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/profile/data/profile_repository.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

const urduNumeralsStorageKey = 'urdu_numerals_enabled';
const localPreferencesStorageKey = 'local_user_preferences';

enum SaveFeedbackStatus { idle, saving, saved, error }

class SaveFeedbackController extends Notifier<SaveFeedbackStatus> {
  @override
  SaveFeedbackStatus build() => SaveFeedbackStatus.idle;

  void setStatus(SaveFeedbackStatus status) => state = status;
}

final preferencesSaveStatusProvider =
    NotifierProvider<SaveFeedbackController, SaveFeedbackStatus>(
      SaveFeedbackController.new,
    );

final profilePreferencesProvider =
    AsyncNotifierProvider<ProfilePreferencesController, UserPreferences>(
      ProfilePreferencesController.new,
    );

class ProfilePreferencesController extends AsyncNotifier<UserPreferences> {
  @override
  Future<UserPreferences> build() async {
    final prefsStorage = await SharedPreferences.getInstance();
    final urduNumerals = prefsStorage.getBool(urduNumeralsStorageKey) ?? false;
    final localJson = prefsStorage.getString(localPreferencesStorageKey);
    final local = localJson == null
        ? UserPreferences.defaults.copyWith(urduNumerals: urduNumerals)
        : UserPreferences.fromJson(
            jsonDecode(localJson) as Map<String, dynamic>,
            urduNumerals: urduNumerals,
          );
    final user = ref.watch(authProvider).asData?.value;
    if (user == null) {
      await _syncThemeController(local);
      return local;
    }

    try {
      final remote = await ref.read(profileRepositoryProvider).getPreferences();
      final merged = localJson != null
          ? await ref
                .read(profileRepositoryProvider)
                .updatePreferences(local.copyWith(urduNumerals: urduNumerals))
          : remote.copyWith(urduNumerals: urduNumerals);
      await _syncThemeController(merged);
      return merged;
    } catch (_) {
      return UserPreferences.defaults.copyWith(urduNumerals: urduNumerals);
    }
  }

  Future<void> _syncThemeController(UserPreferences prefs) async {
    final targetMode = prefs.minimalMode
        ? AppThemeMode.minimal
        : AppThemeMode.fromStorage(prefs.theme);
    await ref.read(themeControllerProvider.notifier).setMode(targetMode);
  }

  /// Applies [next] immediately to local UI state and persists it via
  /// `PUT /api/v1/users/me/preferences`.
  Future<void> updatePreferences(UserPreferences next) async {
    final previous = state.asData?.value ?? UserPreferences.defaults;
    state = AsyncData(next);
    ref
        .read(preferencesSaveStatusProvider.notifier)
        .setStatus(SaveFeedbackStatus.saving);
    await _syncThemeController(next);
    final storage = await SharedPreferences.getInstance();
    await storage.setString(
      localPreferencesStorageKey,
      jsonEncode(next.toLocalJson()),
    );

    if (next.urduNumerals != previous.urduNumerals) {
      await storage.setBool(urduNumeralsStorageKey, next.urduNumerals);
    }

    final user = ref.read(authProvider).asData?.value;
    if (user == null) {
      ref
          .read(preferencesSaveStatusProvider.notifier)
          .setStatus(SaveFeedbackStatus.saved);
      return;
    }

    try {
      final saved = await ref
          .read(profileRepositoryProvider)
          .updatePreferences(next);
      state = AsyncData(saved);
      ref
          .read(preferencesSaveStatusProvider.notifier)
          .setStatus(SaveFeedbackStatus.saved);
    } catch (_) {
      state = AsyncData(previous);
      await _syncThemeController(previous);
      ref
          .read(preferencesSaveStatusProvider.notifier)
          .setStatus(SaveFeedbackStatus.error);
    }
  }

  Future<void> setUrduNumerals(bool enabled) async {
    final current = state.asData?.value ?? UserPreferences.defaults;
    final next = current.copyWith(urduNumerals: enabled);
    state = AsyncData(next);
    final storage = await SharedPreferences.getInstance();
    await storage.setBool(urduNumeralsStorageKey, enabled);
    ref
        .read(preferencesSaveStatusProvider.notifier)
        .setStatus(SaveFeedbackStatus.saved);
  }
}
