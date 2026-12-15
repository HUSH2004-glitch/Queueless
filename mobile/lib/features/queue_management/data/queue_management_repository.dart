import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/queue_management/data/queue_dashboard.dart';

abstract interface class QueueManagementRepository {
  Future<QueueDashboard> getDashboard(String businessId);

  Future<void> queueAction(String queueId, String action);

  Future<void> ticketAction(String ticketId, String action);

  Future<void> addWalkIn(String queueId, String name, String serviceId);
}

class ApiQueueManagementRepository implements QueueManagementRepository {
  const ApiQueueManagementRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<QueueDashboard> getDashboard(String businessId) async {
    return QueueDashboard.fromJson(
      await _apiClient.get('businesses/$businessId/queue'),
    );
  }

  @override
  Future<void> queueAction(String queueId, String action) async {
    await _apiClient.post('queues/$queueId/$action');
  }

  @override
  Future<void> ticketAction(String ticketId, String action) async {
    await _apiClient.post('tickets/$ticketId/$action');
  }

  @override
  Future<void> addWalkIn(String queueId, String name, String serviceId) async {
    await _apiClient.post(
      'queues/$queueId/walk-in',
      data: {'name': name, 'service_id': serviceId},
    );
  }
}
