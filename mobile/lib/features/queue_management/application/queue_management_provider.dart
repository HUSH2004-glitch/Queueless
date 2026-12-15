import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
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
