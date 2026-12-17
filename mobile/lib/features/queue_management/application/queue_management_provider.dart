import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/features/queue_management/data/queue_dashboard.dart';
import 'package:mobile/features/queue_management/data/queue_management_repository.dart';

final queueManagementRepositoryProvider = Provider<QueueManagementRepository>((
  ref,
) {
  return ApiQueueManagementRepository(ref.watch(apiClientProvider));
});

final queueDashboardProvider = FutureProvider.family<QueueDashboard, String>((
  ref,
  businessId,
) {
  return ref.watch(queueManagementRepositoryProvider).getDashboard(businessId);
});

typedef QueueRealtimeTarget = ({String businessId, String queueId});

final queueRealtimeProvider = Provider.autoDispose
    .family<bool, QueueRealtimeTarget>((ref, target) {
      final client = ref.watch(wsClientProvider(target.queueId));
      var localVersion = client.highestSeenVersion;
      final dashboard = ref
          .read(queueDashboardProvider(target.businessId))
          .asData
          ?.value;
      if (dashboard != null && dashboard.version > localVersion) {
        localVersion = dashboard.version;
        client.markVersionSeen(localVersion);
      }
      ref.listen(queueDashboardProvider(target.businessId), (previous, next) {
        final version = next.asData?.value.version;
        if (version == null || version <= localVersion) return;
        localVersion = version;
        client.markVersionSeen(version);
      });

      final eventSubscription = client.events.listen((event) {
        if (event.queueVersion <= localVersion) return;
        localVersion = event.queueVersion;
        client.markVersionSeen(localVersion);
        ref.invalidate(queueDashboardProvider(target.businessId));
      });

      var hasConnected = client.state == WsConnectionState.connected;
      final stateSubscription = client.states.listen((state) {
        if (state != WsConnectionState.connected) return;
        if (hasConnected) {
          ref.invalidate(queueDashboardProvider(target.businessId));
        }
        hasConnected = true;
      });
      ref.onDispose(() {
        unawaited(eventSubscription.cancel());
        unawaited(stateSubscription.cancel());
      });
      return true;
    });
