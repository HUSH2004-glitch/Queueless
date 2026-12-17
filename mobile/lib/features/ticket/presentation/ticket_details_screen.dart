import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/numerals.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/features/accessibility/application/accessibility_provider.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/profile/application/profile_preferences_provider.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';
import 'package:mobile/features/ticket/data/ticket.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:mobile/features/ticket/presentation/ticket_labels.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_icon_button.dart';
import 'package:mobile/shared/widgets/neu_pill.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/position_dial.dart';
import 'package:mobile/shared/widgets/queue_connection_indicator.dart';
import 'package:mobile/shared/widgets/status_dot.dart';
import 'package:mobile/shared/widgets/ticket_plate.dart';
import 'package:mobile/shared/widgets/help_sheet.dart';

class TicketDetailsScreen extends ConsumerStatefulWidget {
  const TicketDetailsScreen({required this.ticketId, super.key});

  final String ticketId;

  @override
  ConsumerState<TicketDetailsScreen> createState() =>
      _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends ConsumerState<TicketDetailsScreen> {
  bool _isCancelling = false;
  String? _liveQueueId;
  String? _lastObservedStatus;

  @override
  void didUpdateWidget(covariant TicketDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticketId != widget.ticketId) {
      _liveQueueId = null;
      _lastObservedStatus = null;
    }
  }

  Future<void> _refresh() async {
    final _ = await ref.refresh(ticketDetailsProvider(widget.ticketId).future);
  }

