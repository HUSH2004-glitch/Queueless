import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/network/ws_client.dart';

import 'fake_ws_socket.dart';

void main() {
  test('dispose closes an active connection without hanging', () async {
    final sockets = FakeWsSocketHarness();
    final client = WsClient(
      tokenStorage: MemoryTokenStorage(),
      apiBaseUrl: 'http://127.0.0.1:8000/api/v1',
      connector: sockets.connect,
    )..connect('queue-1');

    await _waitUntil(() => client.state == WsConnectionState.connected);
    await expectLater(
      client.dispose().timeout(const Duration(seconds: 1)),
      completes,
    );
    expect(client.state, WsConnectionState.disconnected);
  });

  test('dispose interrupts a socket that is still connecting', () async {
    _PendingWsSocket? socket;
    final client = WsClient(
      tokenStorage: MemoryTokenStorage(),
      apiBaseUrl: 'http://127.0.0.1:8000/api/v1',
      connector: (_) {
        final pending = _PendingWsSocket();
        socket = pending;
        return pending;
      },
    )..connect('queue-1');

    await _waitUntil(() => socket != null);
    await expectLater(
      client.dispose().timeout(const Duration(seconds: 1)),
      completes,
    );
    expect(socket!.closeCalls, 1);
  });
}

Future<void> _waitUntil(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 1));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for WebSocket state');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

class _PendingWsSocket implements WsSocket {
  final _ready = Completer<void>();
  final _messages = StreamController<Object?>.broadcast();
  int closeCalls = 0;

  @override
  Future<void> get ready => _ready.future;

  @override
  Stream<Object?> get stream => _messages.stream;

  @override
  Future<void> close() async {
    closeCalls++;
    await _messages.close();
  }
}
