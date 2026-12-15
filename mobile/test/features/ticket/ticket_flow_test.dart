import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../customer/fakes.dart';

Widget customerApp({
  required FakeDiscoveryRepository discovery,
  required FakeTicketRepository tickets,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeCustomerAuthRepository()),
      discoveryRepositoryProvider.overrideWithValue(discovery),
      ticketRepositoryProvider.overrideWithValue(tickets),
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
    expect(find.text('Ticket #4'), findsOneWidget);
    expect(find.textContaining('Likely range: 9–15 min'), findsOneWidget);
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

    expect(find.text('Ticket #2'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('ticket-fact-Position'))).data,
      '2',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('ticket-fact-People ahead')))
          .data,
      '1',
    );
    expect(find.textContaining('Estimated wait: 12 min'), findsOneWidget);
    expect(find.textContaining('Likely range: 9–15 min'), findsOneWidget);
    expect(find.text('Medium confidence'), findsOneWidget);
    expect(find.byKey(const Key('cancelTicketButton')), findsOneWidget);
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
    await tester.tap(find.byKey(const Key('cancelTicketButton')));
    await tester.pumpAndSettle();

    expect(find.text('Cancel this ticket?'), findsOneWidget);
    expect(tickets.cancelCalls, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel ticket').last);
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
