import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/home/presentation/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.restoredUser});

  final UserProfile? restoredUser;
  String? updatedLanguage;

  UserProfile _profile(String role, {String language = 'en'}) {
    return UserProfile(
      id: 'user-id',
      email: 'person@example.com',
      fullName: 'Queue User',
      role: role,
      language: language,
      isActive: true,
    );
  }

  @override
  Future<UserProfile?> restoreSession() async => restoredUser;

  @override
  Future<UserProfile> login(String email, String password) async {
    return _profile('CUSTOMER');
  }

  @override
  Future<UserProfile> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
  }) async {
    return _profile(role);
  }

  @override
  Future<UserProfile> updateLanguage(String language) async {
    updatedLanguage = language;
    return _profile(restoredUser?.role ?? 'CUSTOMER', language: language);
  }

  @override
  Future<void> logout() async {}
}

UserProfile profile(String role) {
  return UserProfile(
    id: 'user-id',
    email: 'person@example.com',
    fullName: 'Queue User',
    role: role,
    language: 'en',
    isActive: true,
  );
}

Widget testApp(FakeAuthRepository repository) {
  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
    child: const QueueLessApp(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('login form reports required and invalid fields', (tester) async {
    await tester.pumpWidget(testApp(FakeAuthRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('loginSubmitButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('loginEmailField')),
      'not-an-email',
    );
    await tester.tap(find.byKey(const Key('loginSubmitButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('customer session redirects to customer home', (tester) async {
    await tester.pumpWidget(
      testApp(FakeAuthRepository(restoredUser: profile('CUSTOMER'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Customer home'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('business owner session redirects to owner home', (tester) async {
    await tester.pumpWidget(
      testApp(FakeAuthRepository(restoredUser: profile('BUSINESS_OWNER'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Business owner home'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('language switch updates profile and sets RTL', (tester) async {
    final repository = FakeAuthRepository(
      restoredUser: profile('BUSINESS_OWNER'),
    );
    await tester.pumpWidget(testApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Switch to Urdu'));
    await tester.pumpAndSettle();

    expect(repository.updatedLanguage, 'ur');
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('languageCode'), 'ur');
    final home = tester.element(find.byType(HomeScreen));
    expect(Directionality.of(home), TextDirection.rtl);
    final strings = AppLocalizations.of(home)!;
    expect(find.byTooltip(strings.switchToEnglish), findsOneWidget);
  });
}
