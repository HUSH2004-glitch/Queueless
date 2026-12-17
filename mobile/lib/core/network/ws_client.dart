import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/env.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

enum WsConnectionState { disconnected, connecting, connected, reconnecting }

class QueueWsEvent {
  const QueueWsEvent({
    required this.eventId,
    required this.queueVersion,
    required this.type,
    required this.snapshot,
  });

  final String eventId;
  final int queueVersion;
  final String type;
  final Map<String, dynamic> snapshot;

  factory QueueWsEvent.fromJson(Map<String, dynamic> json) {
    final eventId = json['event_id'];
    final queueVersion = json['queue_version'];
    final type = json['type'];
    final snapshot = json['snapshot'];
    if (eventId is! String ||
        queueVersion is! int ||
        type is! String ||
        snapshot is! Map<String, dynamic>) {
      throw const FormatException('Invalid queue event');
    }
    return QueueWsEvent(
      eventId: eventId,
      queueVersion: queueVersion,
      type: type,
      snapshot: snapshot,
    );
  }
}

class WsClientError {
  const WsClientError(this.error, this.stackTrace);

  final Object error;
  final StackTrace stackTrace;
}

abstract interface class WsSocket {
  Future<void> get ready;
  Stream<Object?> get stream;
  Future<void> close();
}

typedef WsSocketConnector = WsSocket Function(Uri uri);

final wsSocketConnectorProvider = Provider<WsSocketConnector>((ref) {
  return _WebSocketChannelSocket.new;
});

final wsInitialBackoffProvider = Provider<Duration>((ref) {
  return const Duration(milliseconds: 300);
});

final wsMaxBackoffProvider = Provider<Duration>((ref) {
  return const Duration(seconds: 8);
});

final wsClientProvider = Provider.autoDispose.family<WsClient, String>((
  ref,
  queueId,
) {
  final client = WsClient(
    tokenStorage: ref.watch(tokenStorageProvider),
    apiBaseUrl: apiBaseUrl,
    connector: ref.watch(wsSocketConnectorProvider),
    initialBackoff: ref.watch(wsInitialBackoffProvider),
    maxBackoff: ref.watch(wsMaxBackoffProvider),
  );
  client.connect(queueId);
  ref.onDispose(() => unawaited(client.dispose()));
  return client;
});

final wsConnectionStateProvider = StreamProvider.autoDispose
    .family<WsConnectionState, String>((ref, queueId) {
      return ref.watch(wsClientProvider(queueId)).statesWithCurrent;
    });

class WsClient {
  // Keep the constructor API public and fields private.
  WsClient({
    required TokenStorage tokenStorage,
    required String apiBaseUrl,
    required WsSocketConnector connector,
    this.initialBackoff = const Duration(milliseconds: 300),
    this.maxBackoff = const Duration(seconds: 8),
  }) : _tokenStorage = tokenStorage, // ignore: prefer_initializing_formals
       _apiBaseUrl = apiBaseUrl, // ignore: prefer_initializing_formals
       _connector = connector; // ignore: prefer_initializing_formals

  final TokenStorage _tokenStorage;
  final String _apiBaseUrl;
  final WsSocketConnector _connector;
  final Duration initialBackoff;
  final Duration maxBackoff;
  final _stateController = StreamController<WsConnectionState>.broadcast();
  final _eventController = StreamController<QueueWsEvent>.broadcast();
  final _errorController = StreamController<WsClientError>.broadcast();
  final _disposeSignal = Completer<void>();

  WsConnectionState _state = WsConnectionState.disconnected;
  StreamSubscription<Object?>? _subscription;
  WsSocket? _socket;
  Completer<void>? _connectionEnded;
  Future<void>? _runner;
  String? _queueId;
  int _reconnectAttempt = 0;
  int _highestSeenVersion = -1;
  bool _disposed = false;

  WsConnectionState get state => _state;
  int get highestSeenVersion => _highestSeenVersion;
  Stream<WsConnectionState> get states => _stateController.stream;
  Stream<QueueWsEvent> get events => _eventController.stream;
  Stream<WsClientError> get errors => _errorController.stream;

  Stream<WsConnectionState> get statesWithCurrent async* {
    yield _state;
    yield* states;
  }

  void connect(String queueId) {
    if (_runner != null) {
      if (_queueId != queueId) {
        throw StateError('A WebSocket client cannot change queues');
      }
      return;
    }
    _queueId = queueId;
    _runner = _run();
  }

