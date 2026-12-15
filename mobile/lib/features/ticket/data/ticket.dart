class EtaEstimate {
  const EtaEstimate({
    required this.estimateMin,
    required this.minMin,
    required this.maxMin,
    required this.confidence,
    required this.updatedAt,
  });

  final double estimateMin;
  final double minMin;
  final double maxMin;
  final String confidence;
  final DateTime updatedAt;

  factory EtaEstimate.fromJson(Map<String, dynamic> json) {
    return EtaEstimate(
      estimateMin: (json['estimate_min'] as num).toDouble(),
      minMin: (json['min_min'] as num).toDouble(),
      maxMin: (json['max_min'] as num).toDouble(),
      confidence: json['confidence'] as String,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class QueueTicket {
  const QueueTicket({
    required this.id,
    required this.queueId,
    required this.serviceId,
    required this.sequenceNo,
    required this.status,
    required this.ahead,
    required this.position,
    required this.joinedAt,
    this.eta,
    this.walkinName,
  });

  final String id;
  final String queueId;
  final String serviceId;
  final int sequenceNo;
  final String status;
  final int ahead;
  final int? position;
  final DateTime joinedAt;
  final EtaEstimate? eta;
  final String? walkinName;

  bool get canCancel => status == 'WAITING' || status == 'CALLED';

  factory QueueTicket.fromJson(Map<String, dynamic> json) {
    final etaJson = json['eta'];
    return QueueTicket(
      id: json['id'] as String,
      queueId: json['queue_id'] as String,
      serviceId: json['service_id'] as String,
      sequenceNo: json['sequence_no'] as int,
      status: json['status'] as String,
      ahead: json['ahead'] as int,
      position: json['position'] as int?,
      joinedAt: DateTime.parse(json['joined_at'] as String),
      eta: etaJson is Map<String, dynamic>
          ? EtaEstimate.fromJson(etaJson)
          : null,
      walkinName: json['walkin_name'] as String?,
    );
  }
}
