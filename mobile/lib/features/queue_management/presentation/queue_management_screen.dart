import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';
import 'package:mobile/features/queue_management/application/queue_management_provider.dart';
import 'package:mobile/features/queue_management/data/queue_dashboard.dart';
import 'package:mobile/features/ticket/data/ticket.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/queue_connection_indicator.dart';

class QueueManagementScreen extends ConsumerStatefulWidget {
  const QueueManagementScreen({required this.business, super.key});

  final OwnerBusiness business;

  @override
  ConsumerState<QueueManagementScreen> createState() =>
      _QueueManagementScreenState();
}

class _QueueManagementScreenState extends ConsumerState<QueueManagementScreen> {
  bool _busy = false;
  String? _liveQueueId;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final dashboard = ref.watch(queueDashboardProvider(widget.business.id));
    final services = ref.watch(managedServicesProvider(widget.business.id));
    final loadedDashboard = dashboard.asData?.value;
    if (loadedDashboard != null) _liveQueueId = loadedDashboard.queueId;
    final queueId = _liveQueueId;
    if (queueId != null) {
      ref.watch(
        queueRealtimeProvider((
          businessId: widget.business.id,
          queueId: queueId,
        )),
      );
    }
    return dashboard.when(
      loading: () => const LoadingState(),
      error: (error, stackTrace) => ErrorState(
        message: error is ApiException
            ? error.localizedMessage(strings)
            : strings.serverError,
        onRetry: () =>
            ref.invalidate(queueDashboardProvider(widget.business.id)),
      ),
      data: (data) => _dashboardContent(strings, data, services),
    );
  }

  Widget _dashboardContent(
    AppLocalizations strings,
    QueueDashboard dashboard,
    AsyncValue<List<ManagedService>> services,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final buttonWidth = ((width - 56) / 2).clamp(140.0, 220.0);
    final activeServices =
        services.asData?.value
            .where((service) => service.isActive)
            .toList(growable: false) ??
        const <ManagedService>[];
    final canCallNext =
        dashboard.status == 'OPEN' &&
        dashboard.waitingList.isNotEmpty &&
        dashboard.nowServing == null;
    final canClose = dashboard.status == 'OPEN' || dashboard.status == 'PAUSED';
    final calledTicket = dashboard.nowServing?.status == 'CALLED'
        ? dashboard.nowServing
        : null;
    final servingTicket = dashboard.nowServing?.status == 'SERVING'
        ? dashboard.nowServing
        : null;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(queueDashboardProvider(widget.business.id));
        try {
          await ref.read(queueDashboardProvider(widget.business.id).future);
        } on ApiException catch (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.localizedMessage(strings))),
          );
        }
      },
      child: ListView(
        key: const PageStorageKey('queue-dashboard'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          QueueConnectionIndicator(queueId: dashboard.queueId),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.business.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Semantics(
                    container: true,
                    label: strings.queueStatusSemantics(
                      _queueLabel(strings, dashboard.status),
                    ),
                    child: ExcludeSemantics(
                      child: Chip(
                        key: const Key('queue-status'),
                        label: Text(_queueLabel(strings, dashboard.status)),
                        avatar: Icon(
                          dashboard.status == 'OPEN'
                              ? Icons.check_circle
                              : dashboard.status == 'PAUSED'
                              ? Icons.pause_circle
                              : Icons.lock_outline,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dashboard.nowServing?.status == 'CALLED'
                        ? strings.calledAtCounter
                        : strings.nowServingTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (dashboard.nowServing == null)
                    Text(strings.noActiveTicket)
                  else
                    _ticketSummary(strings, dashboard.nowServing!),
                  const SizedBox(height: 12),
                  Text(strings.waitingCount(dashboard.waitingCount)),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.nextUpTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (dashboard.nextUp == null)
                    Text(strings.noWaitingTickets)
                  else
                    _ticketSummary(strings, dashboard.nextUp!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.ownerQueueTitle,
            style: Theme.of(context).textTheme.titleMedium,
            semanticsLabel: strings.ownerQueueTitle,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _actionButton(
                key: const Key('queue-open'),
                label: strings.openQueueAction,
                width: buttonWidth,
                enabled: dashboard.status == 'CLOSED',
                onPressed: () => _runQueueAction(
                  strings,
                  dashboard,
                  'open',
                  strings.queueUpdated,
                ),
              ),
              _actionButton(
                key: const Key('queue-pause'),
                label: strings.pauseQueueAction,
                width: buttonWidth,
                enabled: dashboard.status == 'OPEN',
                onPressed: () => _runQueueAction(
                  strings,
                  dashboard,
                  'pause',
                  strings.queueUpdated,
                ),
              ),
              _actionButton(
                key: const Key('queue-resume'),
                label: strings.resumeQueueAction,
                width: buttonWidth,
                enabled: dashboard.status == 'PAUSED',
                onPressed: () => _runQueueAction(
                  strings,
                  dashboard,
                  'resume',
                  strings.queueUpdated,
                ),
              ),
              _actionButton(
                key: const Key('queue-close'),
                label: strings.closeQueueAction,
                width: buttonWidth,
                enabled: canClose,
                onPressed: () => _confirmAndRun(
                  title: strings.closeQueueConfirmTitle,
                  body: strings.closeQueueConfirmBody,
                  action: () => _runQueueAction(
                    strings,
                    dashboard,
                    'close',
                    strings.queueUpdated,
                  ),
                ),
              ),
              _actionButton(
                key: const Key('queue-call-next'),
                label: strings.callNextAction,
                width: buttonWidth,
                enabled: canCallNext,
                onPressed: () => _runQueueAction(
                  strings,
                  dashboard,
                  'call-next',
                  strings.ticketUpdated,
                ),
              ),
              _actionButton(
                key: const Key('queue-start-serving'),
                label: strings.startServingAction,
                width: buttonWidth,
                enabled: calledTicket != null,
                onPressed: () => _runTicketAction(
                  strings,
                  dashboard,
                  calledTicket!,
                  'serve',
                  strings.ticketUpdated,
                ),
              ),
              _actionButton(
                key: const Key('queue-complete'),
                label: strings.completeAction,
                width: buttonWidth,
                enabled: servingTicket != null,
                onPressed: () => _confirmAndRun(
                  title: strings.completeConfirmTitle,
                  body: strings.completeConfirmBody,
                  action: () => _runTicketAction(
                    strings,
                    dashboard,
                    servingTicket!,
                    'complete',
                    strings.ticketUpdated,
                  ),
                ),
              ),
              _actionButton(
                key: const Key('queue-no-show'),
                label: strings.noShowAction,
                width: buttonWidth,
                enabled: calledTicket != null,
                onPressed: () => _confirmAndRun(
                  title: strings.noShowConfirmTitle,
                  body: strings.noShowConfirmBody,
                  action: () => _runTicketAction(
                    strings,
                    dashboard,
                    calledTicket!,
                    'no-show',
                    strings.ticketUpdated,
                  ),
                ),
              ),
              _actionButton(
                key: const Key('queue-add-walk-in'),
                label: strings.addWalkInAction,
                width: buttonWidth,
                enabled:
                    dashboard.status == 'OPEN' && activeServices.isNotEmpty,
                onPressed: () => _addWalkIn(strings, dashboard, activeServices),
              ),
            ],
          ),
          if (dashboard.status == 'OPEN' && activeServices.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(strings.walkInNeedsService),
            ),
          if (services.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                services.error is ApiException
                    ? (services.error! as ApiException).localizedMessage(
                        strings,
                      )
                    : strings.serverError,
              ),
            ),
          const SizedBox(height: 20),
          Text(
            strings.waitingListTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (dashboard.waitingList.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(strings.noWaitingTickets),
              ),
            )
          else
            for (final ticket in dashboard.waitingList)
              Card(child: _ticketSummary(strings, ticket)),
        ],
      ),
    );
  }

  Widget _ticketSummary(AppLocalizations strings, QueueTicket ticket) {
    final title = ticket.walkinName ?? strings.ticketNumber(ticket.sequenceNo);
    final status = _ticketStatusLabel(strings, ticket.status);
    return Semantics(
      container: true,
      label: strings.ticketSummarySemantics(title, status),
      child: ExcludeSemantics(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(child: Text('${ticket.sequenceNo}')),
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(status),
          trailing: const Icon(Icons.chevron_right, size: 18),
        ),
      ),
    );
  }

  Widget _actionButton({
    required Key key,
    required String label,
    required double width,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      key: key,
      width: width,
      child: Semantics(
        button: true,
        enabled: enabled && !_busy,
        label: label,
        child: ExcludeSemantics(
          child: FilledButton(
            onPressed: enabled && !_busy ? onPressed : null,
            child: Text(label, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }

  Future<void> _runQueueAction(
    AppLocalizations strings,
    QueueDashboard dashboard,
    String action,
    String successMessage,
  ) async {
    await _runMutation(
      strings,
      successMessage,
      () => ref
          .read(queueManagementRepositoryProvider)
          .queueAction(dashboard.queueId, action),
    );
  }

  Future<void> _runTicketAction(
    AppLocalizations strings,
    QueueDashboard dashboard,
    QueueTicket ticket,
    String action,
    String successMessage,
  ) async {
    await _runMutation(
      strings,
      successMessage,
      () => ref
          .read(queueManagementRepositoryProvider)
          .ticketAction(ticket.id, action),
    );
  }

  Future<void> _runMutation(
    AppLocalizations strings,
    String successMessage,
    Future<void> Function() mutation,
  ) async {
    setState(() => _busy = true);
    try {
      await mutation();
      ref.invalidate(queueDashboardProvider(widget.business.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.localizedMessage(strings))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmAndRun({
    required String title,
    required String body,
    required Future<void> Function() action,
  }) async {
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.confirmAction),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await action();
  }

  Future<void> _addWalkIn(
    AppLocalizations strings,
    QueueDashboard dashboard,
    List<ManagedService> services,
  ) async {
    if (services.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.walkInNeedsService)));
      return;
    }
    final draft = await showDialog<_WalkInDraft>(
      context: context,
      builder: (context) => _WalkInDialog(services: services),
    );
    if (draft == null) return;
    await _runMutation(
      strings,
      strings.walkInAdded,
      () => ref
          .read(queueManagementRepositoryProvider)
          .addWalkIn(dashboard.queueId, draft.name, draft.serviceId),
    );
  }

  String _queueLabel(AppLocalizations strings, String status) {
    return switch (status) {
      'OPEN' => strings.queueOpen,
      'PAUSED' => strings.queuePaused,
      _ => strings.queueClosed,
    };
  }

  String _ticketStatusLabel(AppLocalizations strings, String status) {
    return switch (status) {
      'WAITING' => strings.statusWaiting,
      'CALLED' => strings.statusCalled,
      'SERVING' => strings.statusServing,
      'COMPLETED' => strings.statusCompleted,
      'CANCELLED' => strings.statusCancelled,
      'NO_SHOW' => strings.statusNoShow,
      _ => strings.statusExpired,
    };
  }
}

class _WalkInDraft {
  const _WalkInDraft(this.name, this.serviceId);

  final String name;
  final String serviceId;
}

class _WalkInDialog extends StatefulWidget {
  const _WalkInDialog({required this.services});

  final List<ManagedService> services;

  @override
  State<_WalkInDialog> createState() => _WalkInDialogState();
}

class _WalkInDialogState extends State<_WalkInDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _serviceId;

  @override
  void initState() {
    super.initState();
    _serviceId = widget.services.first.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(strings.walkInDialogTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('walk-in-name'),
              controller: _nameController,
              decoration: InputDecoration(labelText: strings.walkInNameField),
              validator: (value) => value == null || value.trim().isEmpty
                  ? strings.walkInNameRequired
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('walk-in-service'),
              initialValue: _serviceId,
              decoration: InputDecoration(labelText: strings.selectService),
              items: [
                for (final service in widget.services)
                  DropdownMenuItem(
                    value: service.id,
                    child: Text(service.name),
                  ),
              ],
              onChanged: (value) => setState(() => _serviceId = value),
              validator: (value) =>
                  value == null ? strings.selectService : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancelAction),
        ),
        FilledButton(
          key: const Key('confirm-walk-in'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _WalkInDraft(_nameController.text.trim(), _serviceId!),
            );
          },
          child: Text(strings.confirmAction),
        ),
      ],
    );
  }
}
