import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/reports/application/reports_provider.dart';
import 'package:mobile/features/reports/data/report.dart';
import 'package:mobile/features/reports/data/report_repository.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_chip.dart';
import 'package:mobile/shared/widgets/neu_pill.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/neu_text_field.dart';

class ReportsHomeScreen extends ConsumerWidget {
  const ReportsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final reports = ref.watch(myReportsProvider);
    return Scaffold(
      appBar: const NeuAppBar(showBackButton: true),
      body: reports.when(
        loading: () => const LoadingState(),
        error: (error, stackTrace) => ErrorState(
          message: error is ApiException
              ? error.localizedMessage(strings)
              : strings.serverError,
          onRetry: () => ref.invalidate(myReportsProvider),
        ),
        data: (items) => ListView(
          key: const Key('reportsHome'),
          padding: const EdgeInsets.all(NeuSpacing.s16),
          children: [
            Text(
              strings.helpAndReports,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: NeuSpacing.s8),
            Text(strings.myReports),
            const SizedBox(height: NeuSpacing.s16),
            NeuButton(
              key: const Key('newReportButton'),
              label: strings.newReport,
              icon: Icons.add_rounded,
              onPressed: () => context.push(reportsNewPath),
            ),
            const SizedBox(height: NeuSpacing.s16),
            if (items.isEmpty)
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s20),
                child: Text(strings.noReports, textAlign: TextAlign.center),
              )
            else
              for (final report in items) ...[
                _ReportListTile(report: report),
                const SizedBox(height: NeuSpacing.s12),
              ],
          ],
        ),
      ),
    );
  }
}

class _ReportListTile extends StatelessWidget {
  const _ReportListTile({required this.report});

