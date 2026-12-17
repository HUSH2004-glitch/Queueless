import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/discovery/data/business.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/discovery/presentation/discovery_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../customer/fakes.dart';

Widget discoveryApp(FakeDiscoveryRepository repository) {
  return ProviderScope(
    overrides: [discoveryRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const DiscoveryScreen(),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows loading state while the business search is pending', (
    tester,
  ) async {
    final completer = Completer<List<BusinessSummary>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryRepositoryProvider.overrideWithValue(
            _PendingDiscoveryRepository(completer),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const DiscoveryScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(const <BusinessSummary>[]);
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('shows empty state when no businesses match', (tester) async {
    await tester.pumpWidget(discoveryApp(FakeDiscoveryRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('shows paused queue status in the business list', (tester) async {
    await tester.pumpWidget(
      discoveryApp(
        FakeDiscoveryRepository(
          businesses: [fakeBusiness(queueStatus: 'PAUSED')],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('shows an error and retry control after a failed search', (
    tester,
  ) async {
    await tester.pumpWidget(
      discoveryApp(FakeDiscoveryRepository(searchError: StateError('offline'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(
      find.text('The service is temporarily unavailable. Try again.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('lists businesses and submits name and category filters', (
    tester,
  ) async {
    final repository = FakeDiscoveryRepository(businesses: [fakeBusiness()]);
    await tester.pumpWidget(discoveryApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Central Barber'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('businessSearchField')),
      'central',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(repository.lastQuery, 'central');

    await tester.tap(find.byKey(const Key('businessCategoryFilter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clinic').last);
    await tester.pumpAndSettle();
    expect(repository.lastCategory, 'CLINIC');
  });

  testWidgets('shows localized result metadata and category semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      discoveryApp(
        FakeDiscoveryRepository(businesses: [fakeBusiness(distanceKm: 1.2)]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 businesses nearby'), findsOneWidget);
    expect(find.text('Near you'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Barber')), findsAtLeastNWidgets(1));
    semantics.dispose();
  });
}

class _PendingDiscoveryRepository extends FakeDiscoveryRepository {
  _PendingDiscoveryRepository(this.completer);

  final Completer<List<BusinessSummary>> completer;

  @override
  Future<List<BusinessSummary>> searchBusinesses({
    String query = '',
    String? category,
  }) {
    return completer.future;
  }
}
