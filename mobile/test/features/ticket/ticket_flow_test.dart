import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/features/accessibility/application/accessibility_provider.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/ticket/presentation/ticket_details_screen.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/fake_ws_socket.dart';
import '../customer/fakes.dart';

Widget customerApp({
  required FakeDiscoveryRepository discovery,
  required FakeTicketRepository tickets,
  AccessibilityPreferences preferences = AccessibilityPreferences.defaults,
  String language = 'en',
  TurnAnnouncementService? announcementService,
}) {
  final sockets = FakeWsSocketHarness();
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        FakeCustomerAuthRepository(
          accessibilityPreferences: preferences,
          language: language,
        ),
      ),
      discoveryRepositoryProvider.overrideWithValue(discovery),
      ticketRepositoryProvider.overrideWithValue(tickets),
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      wsSocketConnectorProvider.overrideWithValue(sockets.connect),
      if (announcementService != null)
        turnAnnouncementServiceProvider.overrideWithValue(announcementService),
    ],
    child: const QueueLessApp(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('customer selects service, joins queue, and sees ticket', (
    tester,
  ) async {
    final discovery = FakeDiscoveryRepository(
      businesses: [fakeBusiness()],
      details: fakeBusinessDetails(),
    );
    final tickets = FakeTicketRepository();
    await tester.pumpWidget(
      customerApp(discovery: discovery, tickets: tickets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('business-business-1')));
    await tester.pumpAndSettle();
    expect(discovery.requestedBusinessId, 'business-1');

    await tester.tap(find.byKey(const Key('serviceSelector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haircut · 25 min').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('joinQueueButton')));
    await tester.pumpAndSettle();

    expect(tickets.joinedQueueId, 'queue-1');
    expect(tickets.joinedServiceId, 'service-1');
    expect(find.text('TICKET #04'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('RANGE: 9–15 MIN'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('RANGE: 9–15 MIN'), findsOneWidget);
  });

  testWidgets('ticket history rows expose localized semantic summaries', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      customerApp(
        discovery: FakeDiscoveryRepository(),
        tickets: FakeTicketRepository(ticket: fakeTicket()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My tickets').last);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Ticket #2, Waiting'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('ticket detail renders Urdu content in RTL', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      customerApp(
        discovery: FakeDiscoveryRepository(),
        tickets: FakeTicketRepository(ticket: fakeTicket()),
        language: 'ur',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('میرے ٹکٹ').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-ticket-1')));
    await tester.pumpAndSettle();

    final context = tester.element(find.byKey(const Key('ticketDetails')));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('ٹکٹ #02'), findsOneWidget);
    expect(find.bySemanticsLabel('ٹکٹ نمبر 2، انتظار میں'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('ticket view shows queue position, ahead count, ETA and range', (
    tester,
  ) async {
    final tickets = FakeTicketRepository(ticket: fakeTicket());
    await tester.pumpWidget(
      customerApp(discovery: FakeDiscoveryRepository(), tickets: tickets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('My tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-ticket-1')));
    await tester.pumpAndSettle();

    expect(find.text('TICKET #02'), findsOneWidget);
    expect(find.text('#02'), findsOneWidget);
    expect(find.text('Estimated wait: ~12 min'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('cancelTicketButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('PEOPLE AHEAD: 1'), findsOneWidget);
    expect(find.textContaining('RANGE: 9–15 MIN'), findsOneWidget);
    expect(find.text('Medium confidence'), findsOneWidget);
    expect(find.byKey(const Key('cancelTicketButton')), findsOneWidget);
  });

  testWidgets('ticket screen scales to 200% and exposes semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final tickets = FakeTicketRepository(ticket: fakeTicket());
    await tester.pumpWidget(
      customerApp(
        discovery: FakeDiscoveryRepository(),
        tickets: tickets,
        preferences: const AccessibilityPreferences(textScale: 2),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-ticket-1')));
    await tester.pumpAndSettle();

    final details = tester.element(find.byKey(const Key('ticketDetails')));
    expect(MediaQuery.textScalerOf(details).scale(10), 20);
    expect(find.bySemanticsLabel('Ticket #2, Waiting'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('announces once when the waiting ticket is called', (
    tester,
  ) async {
    final announcer = _RecordingTurnAnnouncementService();
    final tickets = FakeTicketRepository(ticket: fakeTicket());
    await tester.pumpWidget(
      customerApp(
        discovery: FakeDiscoveryRepository(),
        tickets: tickets,
        preferences: const AccessibilityPreferences(
          announcementFrequency: AnnouncementFrequency.once,
        ),
        announcementService: announcer,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-ticket-1')));
    await tester.pumpAndSettle();

    tickets.ticket = fakeTicket(status: 'CALLED');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TicketDetailsScreen)),
    );
    container.invalidate(ticketDetailsProvider('ticket-1'));
    await tester.pumpAndSettle();

    expect(announcer.messages, [('Your turn is next', 'en')]);
    expect(tickets.ticketCalls, greaterThanOrEqualTo(2));
  });

  testWidgets('cancelling a ticket requires confirmation and refreshes it', (
    tester,
  ) async {
    final tickets = FakeTicketRepository(ticket: fakeTicket());
    await tester.pumpWidget(
      customerApp(discovery: FakeDiscoveryRepository(), tickets: tickets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('My tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-ticket-1')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('cancelTicketButton')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('cancelTicketButton')));
    await tester.pumpAndSettle();

    expect(find.text('Cancel this ticket?'), findsOneWidget);
    expect(tickets.cancelCalls, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Leave Queue').last);
    await tester.pumpAndSettle();

    expect(tickets.cancelCalls, 1);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.byKey(const Key('cancelTicketButton')), findsNothing);
  });

  testWidgets('terminal ticket has no cancellation action', (tester) async {
    final tickets = FakeTicketRepository(
      ticket: fakeTicket(status: 'COMPLETED'),
    );
    await tester.pumpWidget(
      customerApp(discovery: FakeDiscoveryRepository(), tickets: tickets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('My tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-ticket-1')));
    await tester.pumpAndSettle();

    expect(find.text('Completed'), findsOneWidget);
    expect(find.byKey(const Key('cancelTicketButton')), findsNothing);
  });
}

class _RecordingTurnAnnouncementService implements TurnAnnouncementService {
  final List<(String, String)> messages = [];

  @override
  Future<void> speak(String message, String language) async {
    messages.add((message, language));
  }

  @override
  Future<void> stop() async {}
}
