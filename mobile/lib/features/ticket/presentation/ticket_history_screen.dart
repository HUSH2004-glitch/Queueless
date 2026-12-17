import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/features/ticket/data/ticket.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:mobile/features/ticket/presentation/ticket_labels.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/status_dot.dart';
import 'package:mobile/shared/widgets/ticket_plate.dart';

class TicketHistoryScreen extends ConsumerWidget {
  const TicketHistoryScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    final _ = await ref.refresh(customerTicketsProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final tickets = ref.watch(customerTicketsProvider);

    return Scaffold(
      appBar: NeuAppBar(
        onAccessibilityPressed: () => openAccessibilitySettings(context),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              NeuSpacing.s16,
              NeuSpacing.s8,
              NeuSpacing.s16,
              NeuSpacing.s8,
            ),
            child: Text(
              strings.myTicketsTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refresh(ref),
              child: tickets.when(
                loading: () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 220, child: LoadingState()),
                  ],
                ),
                error: (error, stack) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 280,
                      child: ErrorState(
                        message: error is ApiException
                            ? error.localizedMessage(strings)
                            : strings.serverError,
                        onRetry: () => ref.invalidate(customerTicketsProvider),
                      ),
                    ),
                  ],
                ),
                data: (items) => items.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 260, child: _NoTicketsState()),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(NeuSpacing.s16),
                        itemCount: items.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: NeuSpacing.s16),
                        itemBuilder: (context, index) => _TicketHistoryCard(
                          ticket: items[index],
                          onTap: () =>
                              context.push('$ticketsPath/${items[index].id}'),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoTicketsState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NeuSpacing.s24),
        child: NeuSurface(
          padding: const EdgeInsets.all(NeuSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.noTicketsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: NeuSpacing.s8),
              Text(strings.noTicketsBody, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketHistoryCard extends StatelessWidget {
  const _TicketHistoryCard({required this.ticket, required this.onTap});

  final QueueTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ticketNumber = strings.ticketNumber(ticket.sequenceNo);
    final ticketStatus = ticketStatusLabel(strings, ticket.status);
    final tone = switch (ticket.status) {
      'CALLED' || 'SERVING' => StatusDotTone.success,
      'WAITING' => StatusDotTone.accent,
      'CANCELLED' || 'NO_SHOW' || 'EXPIRED' => StatusDotTone.danger,
      _ => StatusDotTone.muted,
    };

    return TicketPlate(
      key: Key('ticket-${ticket.id}'),
      businessName: ticket.walkinName ?? strings.myTicketsTitle,
      ticketNumber: ticket.sequenceNo,
      ticketPrefix: strings.ticketCaps,
      statusLabel: ticketStatus,
      statusTone: tone,
      onTap: onTap,
      semanticsLabel: strings.ticketSummarySemantics(
        ticketNumber,
        ticketStatus,
      ),
    );
  }
}