  void markVersionSeen(int version) {
    if (version > _highestSeenVersion) _highestSeenVersion = version;
  }

  Uri _socketUri(String token) {
    final base = Uri.parse(_apiBaseUrl);
    final scheme = switch (base.scheme) {
      'http' => 'ws',
      'https' => 'wss',
      _ => throw ArgumentError.value(
        base.scheme,
        'apiBaseUrl',
        'Expected an http or https API URL',
      ),
    };
    return Uri(
      scheme: scheme,
      userInfo: base.userInfo,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: '/ws/queues/$_queueId',
      queryParameters: {'token': token},
    );
  }

  Future<void> _run() async {
    var connectedBefore = false;
    while (!_disposed) {
      _emitState(
        connectedBefore
            ? WsConnectionState.reconnecting
            : WsConnectionState.connecting,
      );
      try {
        final token = await _tokenStorage.read();
        if (_disposed) break;
        if (token == null || token.isEmpty) {
          throw StateError('Cannot connect to queue updates without a token');
        }
        final socket = _connector(_socketUri(token));
        _socket = socket;
        await Future.any<void>([socket.ready, _disposeSignal.future]);
        if (_disposed) break;
        connectedBefore = true;
        _reconnectAttempt = 0;
        _emitState(WsConnectionState.connected);
        final closed = Completer<void>();
        _connectionEnded = closed;
        _subscription = socket.stream.listen(
          _handleMessage,
          onError: (Object error, StackTrace stackTrace) {
            if (!closed.isCompleted) closed.completeError(error, stackTrace);
          },
          onDone: () {
            if (!closed.isCompleted) closed.complete();
          },
        );
        await closed.future;
      } catch (error, stackTrace) {
        if (!_errorController.isClosed) {
          _errorController.add(WsClientError(error, stackTrace));
        }
      } finally {
        await _subscription?.cancel();
        _subscription = null;
        _connectionEnded = null;
        final socket = _socket;
        _socket = null;
        if (socket != null) {
          try {
            await socket.close();
          } catch (error, stackTrace) {
            if (!_errorController.isClosed) {
              _errorController.add(WsClientError(error, stackTrace));
            }
          }
        }
      }

      if (_disposed) break;
      _emitState(WsConnectionState.reconnecting);
      final delay = _backoffFor(_reconnectAttempt);
      _reconnectAttempt = (_reconnectAttempt + 1).clamp(0, 20).toInt();
      await Future.any<void>([
        Future<void>.delayed(delay),
        _disposeSignal.future,
      ]);
    }
    _emitState(WsConnectionState.disconnected);
  }

  Duration _backoffFor(int attempt) {
    var milliseconds = initialBackoff.inMilliseconds
        .clamp(0, maxBackoff.inMilliseconds)
        .toInt();
    for (var index = 0; index < attempt; index++) {
      milliseconds = (milliseconds * 2)
          .clamp(0, maxBackoff.inMilliseconds)
          .toInt();
      if (milliseconds == maxBackoff.inMilliseconds) break;
    }
    return Duration(milliseconds: milliseconds);
  }

  void _handleMessage(Object? message) {
    try {
      final decoded = switch (message) {
        String value => jsonDecode(value),
        List<int> bytes => jsonDecode(utf8.decode(bytes)),
        Map<String, dynamic> value => value,
        _ => throw const FormatException('Unsupported queue event payload'),
      };
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Queue event must be a JSON object');
      }
      _eventController.add(QueueWsEvent.fromJson(decoded));
    } catch (error, stackTrace) {
      _errorController.add(WsClientError(error, stackTrace));
    }
  }

  void _emitState(WsConnectionState state) {
    if (_state == state || _stateController.isClosed) return;
    _state = state;
    _stateController.add(state);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (!_disposeSignal.isCompleted) _disposeSignal.complete();
    final connectionEnded = _connectionEnded;
    if (connectionEnded != null && !connectionEnded.isCompleted) {
      connectionEnded.complete();
    }
    await _runner;
    await _stateController.close();
    await _eventController.close();
    await _errorController.close();
  }
}

class _WebSocketChannelSocket implements WsSocket {
  _WebSocketChannelSocket(Uri uri) : _channel = WebSocketChannel.connect(uri);

  final WebSocketChannel _channel;

  @override
  Future<void> get ready => _channel.ready;

  @override
  Stream<Object?> get stream => _channel.stream;

  @override
  Future<void> close() => _channel.sink.close();
}
