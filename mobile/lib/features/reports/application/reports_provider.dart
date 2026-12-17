import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/reports/data/report.dart';
import 'package:mobile/features/reports/data/report_repository.dart';

final myReportsProvider = FutureProvider.autoDispose<List<UserReport>>((ref) {
  return ref.watch(reportRepositoryProvider).getMyReports();
});

final reportDetailsProvider = FutureProvider.autoDispose
    .family<UserReport, String>((ref, reportId) {
      return ref.watch(reportRepositoryProvider).getReport(reportId);
    });
