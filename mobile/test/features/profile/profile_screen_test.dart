import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/profile/data/profile_repository.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';
import 'package:mobile/features/profile/presentation/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../customer/fakes.dart';

class _FakeProfileRepository implements ProfileRepository {
  UserPreferences preferences = UserPreferences.defaults;
  String? savedFullName;
  String? savedPhone;

  @override
  Future<UserPreferences> getPreferences() async => preferences;

  @override
  Future<UserPreferences> updatePreferences(UserPreferences next) async {
    preferences = next;
    return preferences;
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    String? phone,
  }) async {
    savedFullName = fullName;
    savedPhone = phone;
    return UserProfile(
      id: 'customer-1',
      email: 'customer@example.com',
      fullName: fullName,
      phone: phone,
      role: 'CUSTOMER',
      language: 'en',
      isActive: true,
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}
}

class _PendingAuthRepo extends FakeCustomerAuthRepository {
  _PendingAuthRepo(this._completer);
  final Completer<UserProfile?> _completer;

  @override
  Future<UserProfile?> restoreSession() => _completer.future;
}

class _FailingAuthRepo extends FakeCustomerAuthRepository {
  @override
  Future<UserProfile?> restoreSession() async => throw StateError('offline');
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ProfileScreen shows loading, error, and success states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Loading state
    final completer = Completer<UserProfile?>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_PendingAuthRepo(completer)),
          profileRepositoryProvider.overrideWithValue(_FakeProfileRepository()),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // 2. Error state
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FailingAuthRepo()),
          profileRepositoryProvider.overrideWithValue(_FakeProfileRepository()),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);

    // 3. Success state + save profile + toggle minimal mode
    final profileRepo = _FakeProfileRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeCustomerAuthRepository(),
          ),
          profileRepositoryProvider.overrideWithValue(profileRepo),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Customer'), findsWidgets);
    expect(find.text('customer@example.com'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('profileFullNameField')),
      'Ayesha Khan',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('saveProfileButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('saveProfileButton')));
    await tester.tap(find.byKey(const Key('saveProfileButton')));
    await tester.pumpAndSettle();
    expect(profileRepo.savedFullName, 'Ayesha Khan');

    await tester.scrollUntilVisible(
      find.byKey(const Key('minimalModeSwitch')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('minimalModeSwitch')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('minimalModeSwitch')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(profileRepo.preferences.minimalMode, isTrue);
  });

  testWidgets('reminder switch and time chips persist through profile preferences', (tester) async {
    final profileRepo = _FakeProfileRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeCustomerAuthRepository()),
          profileRepositoryProvider.overrideWithValue(profileRepo),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('remindersEnabledSwitch')), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.descendant(of: find.byKey(const Key('remindersEnabledSwitch')), matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    expect(profileRepo.preferences.remindersEnabled, isFalse);
    await tester.scrollUntilVisible(find.byKey(const Key('reminder-minutes-15')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('reminder-minutes-15')), findsOneWidget);
  });
}