  final UserReport report;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: '${report.subject}, ${reportStatusLabel(strings, report.status)}',
      child: NeuSurface(
        padding: const EdgeInsets.all(NeuSpacing.s16),
        child: InkWell(
          key: Key('report-${report.id}'),
          borderRadius: BorderRadius.circular(NeuRadii.card),
          onTap: () => context.push('$reportsPath/${report.id}'),
          child: Padding(
            padding: const EdgeInsets.all(NeuSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.subject,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: NeuSpacing.s8),
                    NeuPill(label: reportStatusLabel(strings, report.status)),
                  ],
                ),
                const SizedBox(height: NeuSpacing.s8),
                Text(reportCategoryLabel(strings, report.category)),
                const SizedBox(height: NeuSpacing.s4),
                Text(
                  report.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReportFormScreen extends ConsumerStatefulWidget {
  const ReportFormScreen({
    this.relatedBusinessId,
    this.relatedTicketId,
    super.key,
  });

  final String? relatedBusinessId;
  final String? relatedTicketId;

  @override
  ConsumerState<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends ConsumerState<ReportFormScreen> {
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _category;
  bool _categoryError = false;
  bool _subjectError = false;
  bool _descriptionError = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(_onDescriptionChanged);
  }

  @override
  void dispose() {
    _descriptionController
      ..removeListener(_onDescriptionChanged)
      ..dispose();
    _subjectController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged() {
    if (_descriptionError) {
      final strings = AppLocalizations.of(context)!;
      _descriptionError = _descriptionErrorFor(strings) != null;
    }
    setState(() {});
  }

  String? _subjectErrorFor(AppLocalizations strings) {
    final text = _subjectController.text.trim();
    if (text.isEmpty) return strings.reportSubjectRequired;
    if (text.length > 120) return strings.reportSubjectTooLong;
    return null;
  }

  String? _descriptionErrorFor(AppLocalizations strings) {
    final text = _descriptionController.text.trim();
    if (text.isEmpty) return strings.reportDescriptionRequired;
    if (text.length > 2000) return strings.reportDescriptionTooLong;
    return null;
  }

  Future<void> _submit() async {
    final strings = AppLocalizations.of(context)!;
    final subjectError = _subjectErrorFor(strings);
    final descriptionError = _descriptionErrorFor(strings);
    setState(() {
      _categoryError = _category == null;
      _subjectError = subjectError != null;
      _descriptionError = descriptionError != null;
    });
    if (_category == null || subjectError != null || descriptionError != null) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(reportRepositoryProvider)
          .createReport(
            category: _category!,
            subject: _subjectController.text,
            description: _descriptionController.text,
            relatedBusinessId: widget.relatedBusinessId,
            relatedTicketId: widget.relatedTicketId,
          );
      ref.invalidate(myReportsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.reportSubmitted)));
      context.go(reportsPath);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.localizedMessage(strings))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final categories = <(String, String)>[
      ('COMPLAINT', strings.reportCategoryComplaint),
      ('QUERY', strings.reportCategoryQuery),
      ('BUG', strings.reportCategoryBug),
      ('SUGGESTION', strings.reportCategorySuggestion),
    ];

    return Scaffold(
      appBar: const NeuAppBar(showBackButton: true),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(NeuSpacing.s16),
          child: SizedBox(
            height: 56,
            child: NeuButton(
              key: const Key('submitReportButton'),
              label: strings.submitReport,
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(NeuSpacing.s16),
        children: [
          Text(
            strings.newReport,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: NeuSpacing.s20),
          Text(
            strings.reportCategory,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: NeuSpacing.s8),
          Wrap(
            spacing: NeuSpacing.s8,
            runSpacing: NeuSpacing.s8,
            children: [
              for (final (value, label) in categories)
                NeuChip(
                  key: Key('reportCategory-$value'),
                  label: label,
                  selected: _category == value,
                  onSelected: (selected) {
                    setState(() {
                      _category = selected ? value : null;
                      _categoryError = false;
                    });
                  },
                ),
            ],
          ),
          if (_categoryError)
            Padding(
              padding: const EdgeInsets.only(top: NeuSpacing.s4),
              child: Text(
                strings.reportCategoryRequired,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: NeuSpacing.s16),
          NeuTextField(
            fieldKey: const Key('reportSubjectField'),
            labelText: strings.reportSubject,
            controller: _subjectController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (!_subjectError) return;
              setState(() => _subjectError = _subjectErrorFor(strings) != null);
            },
          ),
          if (_subjectError)
            Padding(
              padding: const EdgeInsets.only(top: NeuSpacing.s4),
              child: Text(
                _subjectErrorFor(strings)!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: NeuSpacing.s16),
          NeuTextField(
            fieldKey: const Key('reportDescriptionField'),
            labelText: strings.reportDescription,
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            minLines: 4,
            maxLines: 6,
          ),
          if (_descriptionError)
            Padding(
              padding: const EdgeInsets.only(top: NeuSpacing.s4),
              child: Text(
                _descriptionErrorFor(strings)!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: NeuSpacing.s4),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              strings.reportDescriptionCounter(
                _descriptionController.text.length,
              ),
              key: const Key('reportDescriptionCounter'),
            ),
          ),
          if (widget.relatedBusinessId != null) ...[
            const SizedBox(height: NeuSpacing.s16),
            _RelatedContext(label: strings.reportRelatedBusiness),
          ],
          if (widget.relatedTicketId != null) ...[
            const SizedBox(height: NeuSpacing.s8),
            _RelatedContext(label: strings.reportRelatedTicket),
          ],
          const SizedBox(height: NeuSpacing.s24),
        ],
      ),
    );
  }
}

class _RelatedContext extends StatelessWidget {
  const _RelatedContext({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return NeuSurface(
      variant: NeuSurfaceVariant.inset,
      padding: const EdgeInsets.all(NeuSpacing.s12),
      child: Row(
        children: [
          const Icon(Icons.link_rounded, size: 18),
          const SizedBox(width: NeuSpacing.s8),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class ReportDetailScreen extends ConsumerStatefulWidget {
  const ReportDetailScreen({required this.reportId, super.key});

  final String reportId;

  @override
  ConsumerState<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends ConsumerState<ReportDetailScreen> {
  final _replyController = TextEditingController();
  bool _isSending = false;
  bool _replyError = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final body = _replyController.text.trim();
    setState(() => _replyError = body.isEmpty);
    if (body.isEmpty) return;

    setState(() => _isSending = true);
    final strings = AppLocalizations.of(context)!;
    try {
      await ref
          .read(reportRepositoryProvider)
          .addMessage(widget.reportId, body);
      _replyController.clear();
      ref.invalidate(reportDetailsProvider(widget.reportId));
      ref.invalidate(myReportsProvider);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.localizedMessage(strings))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final report = ref.watch(reportDetailsProvider(widget.reportId));
    return Scaffold(
      appBar: const NeuAppBar(showBackButton: true),
      body: report.when(
        loading: () => const LoadingState(),
        error: (error, stackTrace) => ErrorState(
          message: error is ApiException
              ? error.localizedMessage(strings)
              : strings.serverError,
          onRetry: () => ref.invalidate(reportDetailsProvider(widget.reportId)),
        ),
        data: (item) => _buildConversation(context, strings, item),
      ),
    );
  }

  Widget _buildConversation(
    BuildContext context,
    AppLocalizations strings,
    UserReport report,
  ) {
    final messages = report.messages
        .where((message) => !message.isInternalNote)
        .toList(growable: false);
    final isClosed = report.status == 'RESOLVED' || report.status == 'REJECTED';
    final locale = Localizations.localeOf(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            key: const Key('reportConversation'),
            padding: const EdgeInsets.all(NeuSpacing.s16),
            children: [
              Text(
                report.subject,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: NeuSpacing.s8),
              Wrap(
                spacing: NeuSpacing.s8,
                runSpacing: NeuSpacing.s8,
                children: [
                  NeuPill(label: reportStatusLabel(strings, report.status)),
                  NeuPill(label: reportCategoryLabel(strings, report.category)),
                ],
              ),
              const SizedBox(height: NeuSpacing.s16),
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s16),
                child: Text(report.description),
              ),
              const SizedBox(height: NeuSpacing.s16),
              if (messages.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: NeuSpacing.s16),
                  child: Text(
                    strings.reportNoMessages,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                for (final message in messages) ...[
                  _ConversationMessage(
                    message: message,
                    authorLabel: message.authorId == report.reporterId
                        ? strings.reportYou
                        : strings.reportSupport,
                    timestamp: DateFormat.yMMMd(locale.languageCode)
                        .add_jm()
                        .format(message.createdAt.toLocal()),
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                ],
            ],
          ),
        ),
        if (isClosed)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              NeuSpacing.s16,
              NeuSpacing.s8,
              NeuSpacing.s16,
              NeuSpacing.s16,
            ),
            child: Text(
              strings.reportRepliesClosed,
              textAlign: TextAlign.center,
            ),
          )
        else
          _ReplyComposer(
            controller: _replyController,
            isSending: _isSending,
            showRequiredError: _replyError,
            onChanged: () {
              if (_replyError) setState(() => _replyError = false);
            },
            onSend: _sendReply,
          ),
      ],
    );
  }
}

class _ConversationMessage extends StatelessWidget {
  const _ConversationMessage({
    required this.message,
    required this.authorLabel,
    required this.timestamp,
  });

  final ReportMessage message;
  final String authorLabel;
  final String timestamp;

  @override
  Widget build(BuildContext context) {
    return NeuSurface(
      padding: const EdgeInsets.all(NeuSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  authorLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              Text(timestamp, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: NeuSpacing.s8),
          Text(message.body),
        ],
      ),
    );
  }
}

class _ReplyComposer extends StatelessWidget {
  const _ReplyComposer({
    required this.controller,
    required this.isSending,
    required this.showRequiredError,
    required this.onChanged,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final bool showRequiredError;
  final VoidCallback onChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(NeuSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuTextField(
              fieldKey: const Key('reportReplyField'),
              labelText: strings.reportReply,
              hintText: strings.reportReplyHint,
              controller: controller,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              minLines: 2,
              maxLines: 4,
              onChanged: (_) => onChanged(),
            ),
            if (showRequiredError)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(top: NeuSpacing.s4),
                  child: Text(
                    strings.reportReplyRequired,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: NeuSpacing.s12),
            NeuButton(
              key: const Key('sendReportReplyButton'),
              label: strings.sendReportReply,
              icon: Icons.send_rounded,
              isLoading: isSending,
              onPressed: isSending ? null : onSend,
            ),
          ],
        ),
      ),
    );
  }
}

String reportStatusLabel(AppLocalizations strings, String status) {
  return switch (status) {
    'OPEN' => strings.reportStatusOpen,
    'IN_REVIEW' => strings.reportStatusInReview,
    'RESOLVED' => strings.reportStatusResolved,
    'REJECTED' => strings.reportStatusRejected,
    _ => status,
  };
}

String reportCategoryLabel(AppLocalizations strings, String category) {
  return switch (category) {
    'COMPLAINT' => strings.reportCategoryComplaint,
    'QUERY' => strings.reportCategoryQuery,
    'BUG' => strings.reportCategoryBug,
    'SUGGESTION' => strings.reportCategorySuggestion,
    _ => category,
  };
}
