import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final languageProvider = AsyncNotifierProvider<LanguageController, Locale>(
  LanguageController.new,
);

class LanguageController extends AsyncNotifier<Locale> {
  Locale? _serverLocale;

  @override
  Future<Locale> build() async {
    final preferences = await SharedPreferences.getInstance();
    return _serverLocale ??
        Locale(preferences.getString('languageCode') ?? 'en');
  }

  Future<void> setLocale(Locale locale, {required bool updateProfile}) async {
    if (updateProfile) {
      final user = await ref
          .read(authRepositoryProvider)
          .updateLanguage(locale.languageCode);
      ref.read(authProvider.notifier).replaceUser(user);
      _serverLocale = locale;
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('languageCode', locale.languageCode);
    state = AsyncData(locale);
  }

  void syncFromServer(String languageCode) {
    final locale = Locale(languageCode);
    _serverLocale = locale;
    state = AsyncData(locale);
  }
}
