import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/network/ws_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/reports/data/report.dart';
import 'package:mobile/features/reports/data/report_repository.dart';
import 'package:mobile/features/reports/presentation/reports_screens.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/fake_ws_socket.dart';
import '../customer/fakes.dart';

class FakeReportRepository implements ReportRepository {
  FakeReportRepository({this.reports = const []});

  List<UserReport> reports;
  bool failList = false;
  bool failDetail = false;
  Completer<List<UserReport>>? pendingList;
  int listCalls = 0;
  String? createdCategory;
  String? createdSubject;
  String? createdDescription;
  String? createdBusinessId;
  String? createdTicketId;

  @override
  Future<List<UserReport>> getMyReports() async {
    listCalls++;
    if (failList) throw StateError('report list unavailable');
    final pending = pendingList;
    if (pending != null) return pending.future;
    return reports;
  }

  @override
  Future<UserReport> getReport(String reportId) async {
    if (failDetail) throw StateError('report detail unavailable');
    return reports.firstWhere((report) => report.id == reportId);
  }

  @override
  Future<UserReport> createReport({
    required String category,
    required String subject,
    required String description,
    String? relatedBusinessId,
    String? relatedTicketId,
  }) async {
    createdCategory = category;
    createdSubject = subject;
    createdDescription = description;
    createdBusinessId = relatedBusinessId;
    createdTicketId = relatedTicketId;
    final report = sampleReport(
      id: 'report-created',
      category: category,
      subject: subject,
      description: description,
    );
    reports = [report, ...reports];
    return report;
  }

  @override
  Future<UserReport> addMessage(String reportId, String body) async {
    final report = reports.firstWhere((item) => item.id == reportId);
    final updated = UserReport(
      id: report.id,
      reporterId: report.reporterId,
      category: report.category,
      subject: report.subject,
      description: report.description,
      status: report.status,
      createdAt: report.createdAt,
      updatedAt: DateTime.utc(2026, 12, 14),
      relatedBusinessId: report.relatedBusinessId,
      relatedTicketId: report.relatedTicketId,
      assignedAdminId: report.assignedAdminId,
      resolvedAt: report.resolvedAt,
      messages: [
        ...report.messages,
        ReportMessage(
          id: 'message-new',
          reportId: report.id,
          authorId: report.reporterId,
          body: body,
          isInternalNote: false,
          createdAt: DateTime.utc(2026, 12, 14),
        ),
      ],
    );
    reports = [
      for (final item in reports)
        if (item.id == reportId) updated else item,
    ];
    return updated;
  }
}

UserReport sampleReport({
  String id = 'report-1',
  String category = 'BUG',
  String subject = 'App issue',
  String description = 'The app closed unexpectedly.',
  String status = 'OPEN',
  List<ReportMessage> messages = const [],
}) {
  return UserReport(
    id: id,
    reporterId: 'customer-1',
    category: category,
    subject: subject,
    description: description,
    status: status,
    createdAt: DateTime.utc(2026, 12, 12),
    updatedAt: DateTime.utc(2026, 12, 12),
    messages: messages,
  );
}

class _OwnerAuthRepository extends FakeCustomerAuthRepository {
  @override
  Future<UserProfile?> restoreSession() async => const UserProfile(
    id: 'owner-1',
    email: 'owner@example.com',
    fullName: 'Test Owner',
    role: 'BUSINESS_OWNER',
    language: 'en',
    isActive: true,
  );
}

Widget _app({
  required FakeReportRepository reports,
  FakeCustomerAuthRepository? auth,
  FakeDiscoveryRepository? discovery,
  FakeTicketRepository? tickets,
}) {
  final sockets = FakeWsSocketHarness();
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        auth ?? FakeCustomerAuthRepository(),
      ),
      discoveryRepositoryProvider.overrideWithValue(
        discovery ?? FakeDiscoveryRepository(),
      ),
      ticketRepositoryProvider.overrideWithValue(
        tickets ?? FakeTicketRepository(),
      ),
      reportRepositoryProvider.overrideWithValue(reports),
      tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
      wsSocketConnectorProvider.overrideWithValue(sockets.connect),
      ownedBusinessProvider.overrideWith((ref) async => null),
    ],
    child: const QueueLessApp(),
  );
}

