import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/home/presentation/owner_shell.dart';
import 'package:mobile/features/queue_management/application/queue_management_provider.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:mobile/features/discovery/presentation/discovery_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../customer/fakes.dart';
import '../owner/fakes.dart';
import '../../core/network/fake_ws_socket.dart';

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
  Future<UserProfile> updateAccessibilityPreferences(
    AccessibilityPreferences preferences,
  ) async {
    return UserProfile(
      id: restoredUser?.id ?? 'user-id',
      email: restoredUser?.email ?? 'person@example.com',
      fullName: restoredUser?.fullName ?? 'Queue User',
      role: restoredUser?.role ?? 'CUSTOMER',
      language: restoredUser?.language ?? 'en',
      isActive: restoredUser?.isActive ?? true,
      accessibilityPreferences: preferences,
    );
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
  final sockets = FakeWsSocketHarness();
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      discoveryRepositoryProvider.overrideWithValue(FakeDiscoveryRepository()),
      ticketRepositoryProvider.overrideWithValue(FakeTicketRepository()),
      businessProfileRepositoryProvider.overrideWithValue(
        FakeBusinessProfileRepository(),
      ),
      queueManagementRepositoryProvider.overrideWithValue(
        FakeQueueManagementRepository(fakeQueueDashboard()),
      ),
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      wsSocketConnectorProvider.overrideWithValue(sockets.connect),
    ],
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

    expect(find.text('Discover businesses'), findsOneWidget);
    expect(find.byType(DiscoveryScreen), findsOneWidget);
  });

  testWidgets('business owner session redirects to owner home', (tester) async {
    await tester.pumpWidget(
      testApp(FakeAuthRepository(restoredUser: profile('BUSINESS_OWNER'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Set up your business'), findsOneWidget);
    expect(find.byType(OwnerShell), findsOneWidget);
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
    final home = tester.element(find.byType(OwnerShell));
    expect(Directionality.of(home), TextDirection.rtl);
    final strings = AppLocalizations.of(home)!;
    expect(find.byTooltip(strings.switchToEnglish), findsOneWidget);
  });
}
