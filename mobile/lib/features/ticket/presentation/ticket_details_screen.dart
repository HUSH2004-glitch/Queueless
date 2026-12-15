import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/ticket/data/ticket.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:mobile/features/ticket/presentation/ticket_labels.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/language_switcher.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

class TicketDetailsScreen extends ConsumerStatefulWidget {
  const TicketDetailsScreen({required this.ticketId, super.key});

  final String ticketId;

  @override
  ConsumerState<TicketDetailsScreen> createState() =>
      _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends ConsumerState<TicketDetailsScreen> {
  bool _isCancelling = false;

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
            child: Text(strings.cancelTicket),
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
    final ticket = ref.watch(ticketDetailsProvider(widget.ticketId));

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.myTicketsTitle),
        actions: const [LanguageSwitcher()],
      ),
      body: ticket.when(
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(
          message:
              error is ApiException && error.kind == ApiFailureKind.unauthorized
              ? error.localizedMessage(strings)
              : strings.ticketNotFound,
          onRetry: () => ref.invalidate(ticketDetailsProvider(widget.ticketId)),
        ),
        data: (ticket) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            key: const Key('ticketDetails'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                strings.ticketNumber(ticket.sequenceNo),
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _TicketFact(
                label: strings.ticketStatus,
                value: ticketStatusLabel(strings, ticket.status),
              ),
              if (ticket.position != null)
                _TicketFact(
                  label: strings.ticketPosition,
                  value: ticket.position.toString(),
                ),
              _TicketFact(
                label: strings.peopleAhead,
                value: ticket.ahead.toString(),
              ),
              if (ticket.eta case final eta?) ...[
                const SizedBox(height: 12),
                Text(
                  strings.etaEstimate(_formatMinutes(eta.estimateMin)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  strings.etaRange(
                    _formatMinutes(eta.minMin),
                    _formatMinutes(eta.maxMin),
                  ),
                ),
                const SizedBox(height: 4),
                Text(confidenceLabel(strings, eta.confidence)),
              ],
              if (ticket.canCancel) ...[
                const SizedBox(height: 28),
                PrimaryButton(
                  key: const Key('cancelTicketButton'),
                  label: strings.cancelTicket,
                  isLoading: _isCancelling,
                  onPressed: () => _cancelTicket(ticket),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketFact extends StatelessWidget {
  const _TicketFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(value, key: Key('ticket-fact-$label')),
      ),
    );
  }
}

String _formatMinutes(double value) {
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}
