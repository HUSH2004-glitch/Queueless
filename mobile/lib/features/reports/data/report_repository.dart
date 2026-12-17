import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/reports/data/report.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ApiReportRepository(ref.watch(apiClientProvider));
});

abstract interface class ReportRepository {
  Future<List<UserReport>> getMyReports();
  Future<UserReport> getReport(String reportId);
  Future<UserReport> createReport({
    required String category,
    required String subject,
    required String description,
    String? relatedBusinessId,
    String? relatedTicketId,
  });
  Future<UserReport> addMessage(String reportId, String body);
}

class ApiReportRepository implements ReportRepository {
  const ApiReportRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<UserReport>> getMyReports() async {
    final json = await _api.get(
      'reports/mine',
      queryParameters: const {'limit': 100, 'offset': 0},
    );
    final items = json['items'] as List<dynamic>;
    return items
        .map((item) => UserReport.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<UserReport> getReport(String reportId) async {
    return UserReport.fromJson(await _api.get('reports/$reportId'));
  }

  @override
  Future<UserReport> createReport({
    required String category,
    required String subject,
    required String description,
    String? relatedBusinessId,
    String? relatedTicketId,
  }) async {
    final json = await _api.post(
      'reports',
      data: {
        'category': category,
        'subject': subject.trim(),
        'description': description.trim(),
        'related_business_id': relatedBusinessId,
        'related_ticket_id': relatedTicketId,
      },
    );
    return UserReport.fromJson(json);
  }

  @override
  Future<UserReport> addMessage(String reportId, String body) async {
    final json = await _api.post(
      'reports/$reportId/messages',
      data: {'body': body.trim()},
    );
    return UserReport.fromJson(json);
  }
}
