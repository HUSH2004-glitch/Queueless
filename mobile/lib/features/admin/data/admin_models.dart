class AdminOverview {
  const AdminOverview({required this.users, required this.businesses, required this.activeQueues, required this.openReports, required this.ticketsToday, required this.audit});
  final int users, businesses, activeQueues, openReports, ticketsToday;
  final List<AdminAudit> audit;
  factory AdminOverview.fromJson(Map<String, dynamic> json) => AdminOverview(
    users: json['users'] as int? ?? 0, businesses: json['businesses'] as int? ?? 0,
    activeQueues: json['active_queues'] as int? ?? 0, openReports: json['open_reports'] as int? ?? 0,
    ticketsToday: json['tickets_today'] as int? ?? 0,
    audit: ((json['latest_audit'] as List<dynamic>?) ?? const []).map((e) => AdminAudit.fromJson(e as Map<String, dynamic>)).toList(growable: false),
  );
}

class AdminAudit {
  const AdminAudit({required this.id, required this.action, required this.targetType, required this.reason, required this.createdAt});
  final String id, action, targetType, reason, createdAt;
  factory AdminAudit.fromJson(Map<String, dynamic> json) => AdminAudit(id: json['id'] as String, action: json['action'] as String, targetType: json['target_type'] as String, reason: json['reason'] as String, createdAt: json['created_at'] as String);
}

class AdminUser {
  const AdminUser({required this.id, required this.name, required this.email, required this.role, required this.active, this.reason});
  final String id, name, email, role; final bool active; final String? reason;
  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(id: j['id'] as String, name: j['full_name'] as String, email: j['email'] as String, role: j['role'] as String, active: j['is_active'] as bool, reason: j['suspended_reason'] as String?);
}

class AdminBusiness {
  const AdminBusiness({required this.id, required this.name, required this.category, required this.active, required this.verified, this.reason});
  final String id, name, category; final bool active, verified; final String? reason;
  factory AdminBusiness.fromJson(Map<String, dynamic> j) => AdminBusiness(id: j['id'] as String, name: j['name'] as String, category: j['category'] as String, active: j['is_active'] as bool, verified: j['is_verified'] as bool, reason: j['suspended_reason'] as String?);
}
