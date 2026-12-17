import 'dart:async';
import 'dart:convert';

import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/core/storage/token_storage.dart';

class FakeWsSocket implements WsSocket {
  final _messages = StreamController<Object?>.broadcast();
  bool _closed = false;

  @override
  Future<void> get ready async {}

  @override
  Stream<Object?> get stream => _messages.stream;

  void sendEvent({
    required int queueVersion,
    String type = 'called',
    Map<String, dynamic> snapshot = const {},
  }) {
    _messages.add(
      jsonEncode({
        'event_id': 'event-$queueVersion',
        'queue_version': queueVersion,
        'type': type,
        'snapshot': snapshot,
      }),
    );
  }

  Future<void> disconnect() => close();

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _messages.close();
  }
}

class FakeWsSocketHarness {
  final List<Uri> uris = [];
  final List<FakeWsSocket> sockets = [];

  WsSocket connect(Uri uri) {
    uris.add(uri);
    final socket = FakeWsSocket();
    sockets.add(socket);
    return socket;
  }
}

class MemoryTokenStorage extends TokenStorage {
  @override
  Future<String?> read() async => 'test-access-token';

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> delete() async {}
}
