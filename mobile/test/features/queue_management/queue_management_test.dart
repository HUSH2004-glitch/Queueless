import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';
import 'package:mobile/features/home/presentation/owner_shell.dart';
import 'package:mobile/features/queue_management/application/queue_management_provider.dart';
import 'package:mobile/features/queue_management/presentation/queue_management_screen.dart';
import 'package:mobile/shared/widgets/neu_button.dart';

import '../../core/network/fake_ws_socket.dart';
import '../owner/fakes.dart';

Widget queueApp({
  required FakeQueueManagementRepository queueRepository,
  List<ManagedService> services = const [],
  FakeWsSocketHarness? socketHarness,
  bool showReconnecting = false,
  double textScale = 1,
  bool largeButtons = false,
  bool highContrast = false,
  Locale locale = const Locale('en'),
}) {
  final sockets = socketHarness ?? FakeWsSocketHarness();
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
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      wsSocketConnectorProvider.overrideWithValue(sockets.connect),
      if (showReconnecting)
        queueRealtimeProvider.overrideWith((ref, target) => true),
      if (showReconnecting)
        wsConnectionStateProvider.overrideWith(
          (ref, queueId) => Stream.value(WsConnectionState.reconnecting),
        ),
    ],
    child: MaterialApp(
      theme: buildAppTheme(
        largeButtons: largeButtons,
        highContrast: highContrast,
      ),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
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
  final button = tester.widget<NeuButton>(
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(NeuButton)),
  );
  return button.onPressed != null;
}

void main() {
  testWidgets('queue dashboard is labelled and usable at 200% text', (
    tester,
  ) async {
    setPixel6Size(tester);
    final semantics = tester.ensureSemantics();
    final waiting = fakeOwnerTicket(
      id: 'waiting-1',
      sequenceNo: 1,
      status: 'WAITING',
    );
    await tester.pumpWidget(
      queueApp(
        queueRepository: FakeQueueManagementRepository(
          fakeQueueDashboard(status: 'OPEN', waitingList: [waiting]),
        ),
        textScale: 2,
        largeButtons: true,
        highContrast: true,
      ),
    );
    await tester.pumpAndSettle();

    final dashboard = tester.element(
      find.byKey(const PageStorageKey('queue-dashboard')),
    );
    expect(MediaQuery.textScalerOf(dashboard).scale(10), 20);
    expect(find.bySemanticsLabel('Queue status: Open'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('queue-call-next')),
      400,
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Call next'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ticket #1'), 400);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Ticket #1, Waiting'), findsOneWidget);
    final callNext = tester.getSize(
      find.descendant(
        of: find.byKey(const Key('queue-call-next')),
        matching: find.byType(NeuButton),
      ),
    );
    expect(callNext.height, greaterThanOrEqualTo(56));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Urdu queue dashboard has RTL status and ticket labels', (
    tester,
  ) async {
    setPixel6Size(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      queueApp(
        queueRepository: FakeQueueManagementRepository(
          fakeQueueDashboard(
            status: 'OPEN',
            waitingList: [
              fakeOwnerTicket(
                id: 'waiting-1',
                sequenceNo: 1,
                status: 'WAITING',
              ),
            ],
          ),
        ),
        locale: const Locale('ur'),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(
      find.byKey(const PageStorageKey('queue-dashboard')),
    );
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('قطار کا ڈیش بورڈ'), findsOneWidget);
    expect(find.bySemanticsLabel('قطار کی حالت: کھلی'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ٹکٹ نمبر 1').first, 400);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('ٹکٹ نمبر 1، انتظار میں'), findsWidgets);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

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

  testWidgets('shows reconnecting banner while the WebSocket reconnects', (
    tester,
  ) async {
    await tester.pumpWidget(
      queueApp(
        queueRepository: FakeQueueManagementRepository(
          fakeQueueDashboard(status: 'OPEN'),
        ),
        showReconnecting: true,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Reconnecting…'), findsOneWidget);
    expect(find.byKey(const Key('queue-reconnecting-banner')), findsOneWidget);
  });

  testWidgets('owner shell exposes queue and business tabs', (tester) async {
    final sockets = FakeWsSocketHarness();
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
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
          wsSocketConnectorProvider.overrideWithValue(sockets.connect),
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
