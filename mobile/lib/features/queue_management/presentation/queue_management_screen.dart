import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';
import 'package:mobile/features/queue_management/application/queue_management_provider.dart';
import 'package:mobile/features/queue_management/data/queue_dashboard.dart';
import 'package:mobile/features/ticket/data/ticket.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/queue_connection_indicator.dart';
import 'package:mobile/shared/widgets/status_dot.dart';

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
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final oneColumn = width < 500 || largeText;
    final buttonWidth = oneColumn
        ? (width - 32).clamp(200.0, 520.0)
        : ((width - 56) / 2).clamp(140.0, 220.0);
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
          NeuSurface(
            padding: const EdgeInsets.all(NeuSpacing.s16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final title = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.ownerCounterTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: NeuSpacing.s4),
                    Text(
                      strings.ownerCounterSubtitle(widget.business.name),
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: QueuelessTokens.of(context).muted),
                    ),
                  ],
                );
                final status = Semantics(
                  container: true,
                  excludeSemantics: true,
                  label: strings.queueStatusSemantics(
                    _queueLabel(strings, dashboard.status),
                  ),
                  child: NeuSurface(
                    key: const Key('queue-status'),
                    variant: NeuSurfaceVariant.flat,
                    borderRadius: NeuRadii.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: NeuSpacing.s12,
                      vertical: NeuSpacing.s8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusDot(
                          tone: dashboard.status == 'OPEN'
                              ? StatusDotTone.success
                              : dashboard.status == 'PAUSED'
                              ? StatusDotTone.warning
                              : StatusDotTone.muted,
                        ),
                        const SizedBox(width: NeuSpacing.s8),
                        Text(_queueLabel(strings, dashboard.status)),
                      ],
                    ),
                  ),
                );
                if (constraints.maxWidth < 420) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      title,
                      const SizedBox(height: NeuSpacing.s12),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: status,
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: title),
                    status,
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: NeuSpacing.s16),
          NeuSurface(
            variant: NeuSurfaceVariant.inset,
            padding: const EdgeInsets.all(NeuSpacing.s16),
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
                  _counterTicket(strings, dashboard.nowServing!),
              ],
            ),
          ),
          const SizedBox(height: NeuSpacing.s16),
          Row(
            children: [
              Expanded(
                child: _statBlock(
                  strings.waitingCount(dashboard.waitingCount),
                  dashboard.waitingCount,
                ),
              ),
              const SizedBox(width: NeuSpacing.s12),
              Expanded(
                child: _statBlock(strings.activeTickets, dashboard.totalCount),
              ),
            ],
          ),
          const SizedBox(height: NeuSpacing.s16),
          NeuSurface(
            padding: const EdgeInsets.all(NeuSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: NeuSpacing.s8,
                  children: [
                    Text(
                      strings.nextUpTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      strings.queueOptions,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: QueuelessTokens.of(context).accent),
                    ),
                  ],
                ),
                const SizedBox(height: NeuSpacing.s8),
                if (dashboard.nextUp == null)
                  Text(strings.noWaitingTickets)
                else
                  _ticketSummary(strings, dashboard.nextUp!),
              ],
            ),
          ),
          const SizedBox(height: NeuSpacing.s16),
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
                disabledReason: dashboard.nowServing != null
                    ? strings.callNextDisabledReason
                    : null,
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
                variant: NeuButtonVariant.cta,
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
            NeuSurface(
              padding: const EdgeInsets.all(NeuSpacing.s16),
              child: Text(strings.noWaitingTickets),
            )
          else
            for (final ticket in dashboard.waitingList)
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s16),
                child: _ticketSummary(strings, ticket),
              ),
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
        child: Row(
          children: [
            NeuSurface(
              variant: NeuSurfaceVariant.inset,
              width: 64,
              height: 64,
              borderRadius: NeuRadii.button,
              child: Center(
                child: Text(
                  '#${ticket.sequenceNo.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFamily: NeuFonts.mono,
                    color: QueuelessTokens.of(context).accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: NeuSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: NeuSpacing.s4),
                  Text(
                    status,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: QueuelessTokens.of(context).muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: QueuelessTokens.of(context).muted),
          ],
        ),
      ),
    );
  }

  Widget _counterTicket(AppLocalizations strings, QueueTicket ticket) {
    final title = strings.ticketNumber(ticket.sequenceNo);
    final status = _ticketStatusLabel(strings, ticket.status);
    return Column(
      children: [
        const SizedBox(height: NeuSpacing.s8),
        Text(
          strings.nowServingCaps,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: QueuelessTokens.of(context).accent,
            fontFamily: NeuFonts.mono,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: NeuSpacing.s4),
        Text(
          title,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontFamily: NeuFonts.mono,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: NeuSpacing.s4),
        Text(ticket.walkinName ?? status),
        const SizedBox(height: NeuSpacing.s12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: NeuSpacing.s8,
          children: [
            Text(strings.nextCaps),
            Text(strings.waitingCount(ticket.ahead)),
          ],
        ),
      ],
    );
  }

  Widget _statBlock(String label, int value) {
    return NeuSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: NeuSpacing.s12,
        vertical: NeuSpacing.s16,
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontFamily: NeuFonts.mono,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: NeuSpacing.s4),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _actionButton({
    required Key key,
    required String label,
    required double width,
    required bool enabled,
    required VoidCallback onPressed,
    NeuButtonVariant variant = NeuButtonVariant.secondary,
    String? disabledReason,
  }) {
    return SizedBox(
      key: key,
      width: width,
      child: Column(
        children: [
          NeuButton(
            label: label,
            icon: _actionIcon(label),
            variant: variant,
            onPressed: enabled && !_busy ? onPressed : null,
            expand: true,
          ),
          if (!enabled && disabledReason != null) ...[
            const SizedBox(height: NeuSpacing.s4),
            Text(
              disabledReason,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: QueuelessTokens.of(context).muted),
            ),
          ],
        ],
      ),
    );
  }

  IconData _actionIcon(String label) {
    final strings = AppLocalizations.of(context)!;
    if (label == strings.pauseQueueAction) return Icons.pause;
    if (label == strings.resumeQueueAction) return Icons.play_arrow;
    if (label == strings.callNextAction) return Icons.arrow_forward;
    if (label == strings.startServingAction) return Icons.play_circle_outline;
    if (label == strings.completeAction) return Icons.check;
    if (label == strings.noShowAction) return Icons.block;
    if (label == strings.addWalkInAction) return Icons.add;
    if (label == strings.closeQueueAction) return Icons.stop_circle_outlined;
    return Icons.open_in_new;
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
