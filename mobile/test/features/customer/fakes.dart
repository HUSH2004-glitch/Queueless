import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/discovery/data/business.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/ticket/data/ticket.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';

class FakeCustomerAuthRepository implements AuthRepository {
  FakeCustomerAuthRepository({
    this.accessibilityPreferences = AccessibilityPreferences.defaults,
    this.language = 'en',
  });

  AccessibilityPreferences accessibilityPreferences;
  String language;

  @override
  Future<UserProfile?> restoreSession() async => UserProfile(
    id: 'customer-1',
    email: 'customer@example.com',
    fullName: 'Test Customer',
    role: 'CUSTOMER',
    language: language,
    isActive: true,
    accessibilityPreferences: accessibilityPreferences,
  );

  @override
  Future<UserProfile> login(String email, String password) {
    throw UnimplementedError();
  }

  @override
  Future<UserProfile> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<UserProfile> updateLanguage(String language) async {
    this.language = language;
    return UserProfile(
      id: 'customer-1',
      email: 'customer@example.com',
      fullName: 'Test Customer',
      role: 'CUSTOMER',
      language: language,
      isActive: true,
      accessibilityPreferences: accessibilityPreferences,
    );
  }

  @override
  Future<UserProfile> updateAccessibilityPreferences(
    AccessibilityPreferences preferences,
  ) async {
    accessibilityPreferences = preferences;
    return UserProfile(
      id: 'customer-1',
      email: 'customer@example.com',
      fullName: 'Test Customer',
      role: 'CUSTOMER',
      language: language,
      isActive: true,
      accessibilityPreferences: preferences,
    );
  }

  @override
  Future<void> logout() async {}
}

class FakeDiscoveryRepository implements DiscoveryRepository {
  FakeDiscoveryRepository({
    this.businesses = const [],
    this.details,
    this.searchError,
  });

  final List<BusinessSummary> businesses;
  final BusinessDetails? details;
  final Object? searchError;
  String? lastQuery;
  String? lastCategory;
  String? requestedBusinessId;

  @override
  Future<List<BusinessSummary>> searchBusinesses({
    String query = '',
    String? category,
  }) async {
    lastQuery = query;
    lastCategory = category;
    if (searchError case final error?) throw error;
    return businesses;
  }

  @override
  Future<BusinessDetails> getBusinessDetails(String businessId) async {
    requestedBusinessId = businessId;
    if (details == null) throw StateError('business detail not configured');
    return details!;
  }
}

BusinessSummary fakeBusiness({
  String queueStatus = 'OPEN',
  double? distanceKm,
}) {
  return BusinessSummary(
    id: 'business-1',
    queueId: 'queue-1',
    name: 'Central Barber',
    category: 'BARBER',
    isActive: true,
    address: 'Main Street',
    queueStatus: queueStatus,
    distanceKm: distanceKm,
  );
}

BusinessDetails fakeBusinessDetails({String queueStatus = 'OPEN'}) {
  return BusinessDetails(
    business: fakeBusiness(queueStatus: queueStatus),
    services: const [
      BusinessService(
        id: 'service-1',
        businessId: 'business-1',
        name: 'Haircut',
        expectedDurationMin: 25,
        isActive: true,
      ),
    ],
  );
}

class FakeTicketRepository implements TicketRepository {
  FakeTicketRepository({QueueTicket? ticket}) : ticket = ticket ?? fakeTicket();

  QueueTicket ticket;
  String? joinedQueueId;
  String? joinedServiceId;
  int cancelCalls = 0;
  int ticketCalls = 0;

  @override
  Future<QueueTicket> joinQueue(String queueId, String serviceId) async {
    joinedQueueId = queueId;
    joinedServiceId = serviceId;
    ticket = fakeTicket(id: 'joined-ticket', sequenceNo: 4);
    return ticket;
  }

  @override
  Future<List<QueueTicket>> getMyTickets() async => [ticket];

  @override
  Future<QueueTicket> getTicket(String ticketId) async {
    ticketCalls++;
    return ticket;
  }

  @override
  Future<QueueTicket> cancelTicket(String ticketId) async {
    cancelCalls++;
    ticket = QueueTicket(
      id: ticket.id,
      queueId: ticket.queueId,
      serviceId: ticket.serviceId,
      sequenceNo: ticket.sequenceNo,
      status: 'CANCELLED',
      ahead: 0,
      position: null,
      joinedAt: ticket.joinedAt,
    );
    return ticket;
  }
}

QueueTicket fakeTicket({
  String id = 'ticket-1',
  int sequenceNo = 2,
  String status = 'WAITING',
}) {
  return QueueTicket(
    id: id,
    queueId: 'queue-1',
    serviceId: 'service-1',
    sequenceNo: sequenceNo,
    status: status,
    ahead: status == 'WAITING' ? 1 : 0,
    position: status == 'WAITING' ? 2 : null,
    joinedAt: DateTime.utc(2026, 12, 12),
    eta: status == 'WAITING'
        ? EtaEstimate(
            estimateMin: 12,
            minMin: 9,
            maxMin: 15,
            confidence: 'medium',
            updatedAt: DateTime.utc(2026, 12, 12),
          )
        : null,
  );
}
