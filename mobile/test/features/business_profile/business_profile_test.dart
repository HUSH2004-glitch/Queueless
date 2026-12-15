import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/business_profile/presentation/business_profile_screen.dart';

import '../owner/fakes.dart';

Widget profileApp({
  required FakeBusinessProfileRepository repository,
  required bool hasBusiness,
}) {
  return ProviderScope(
    overrides: [
      businessProfileRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: BusinessProfileScreen(
          business: hasBusiness ? fakeOwnerBusiness() : null,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('owner can create a business profile', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = FakeBusinessProfileRepository();
    await tester.pumpWidget(
      profileApp(repository: repository, hasBusiness: false),
    );
    await tester.enterText(
      find.byKey(const Key('business-name')),
      'Central Barber',
    );
    await tester.ensureVisible(find.byKey(const Key('save-business')));
    await tester.tap(find.byKey(const Key('save-business')));
    await tester.pumpAndSettle();

    expect(repository.createBusinessCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('owner can add a service and deactivate without deleting it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = FakeBusinessProfileRepository(
      business: fakeOwnerBusiness(),
      services: [fakeManagedService()],
    );
    await tester.pumpWidget(
      profileApp(repository: repository, hasBusiness: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-service')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service-name')), 'Shave');
    await tester.enterText(find.byKey(const Key('service-duration')), '15');
    await tester.tap(find.byKey(const Key('save-service')));
    await tester.pumpAndSettle();
    expect(repository.createServiceCalls, 1);

    await tester.tap(find.byKey(const Key('service-active-service-1')));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate this service?'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(repository.updatedServiceIds, ['service-1']);
    expect(repository.services.first.isActive, isFalse);
    expect(find.byKey(const Key('managed-service-service-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
