import 'package:mobile/features/business_profile/data/business_profile_repository.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';
import 'package:mobile/features/queue_management/data/queue_dashboard.dart';
import 'package:mobile/features/queue_management/data/queue_management_repository.dart';
import 'package:mobile/features/ticket/data/ticket.dart';

class FakeBusinessProfileRepository implements BusinessProfileRepository {
  FakeBusinessProfileRepository({
    OwnerBusiness? business,
    List<ManagedService> services = const [],
  }) : businesses = business == null ? [] : [business],
       services = List.of(services);

  final List<OwnerBusiness> businesses;
  final List<ManagedService> services;
  final List<String> updatedServiceIds = [];
  int createBusinessCalls = 0;
  int createServiceCalls = 0;

  @override
  Future<List<OwnerBusiness>> getMyBusinesses() async => businesses;

  @override
  Future<OwnerBusiness> createBusiness(Map<String, Object?> data) async {
    createBusinessCalls++;
    final business = OwnerBusiness(
      id: 'business-created',
      queueId: 'queue-created',
      name: data['name']! as String,
      category: data['category']! as String,
      isActive: true,
    );
    businesses.add(business);
    return business;
  }

  @override
  Future<OwnerBusiness> updateBusiness(
    String businessId,
    Map<String, Object?> data,
  ) async {
    final previous = businesses.first;
    final updated = OwnerBusiness(
      id: previous.id,
      queueId: previous.queueId,
      name: data['name'] as String? ?? previous.name,
      category: data['category'] as String? ?? previous.category,
      isActive: previous.isActive,
      description: data['description'] as String?,
      address: data['address'] as String?,
      phone: data['phone'] as String?,
    );
    businesses[0] = updated;
    return updated;
  }

  @override
  Future<List<ManagedService>> getManagedServices(String businessId) async {
    return List.unmodifiable(services);
  }

  @override
  Future<ManagedService> createService(
    String businessId,
    Map<String, Object?> data,
  ) async {
    createServiceCalls++;
    final service = ManagedService(
      id: 'service-${services.length + 1}',
      businessId: businessId,
      name: data['name']! as String,
      expectedDurationMin: data['expected_duration_min']! as int,
      isActive: true,
    );
    services.add(service);
    return service;
  }

  @override
  Future<ManagedService> updateService(
    String serviceId,
    Map<String, Object?> data,
  ) async {
    updatedServiceIds.add(serviceId);
    final index = services.indexWhere((service) => service.id == serviceId);
    final previous = services[index];
    final updated = ManagedService(
      id: previous.id,
      businessId: previous.businessId,
      name: data['name'] as String? ?? previous.name,
      expectedDurationMin:
          data['expected_duration_min'] as int? ?? previous.expectedDurationMin,
      isActive: data['is_active'] as bool? ?? previous.isActive,
    );
    services[index] = updated;
    return updated;
  }
}

class FakeQueueManagementRepository implements QueueManagementRepository {
  FakeQueueManagementRepository(this.dashboard);

  QueueDashboard dashboard;
  int dashboardCalls = 0;
  final List<String> queueActions = [];
  final List<(String, String)> ticketActions = [];
  int walkInsAdded = 0;

  @override
  Future<QueueDashboard> getDashboard(String businessId) async {
    dashboardCalls++;
    return dashboard;
  }

  @override
  Future<void> queueAction(String queueId, String action) async {
    queueActions.add(action);
  }

  @override
  Future<void> ticketAction(String ticketId, String action) async {
    ticketActions.add((ticketId, action));
  }

  @override
  Future<void> addWalkIn(String queueId, String name, String serviceId) async {
    walkInsAdded++;
  }
}

OwnerBusiness fakeOwnerBusiness() {
  return const OwnerBusiness(
    id: 'business-1',
    queueId: 'queue-1',
    name: 'Central Barber',
    category: 'BARBER',
    isActive: true,
  );
}

QueueDashboard fakeQueueDashboard({
  String status = 'CLOSED',
  QueueTicket? nowServing,
  List<QueueTicket> waitingList = const [],
}) {
  return QueueDashboard(
    queueId: 'queue-1',
    businessId: 'business-1',
    status: status,
    version: 1,
    sessionId: status == 'CLOSED' ? null : 'session-1',
    nowServing: nowServing,
    waitingList: waitingList,
    tickets: [?nowServing, ...waitingList],
    waitingCount: waitingList.length,
    calledCount: nowServing?.status == 'CALLED' ? 1 : 0,
    servingCount: nowServing?.status == 'SERVING' ? 1 : 0,
    totalCount: waitingList.length + (nowServing == null ? 0 : 1),
  );
}

QueueTicket fakeOwnerTicket({
  required String id,
  required int sequenceNo,
  required String status,
}) {
  return QueueTicket(
    id: id,
    queueId: 'queue-1',
    serviceId: 'service-1',
    sequenceNo: sequenceNo,
    status: status,
    ahead: 0,
    position: null,
    joinedAt: DateTime.utc(2026, 12, 12),
  );
}

ManagedService fakeManagedService({
  String id = 'service-1',
  String name = 'Haircut',
  bool isActive = true,
}) {
  return ManagedService(
    id: id,
    businessId: 'business-1',
    name: name,
    expectedDurationMin: 25,
    isActive: isActive,
  );
}
