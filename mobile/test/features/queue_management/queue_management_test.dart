import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';
import 'package:mobile/features/home/presentation/owner_shell.dart';
import 'package:mobile/features/queue_management/application/queue_management_provider.dart';
import 'package:mobile/features/queue_management/presentation/queue_management_screen.dart';

import '../owner/fakes.dart';

Widget queueApp({
  required FakeQueueManagementRepository queueRepository,
  List<ManagedService> services = const [],
}) {
  return ProviderScope(
    key: ValueKey(queueRepository),
    overrides: [
      queueManagementRepositoryProvider.overrideWithValue(queueRepository),
      businessProfileRepositoryProvider.overrideWithValue(
        FakeBusinessProfileRepository(
          business: fakeOwnerBusiness(),
          services: services,
        ),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: QueueManagementScreen(business: fakeOwnerBusiness()),
      ),
    ),
  );
}

void setPixel6Size(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

bool buttonEnabled(WidgetTester tester, String key) {
  final button = tester.widget<FilledButton>(
    find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(FilledButton),
    ),
  );
  return button.onPressed != null;
}

void main() {
  testWidgets('closed dashboard enables Open only for queue controls', (
    tester,
  ) async {
    setPixel6Size(tester);
    final repository = FakeQueueManagementRepository(
      fakeQueueDashboard(status: 'CLOSED'),
    );
    await tester.pumpWidget(
      queueApp(queueRepository: repository, services: [fakeManagedService()]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Closed'), findsOneWidget);
    expect(buttonEnabled(tester, 'queue-open'), isTrue);
    expect(buttonEnabled(tester, 'queue-pause'), isFalse);
    expect(buttonEnabled(tester, 'queue-resume'), isFalse);
    expect(buttonEnabled(tester, 'queue-close'), isFalse);
    expect(buttonEnabled(tester, 'queue-call-next'), isFalse);
    expect(buttonEnabled(tester, 'queue-add-walk-in'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('open dashboard enables pause, close, call-next, and walk-in', (
    tester,
  ) async {
    setPixel6Size(tester);
    final waiting = fakeOwnerTicket(
      id: 'waiting-1',
      sequenceNo: 1,
      status: 'WAITING',
    );
    final repository = FakeQueueManagementRepository(
      fakeQueueDashboard(status: 'OPEN', waitingList: [waiting]),
    );
    await tester.pumpWidget(
      queueApp(queueRepository: repository, services: [fakeManagedService()]),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('queue-status')), findsOneWidget);
    expect(buttonEnabled(tester, 'queue-open'), isFalse);
    expect(buttonEnabled(tester, 'queue-pause'), isTrue);
    expect(buttonEnabled(tester, 'queue-resume'), isFalse);
    expect(buttonEnabled(tester, 'queue-close'), isTrue);
    expect(buttonEnabled(tester, 'queue-call-next'), isTrue);
    expect(buttonEnabled(tester, 'queue-add-walk-in'), isTrue);
    expect(find.text('Ticket #1'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('paused dashboard enables Resume and Close, not arrivals', (
    tester,
  ) async {
    setPixel6Size(tester);
    final repository = FakeQueueManagementRepository(
      fakeQueueDashboard(
        status: 'PAUSED',
        waitingList: [
          fakeOwnerTicket(id: 'waiting-2', sequenceNo: 2, status: 'WAITING'),
        ],
      ),
    );
    await tester.pumpWidget(
      queueApp(queueRepository: repository, services: [fakeManagedService()]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Paused'), findsOneWidget);
    expect(buttonEnabled(tester, 'queue-open'), isFalse);
    expect(buttonEnabled(tester, 'queue-pause'), isFalse);
    expect(buttonEnabled(tester, 'queue-resume'), isTrue);
    expect(buttonEnabled(tester, 'queue-close'), isTrue);
    expect(buttonEnabled(tester, 'queue-call-next'), isFalse);
    expect(buttonEnabled(tester, 'queue-add-walk-in'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('called and serving tickets enable only their valid actions', (
    tester,
  ) async {
    setPixel6Size(tester);
    final calledRepository = FakeQueueManagementRepository(
      fakeQueueDashboard(
        status: 'OPEN',
        nowServing: fakeOwnerTicket(
          id: 'ticket-called',
          sequenceNo: 1,
          status: 'CALLED',
        ),
      ),
    );
    await tester.pumpWidget(queueApp(queueRepository: calledRepository));
    await tester.pumpAndSettle();

    expect(find.text('Called to the counter'), findsOneWidget);
    expect(buttonEnabled(tester, 'queue-start-serving'), isTrue);
    expect(buttonEnabled(tester, 'queue-no-show'), isTrue);
    expect(buttonEnabled(tester, 'queue-complete'), isFalse);
    expect(buttonEnabled(tester, 'queue-call-next'), isFalse);

    final servingRepository = FakeQueueManagementRepository(
      fakeQueueDashboard(
        status: 'OPEN',
        nowServing: fakeOwnerTicket(
          id: 'ticket-serving',
          sequenceNo: 1,
          status: 'SERVING',
        ),
      ),
    );
    await tester.pumpWidget(queueApp(queueRepository: servingRepository));
    await tester.pumpAndSettle();

    expect(buttonEnabled(tester, 'queue-start-serving'), isFalse);
    expect(buttonEnabled(tester, 'queue-no-show'), isFalse);
    expect(buttonEnabled(tester, 'queue-complete'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('closing requires confirmation before calling the API', (
    tester,
  ) async {
    final repository = FakeQueueManagementRepository(
      fakeQueueDashboard(status: 'OPEN'),
    );
    await tester.pumpWidget(queueApp(queueRepository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('queue-close')));
    await tester.pumpAndSettle();
    expect(repository.queueActions, isEmpty);
    expect(find.text('Close this queue?'), findsOneWidget);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(repository.queueActions, ['close']);
  });

  testWidgets('walk-in dialog collects a name and service', (tester) async {
    final repository = FakeQueueManagementRepository(
      fakeQueueDashboard(status: 'OPEN'),
    );
    await tester.pumpWidget(
      queueApp(queueRepository: repository, services: [fakeManagedService()]),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('queue-add-walk-in')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('queue-add-walk-in')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('walk-in-name')), 'Walk-in A');
    await tester.tap(find.byKey(const Key('confirm-walk-in')));
    await tester.pumpAndSettle();

    expect(repository.walkInsAdded, 1);
  });

  testWidgets('owner shell exposes queue and business tabs', (tester) async {
    final profileRepository = FakeBusinessProfileRepository(
      business: fakeOwnerBusiness(),
      services: [fakeManagedService()],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessProfileRepositoryProvider.overrideWithValue(
            profileRepository,
          ),
          queueManagementRepositoryProvider.overrideWithValue(
            FakeQueueManagementRepository(fakeQueueDashboard(status: 'CLOSED')),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: OwnerShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Queue'), findsOneWidget);
    await tester.tap(find.text('Business'));
    await tester.pumpAndSettle();
    expect(find.text('Edit business'), findsOneWidget);
    await tester.drag(
      find.byKey(const PageStorageKey('business-profile')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(find.text('Add service'), findsOneWidget);
  });
}
