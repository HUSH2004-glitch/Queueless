class UserReport {
  const UserReport({
    required this.id,
    required this.reporterId,
    required this.category,
    required this.subject,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
    this.relatedBusinessId,
    this.relatedTicketId,
    this.assignedAdminId,
    this.resolvedAt,
  });

  final String id;
  final String reporterId;
  final String category;
  final String subject;
  final String description;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ReportMessage> messages;
  final String? relatedBusinessId;
  final String? relatedTicketId;
  final String? assignedAdminId;
  final DateTime? resolvedAt;

  factory UserReport.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'] as List<dynamic>? ?? const [];
    return UserReport(
      id: json['id'] as String,
      reporterId: json['reporter_id'] as String,
      category: json['category'] as String,
      subject: json['subject'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      relatedBusinessId: json['related_business_id'] as String?,
      relatedTicketId: json['related_ticket_id'] as String?,
      assignedAdminId: json['assigned_admin_id'] as String?,
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
      messages: rawMessages
          .map(
            (message) =>
                ReportMessage.fromJson(message as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }
}

class ReportMessage {
  const ReportMessage({
    required this.id,
    required this.reportId,
    required this.authorId,
    required this.body,
    required this.isInternalNote,
    required this.createdAt,
  });

  final String id;
  final String reportId;
  final String authorId;
  final String body;
  final bool isInternalNote;
  final DateTime createdAt;

  factory ReportMessage.fromJson(Map<String, dynamic> json) {
    return ReportMessage(
      id: json['id'] as String,
      reportId: json['report_id'] as String,
      authorId: json['author_id'] as String,
      body: json['body'] as String,
      isInternalNote: json['is_internal_note'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
