import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/queue_management/application/queue_management_provider.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';

import '../../core/network/fake_ws_socket.dart';
import '../customer/fakes.dart';
import '../owner/fakes.dart';

Future<void> waitUntil(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 2));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for WebSocket provider state');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  test(
    'queue provider ignores duplicate versions and refetches on reconnect',
    () async {
      final repository = FakeQueueManagementRepository(
        fakeQueueDashboard(status: 'OPEN'),
      );
      final sockets = FakeWsSocketHarness();
      final container = ProviderContainer(
        overrides: [
          queueManagementRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
          wsSocketConnectorProvider.overrideWithValue(sockets.connect),
          wsInitialBackoffProvider.overrideWithValue(
            const Duration(milliseconds: 5),
          ),
          wsMaxBackoffProvider.overrideWithValue(
            const Duration(milliseconds: 10),
          ),
        ],
      );
      addTearDown(container.dispose);
      final dashboardSub = container.listen(
        queueDashboardProvider('business-1'),
        (_, next) {},
        fireImmediately: true,
      );
      addTearDown(dashboardSub.close);
      await container.read(queueDashboardProvider('business-1').future);

      final liveSub = container.listen(
        queueRealtimeProvider((businessId: 'business-1', queueId: 'queue-1')),
        (_, next) {},
        fireImmediately: true,
      );
      addTearDown(liveSub.close);

      final client = container.read(wsClientProvider('queue-1'));
      await waitUntil(() => client.state == WsConnectionState.connected);
      expect(sockets.uris.single.path, '/ws/queues/queue-1');
      expect(sockets.uris.single.queryParameters['token'], 'test-access-token');
      expect(repository.dashboardCalls, 1);

      sockets.sockets.first.sendEvent(queueVersion: 1, type: 'snapshot');
      sockets.sockets.first.sendEvent(queueVersion: 1, type: 'called');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repository.dashboardCalls, 1);

      sockets.sockets.first.sendEvent(queueVersion: 2, type: 'called');
      await waitUntil(() => repository.dashboardCalls == 2);

      await sockets.sockets.first.disconnect();
      await waitUntil(
        () =>
            sockets.sockets.length == 2 &&
            client.state == WsConnectionState.connected,
      );
      await waitUntil(() => repository.dashboardCalls == 3);
      expect(client.highestSeenVersion, 2);
    },
  );

  test(
    'customer ticket provider refetches after a newer event and reconnect',
    () async {
      final repository = FakeTicketRepository();
      final sockets = FakeWsSocketHarness();
      final container = ProviderContainer(
        overrides: [
          ticketRepositoryProvider.overrideWithValue(repository),
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
          wsSocketConnectorProvider.overrideWithValue(sockets.connect),
          wsInitialBackoffProvider.overrideWithValue(
            const Duration(milliseconds: 5),
          ),
          wsMaxBackoffProvider.overrideWithValue(
            const Duration(milliseconds: 10),
          ),
        ],
      );
      addTearDown(container.dispose);
      final ticketSub = container.listen(
        ticketDetailsProvider('ticket-1'),
        (_, next) {},
        fireImmediately: true,
      );
      addTearDown(ticketSub.close);
      await container.read(ticketDetailsProvider('ticket-1').future);

      final liveSub = container.listen(
        ticketRealtimeProvider((ticketId: 'ticket-1', queueId: 'queue-1')),
        (_, next) {},
        fireImmediately: true,
      );
      addTearDown(liveSub.close);

      final client = container.read(wsClientProvider('queue-1'));
      await waitUntil(() => client.state == WsConnectionState.connected);
      expect(repository.ticketCalls, 1);

      sockets.sockets.first.sendEvent(queueVersion: 1, type: 'called');
      await waitUntil(() => repository.ticketCalls == 2);
      sockets.sockets.first.sendEvent(queueVersion: 1, type: 'called');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repository.ticketCalls, 2);

      sockets.sockets.first.sendEvent(queueVersion: 2, type: 'serving');
      await waitUntil(() => repository.ticketCalls == 3);
      await sockets.sockets.first.disconnect();
      await waitUntil(
        () =>
            sockets.sockets.length == 2 &&
            client.state == WsConnectionState.connected,
      );
      await waitUntil(() => repository.ticketCalls == 4);
      expect(client.highestSeenVersion, 2);
    },
  );
}
