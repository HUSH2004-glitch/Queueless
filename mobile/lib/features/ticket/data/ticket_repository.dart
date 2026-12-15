import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/ticket/data/ticket.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return ApiTicketRepository(ref.watch(apiClientProvider));
});

final customerTicketsProvider = FutureProvider.autoDispose<List<QueueTicket>>((
  ref,
) {
  return ref.watch(ticketRepositoryProvider).getMyTickets();
});

final ticketDetailsProvider = FutureProvider.autoDispose
    .family<QueueTicket, String>((ref, ticketId) {
      return ref.watch(ticketRepositoryProvider).getTicket(ticketId);
    });

abstract interface class TicketRepository {
  Future<QueueTicket> joinQueue(String queueId, String serviceId);
  Future<List<QueueTicket>> getMyTickets();
  Future<QueueTicket> getTicket(String ticketId);
  Future<QueueTicket> cancelTicket(String ticketId);
}

class ApiTicketRepository implements TicketRepository {
  const ApiTicketRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<QueueTicket> joinQueue(String queueId, String serviceId) async {
    final result = await _apiClient.post(
      'queues/$queueId/join',
      data: {'service_id': serviceId},
    );
    return QueueTicket.fromJson(result);
  }

  @override
  Future<List<QueueTicket>> getMyTickets() async {
    final result = await _apiClient.getList('tickets/me');
    return result.map(QueueTicket.fromJson).toList(growable: false);
  }

  @override
  Future<QueueTicket> getTicket(String ticketId) async {
    return QueueTicket.fromJson(await _apiClient.get('tickets/$ticketId'));
  }

  @override
  Future<QueueTicket> cancelTicket(String ticketId) async {
    final result = await _apiClient.post('tickets/$ticketId/cancel');
    return QueueTicket.fromJson(result);
  }
}