  Future<void> _cancelTicket(QueueTicket ticket) async {
    final strings = AppLocalizations.of(context)!;
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.cancelTicketTitle),
        content: Text(strings.cancelTicketBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.keepTicket),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.leaveQueue),
          ),
        ],
      ),
    );
    if (shouldCancel != true || !mounted) return;

    setState(() => _isCancelling = true);
    try {
      await ref.read(ticketRepositoryProvider).cancelTicket(ticket.id);
      ref.invalidate(ticketDetailsProvider(ticket.id));
      ref.invalidate(customerTicketsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.ticketCancelled)));
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.localizedMessage(strings))),
        );
      }
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    final locale = Localizations.localeOf(context);
    final useUrduNumerals =
        ref.watch(profilePreferencesProvider).asData?.value.urduNumerals ??
        false;

    ref.listen(ticketDetailsProvider(widget.ticketId), (previous, next) {
      final updated = next.asData?.value;
      if (updated == null) return;
      final previousStatus =
          _lastObservedStatus ?? previous?.asData?.value.status;
      _lastObservedStatus = updated.status;
      if (previousStatus == 'WAITING' && updated.status == 'CALLED') {
        unawaited(_announceTurn());
      }
    });

    final ticketAsync = ref.watch(ticketDetailsProvider(widget.ticketId));
    final loadedTicket = ticketAsync.asData?.value;
    if (loadedTicket != null) _liveQueueId = loadedTicket.queueId;
    final queueId = _liveQueueId;
    if (queueId != null) {
      ref.watch(
        ticketRealtimeProvider((ticketId: widget.ticketId, queueId: queueId)),
      );
    }

    return Scaffold(
      appBar: NeuAppBar(
        showBackButton: true,
        onAccessibilityPressed: () => openAccessibilitySettings(context),
      ),
      body: ticketAsync.when(
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(
          message:
              error is ApiException && error.kind == ApiFailureKind.unauthorized
              ? error.localizedMessage(strings)
              : strings.ticketNotFound,
          onRetry: () => ref.invalidate(ticketDetailsProvider(widget.ticketId)),
        ),
        data: (ticket) {
          final statusText = ticketStatusLabel(strings, ticket.status);
          final statusTone = switch (ticket.status) {
            'CALLED' || 'SERVING' => StatusDotTone.success,
            'WAITING' => StatusDotTone.accent,
            'CANCELLED' || 'NO_SHOW' || 'EXPIRED' => StatusDotTone.danger,
            _ => StatusDotTone.muted,
          };

          final eta = ticket.eta;
          final etaEstimateLabel = eta != null
              ? formatLocaleDigits(
                  strings.estimatedWaitShort(_formatMinutes(eta.estimateMin)),
                  locale: locale,
                  useUrduNumerals: useUrduNumerals,
                )
              : statusText;

          final aheadText = formatLocaleDigits(
            strings.peopleAheadCaps(ticket.ahead),
            locale: locale,
            useUrduNumerals: useUrduNumerals,
          );
          final rangeText = eta != null
              ? formatLocaleDigits(
                  strings.rangeCaps(
                    _formatMinutes(eta.minMin),
                    _formatMinutes(eta.maxMin),
                  ),
                  locale: locale,
                  useUrduNumerals: useUrduNumerals,
                )
              : null;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              key: const Key('ticketDetails'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                NeuSpacing.s16,
                NeuSpacing.s8,
                NeuSpacing.s16,
                NeuSpacing.s24,
              ),
              children: [
                QueueConnectionIndicator(queueId: ticket.queueId),
                const SizedBox(height: NeuSpacing.s12),
                TicketPlate(
                  businessName: ticket.walkinName ?? strings.myTicketsTitle,
                  ticketNumber: ticket.sequenceNo,
                  ticketPrefix: strings.ticketCaps,
                  statusLabel: statusText,
                  statusTone: statusTone,
                  semanticsLabel: strings.ticketSummarySemantics(
                    strings.ticketNumber(ticket.sequenceNo),
                    statusText,
                  ),
                ),
                if (ticket.position != null) ...[
                  const SizedBox(height: NeuSpacing.s24),
                  Center(
                    child: PositionDial(
                      position: ticket.position!,
                      size: 242,
                      progress: ticket.status == 'WAITING' ? 0.35 : 1.0,
                      positionLabel: strings.positionCaps,
                      etaText: etaEstimateLabel,
                      semanticsLabel: strings.ticketFactSemantics(
                        strings.ticketPosition,
                        '${ticket.position}, $etaEstimateLabel',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: NeuSpacing.s20),
                if ((ref.watch(profilePreferencesProvider).asData?.value ??
                            UserPreferences.defaults)
                        .remindersEnabled &&
                    (ref.watch(profilePreferencesProvider).asData?.value ??
                            UserPreferences.defaults)
                        .reminderMinutes
                        .isNotEmpty) ...[
                  NeuSurface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NeuSpacing.s16,
                      vertical: NeuSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        const StatusDot(tone: StatusDotTone.success, size: 10),
                        const SizedBox(width: NeuSpacing.s12),
                        Expanded(
                          child: Text(
                            strings.reminderArmed(
                              (ref
                                          .watch(profilePreferencesProvider)
                                          .asData
                                          ?.value ??
                                      UserPreferences.defaults)
                                  .reminderMinutes
                                  .join(' and '),
                            ),
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: tokens.text,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                ],
                Wrap(
                  spacing: NeuSpacing.s12,
                  runSpacing: NeuSpacing.s8,
                  children: [
                    NeuPill(
                      key: Key('ticket-fact-${strings.peopleAhead}'),
                      label: aheadText,
                      mono: true,
                      semanticsLabel: strings.ticketFactSemantics(
                        strings.peopleAhead,
                        ticket.ahead.toString(),
                      ),
                    ),
                    if (rangeText != null)
                      NeuPill(
                        label: rangeText,
                        mono: true,
                        semanticsLabel: strings.etaRange(
                          _formatMinutes(eta!.minMin),
                          _formatMinutes(eta.maxMin),
                        ),
                      ),
                  ],
                ),
                if (eta != null) ...[
                  const SizedBox(height: NeuSpacing.s8),
                  Text(
                    confidenceLabel(strings, eta.confidence),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (ticket.canCancel) ...[
                  const SizedBox(height: NeuSpacing.s24),
                  NeuSurface(
                    padding: const EdgeInsets.all(NeuSpacing.s16),
                    child: NeuButton(
                      key: const Key('cancelTicketButton'),
                      label: strings.leaveQueue,
                      variant: NeuButtonVariant.danger,
                      isLoading: _isCancelling,
                      onPressed: () => _cancelTicket(ticket),
                    ),
                  ),
                ],
                const SizedBox(height: NeuSpacing.s16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.ticketHelpBody,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: tokens.muted),
                      ),
                    ),
                    const SizedBox(width: NeuSpacing.s8),
                    NeuIconButton(
                      tooltip: strings.helpTitle,
                      icon: Icons.help_outline_rounded,
                      onPressed: () => HelpSheet.show(
                        context: context,
                        title: strings.helpTitle,
                        message: strings.ticketHelpBody,
                        closeLabel: strings.closeAction,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NeuSpacing.s16),
                NeuButton(
                  key: const Key('reportTicketProblemButton'),
                  label: strings.reportProblem,
                  variant: NeuButtonVariant.secondary,
                  icon: Icons.flag_outlined,
                  onPressed: () =>
                      context.push(reportCreateLocation(ticketId: ticket.id)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _announceTurn() async {
    final user = ref.read(authProvider).asData?.value;
    final prefs = ref.read(profilePreferencesProvider).asData?.value;
    final enabled =
        (prefs?.voiceEnabled ?? false) ||
        user?.accessibilityPreferences.announcementFrequency ==
            AnnouncementFrequency.once;
    if (!enabled) return;

    try {
      await ref
          .read(turnAnnouncementServiceProvider)
          .speak(
            AppLocalizations.of(context)!.yourTurnIsNext,
            user?.language ?? 'en',
          );
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.speechUnavailable),
        ),
      );
    }
  }
}

String _formatMinutes(double value) {
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}
