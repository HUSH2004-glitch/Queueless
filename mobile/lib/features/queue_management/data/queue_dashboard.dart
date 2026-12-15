import 'package:mobile/features/ticket/data/ticket.dart';

class QueueDashboard {
  const QueueDashboard({
    required this.queueId,
    required this.businessId,
    required this.status,
    required this.version,
    required this.waitingList,
    required this.tickets,
    required this.waitingCount,
    required this.calledCount,
    required this.servingCount,
    required this.totalCount,
    this.nowServing,
    this.sessionId,
  });

  final String queueId;
  final String businessId;
  final String status;
  final int version;
  final String? sessionId;
  final QueueTicket? nowServing;
  final List<QueueTicket> waitingList;
  final List<QueueTicket> tickets;
  final int waitingCount;
  final int calledCount;
  final int servingCount;
  final int totalCount;

  QueueTicket? get nextUp => waitingList.isEmpty ? null : waitingList.first;

  factory QueueDashboard.fromJson(Map<String, dynamic> json) {
    final nowServingJson = json['now_serving'];
    return QueueDashboard(
      queueId: json['queue_id'] as String,
      businessId: json['business_id'] as String,
      status: json['status'] as String,
      version: json['version'] as int,
      sessionId: json['session_id'] as String?,
      nowServing: nowServingJson is Map<String, dynamic>
          ? QueueTicket.fromJson(nowServingJson)
          : null,
      waitingList: (json['waiting_list'] as List<dynamic>)
          .map((item) => QueueTicket.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      tickets: (json['tickets'] as List<dynamic>)
          .map((item) => QueueTicket.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      waitingCount: json['waiting_count'] as int,
      calledCount: json['called_count'] as int,
      servingCount: json['serving_count'] as int,
      totalCount: json['total_count'] as int,
    );
  }
}