Future<void> _openReports(WidgetTester tester) async {
  final profileLabel = find.text('Profile');
  await tester.tap(
    profileLabel.evaluate().isEmpty
        ? find.text('پروفائل').last
        : profileLabel.last,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('openHelpAndReportsButton')));
  await tester.pumpAndSettle();
}

Future<void> _tapBack(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_back_rounded).last);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  final rect = tester.getRect(finder);
  final viewportHeight =
      tester.view.physicalSize.height / tester.view.devicePixelRatio;
  if (rect.bottom > viewportHeight || rect.top < 0) {
    await tester.drag(find.byType(ListView).last, const Offset(0, -320));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('help and reports covers empty, list, detail, and reply states', (
    tester,
  ) async {
    final repository = FakeReportRepository();
    await tester.pumpWidget(_app(reports: repository));
    await tester.pumpAndSettle();

    await _openReports(tester);
    expect(find.text('You have not sent any reports yet.'), findsOneWidget);
    expect(find.byKey(const Key('newReportButton')), findsOneWidget);
    await tester.tap(find.byKey(const Key('newReportButton')));
    await tester.pumpAndSettle();
    expect(find.byType(ReportFormScreen), findsOneWidget);
    expect(find.text('New report'), findsOneWidget);
    await _tapBack(tester);

    repository.reports = [
      sampleReport(
        messages: [
          ReportMessage(
            id: 'message-public',
            reportId: 'report-1',
            authorId: 'customer-1',
            body: 'I can provide more details.',
            isInternalNote: false,
            createdAt: DateTime.utc(2026, 12, 13),
          ),
          ReportMessage(
            id: 'message-internal',
            reportId: 'report-1',
            authorId: 'admin-1',
            body: 'Private staff note.',
            isInternalNote: true,
            createdAt: DateTime.utc(2026, 12, 13),
          ),
        ],
      ),
    ];
    await _tapBack(tester);
    await _openReports(tester);
    expect(find.text('App issue'), findsOneWidget);
    await tester.tap(find.byKey(const Key('report-report-1')));
    await tester.pumpAndSettle();
    expect(find.text('I can provide more details.'), findsOneWidget);
    expect(find.text('Private staff note.'), findsNothing);

    await tester.tap(find.byKey(const Key('sendReportReplyButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a message before sending.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('reportReplyField')),
      'Additional details',
    );
    await tester.tap(find.byKey(const Key('sendReportReplyButton')));
    await tester.pumpAndSettle();
    expect(find.text('Additional details'), findsOneWidget);
  });

  testWidgets('report form validates and business shortcut prefills context', (
    tester,
  ) async {
    final repository = FakeReportRepository();
    await tester.pumpWidget(
      _app(
        reports: repository,
        discovery: FakeDiscoveryRepository(
          businesses: [fakeBusiness()],
          details: fakeBusinessDetails(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('business-business-1')));
    await tester.pumpAndSettle();
    await _scrollTo(
      tester,
      find.byKey(const Key('reportBusinessProblemButton')),
    );
    await tester.tap(find.byKey(const Key('reportBusinessProblemButton')));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.byKey(const Key('submitReportButton')));
    await tester.tap(find.byKey(const Key('submitReportButton')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a report category.'), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('reportSubjectField')));
    expect(find.text('Enter a subject.'), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('reportDescriptionField')));
    expect(find.text('Describe the issue.'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reportCategory-COMPLAINT')));
    await _scrollTo(tester, find.byKey(const Key('reportSubjectField')));
    await tester.enterText(
      find.byKey(const Key('reportSubjectField')),
      List.filled(121, 'S').join(),
    );
    await _scrollTo(tester, find.byKey(const Key('reportDescriptionField')));
    await tester.enterText(
      find.byKey(const Key('reportDescriptionField')),
      List.filled(2001, 'D').join(),
    );
    await _scrollTo(tester, find.byKey(const Key('submitReportButton')));
    await tester.tap(find.byKey(const Key('submitReportButton')));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('reportSubjectField')));
    expect(find.text('Use 120 characters or fewer.'), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('reportDescriptionField')));
    expect(find.text('Use 2,000 characters or fewer.'), findsOneWidget);

    await _scrollTo(tester, find.byKey(const Key('reportSubjectField')));
    await tester.enterText(
      find.byKey(const Key('reportSubjectField')),
      'Queue issue',
    );
    await _scrollTo(tester, find.byKey(const Key('reportDescriptionField')));
    await tester.enterText(
      find.byKey(const Key('reportDescriptionField')),
      'The queue was not available.',
    );
    await _scrollTo(tester, find.byKey(const Key('reportDescriptionCounter')));
    expect(find.text('28/2000'), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('submitReportButton')));
    await tester.tap(find.byKey(const Key('submitReportButton')));
    await tester.pumpAndSettle();

    expect(repository.createdCategory, 'COMPLAINT');
    expect(repository.createdSubject, 'Queue issue');
    expect(repository.createdBusinessId, 'business-1');
    expect(repository.createdTicketId, isNull);
    expect(find.text('Queue issue'), findsOneWidget);
  });

  testWidgets('reports list has retry state and ticket shortcut prefills ID', (
    tester,
  ) async {
    final repository = FakeReportRepository()..failList = true;
    await tester.pumpWidget(
      _app(
        reports: repository,
        tickets: FakeTicketRepository(ticket: fakeTicket()),
      ),
    );
    await tester.pumpAndSettle();
    await _openReports(tester);
    expect(find.text('Something went wrong'), findsOneWidget);
    repository.failList = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('You have not sent any reports yet.'), findsOneWidget);

    await _tapBack(tester);
    await tester.tap(find.text('My tickets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-ticket-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticketDetails')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('ticketDetails')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('reportTicketProblemButton')),
    );
    await tester.tap(find.byKey(const Key('reportTicketProblemButton')));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('reportCategory-QUERY')));
    await tester.tap(find.byKey(const Key('reportCategory-QUERY')));
    await _scrollTo(tester, find.byKey(const Key('reportSubjectField')));
    await tester.enterText(
      find.byKey(const Key('reportSubjectField')),
      'Ticket question',
    );
    await _scrollTo(tester, find.byKey(const Key('reportDescriptionField')));
    await tester.enterText(
      find.byKey(const Key('reportDescriptionField')),
      'I have a question about my ticket.',
    );
    await _scrollTo(tester, find.byKey(const Key('submitReportButton')));
    await tester.tap(find.byKey(const Key('submitReportButton')));
    await tester.pumpAndSettle();
    expect(repository.createdTicketId, 'ticket-1');
    expect(repository.createdBusinessId, isNull);
  });

  testWidgets('owner can open reports and Urdu report center is RTL', (
    tester,
  ) async {
    final repository = FakeReportRepository();
    await tester.pumpWidget(
      _app(reports: repository, auth: _OwnerAuthRepository()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ownerHelpAndReportsButton')));
    await tester.pumpAndSettle();
    expect(find.text('You have not sent any reports yet.'), findsOneWidget);

    await _tapBack(tester);
    await tester.pumpWidget(
      _app(
        reports: repository,
        auth: FakeCustomerAuthRepository(language: 'ur'),
      ),
    );
    await tester.pumpAndSettle();
    await _openReports(tester);
    expect(find.text('مدد اور رپورٹس'), findsOneWidget);
    final context = tester.element(find.byKey(const Key('reportsHome')));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('closed report displays no reply composer', (tester) async {
    final repository = FakeReportRepository(
      reports: [sampleReport(status: 'RESOLVED')],
    );
    await tester.pumpWidget(_app(reports: repository));
    await tester.pumpAndSettle();
    await _openReports(tester);
    await tester.tap(find.byKey(const Key('report-report-1')));
    await tester.pumpAndSettle();
    expect(find.text('Replies are closed for this report.'), findsOneWidget);
    expect(find.byKey(const Key('sendReportReplyButton')), findsNothing);
  });

  testWidgets('report detail exposes error and retry states', (tester) async {
    final repository = FakeReportRepository(reports: [sampleReport()])
      ..failDetail = true;
    await tester.pumpWidget(_app(reports: repository));
    await tester.pumpAndSettle();
    await _openReports(tester);
    await tester.tap(find.byKey(const Key('report-report-1')));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);

    repository.failDetail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('The app closed unexpectedly.'), findsOneWidget);
  });

  testWidgets('reports center shows loading before its request completes', (
    tester,
  ) async {
    final repository = FakeReportRepository()
      ..pendingList = Completer<List<UserReport>>();
    await tester.pumpWidget(_app(reports: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openHelpAndReportsButton')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.pendingList!.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('You have not sent any reports yet.'), findsOneWidget);
  });
}
