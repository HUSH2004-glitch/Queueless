import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({AccessibilityPreferences? preferences})
    : user = _user(preferences ?? AccessibilityPreferences.defaults);

  UserProfile user;
  AccessibilityPreferences? savedPreferences;

  static UserProfile _user(AccessibilityPreferences preferences) {
    return UserProfile(
      id: 'user-1',
      email: 'person@example.com',
      fullName: 'Test User',
      role: 'CUSTOMER',
      language: 'en',
      isActive: true,
      accessibilityPreferences: preferences,
    );
  }

  @override
  Future<UserProfile?> restoreSession() async => user;

  @override
  Future<UserProfile> login(String email, String password) async => user;

  @override
  Future<UserProfile> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
  }) async => user;

  @override
  Future<UserProfile> updateLanguage(String language) async {
    user = UserProfile(
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      role: user.role,
      language: language,
      isActive: user.isActive,
      accessibilityPreferences: user.accessibilityPreferences,
    );
    return user;
  }

  @override
  Future<UserProfile> updateAccessibilityPreferences(
    AccessibilityPreferences preferences,
  ) async {
    savedPreferences = preferences;
    user = _user(preferences);
    return user;
  }

  @override
  Future<void> logout() async {}
}

Widget _settingsApp(
  _FakeAuthRepository repository, {
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const AccessibilitySettingsScreen(),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('saves account preferences and provides semantic controls', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final repository = _FakeAuthRepository(
      preferences: const AccessibilityPreferences(textScale: 1.25),
    );
    await tester.pumpWidget(_settingsApp(repository));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Text size'), findsWidgets);
    expect(find.text('125%'), findsOneWidget);
    final sliderRect = tester.getRect(
      find.byKey(const Key('accessibility-text-scale')),
    );
    await tester.tapAt(Offset(sliderRect.right - 12, sliderRect.center.dy));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('accessibility-high-contrast')),
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('accessibility-high-contrast')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    await tester.ensureVisible(
      find.byKey(const Key('accessibility-large-buttons')),
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('accessibility-large-buttons')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widgetList<Switch>(find.byType(Switch)).first.value, isTrue);
    expect(tester.widgetList<Switch>(find.byType(Switch)).last.value, isTrue);
    await tester.ensureVisible(
      find.byKey(const Key('accessibility-announcement-frequency')),
    );
    await tester.tap(
      find.byKey(const Key('accessibility-announcement-frequency')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Once when I am called').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('save-accessibility-settings')),
    );
    await tester.tap(find.byKey(const Key('save-accessibility-settings')));
    await tester.pumpAndSettle();

    expect(repository.savedPreferences, isNotNull);
    expect(repository.savedPreferences!.textScale, 2);
    expect(repository.savedPreferences!.highContrast, isTrue);
    expect(repository.savedPreferences!.largeButtons, isTrue);
    expect(
      repository.savedPreferences!.announcementFrequency,
      AnnouncementFrequency.once,
    );
    semantics.dispose();
  });

  testWidgets('accessibility settings render in Urdu RTL', (tester) async {
    final repository = _FakeAuthRepository();
    await tester.pumpWidget(
      _settingsApp(repository, locale: const Locale('ur')),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(AccessibilitySettingsScreen));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('رسائی کی سہولتیں'), findsOneWidget);
    expect(find.text('زیادہ واضح تضاد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
