import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/ticket/data/ticket.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:mobile/features/ticket/presentation/ticket_labels.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/language_switcher.dart';
import 'package:mobile/shared/widgets/loading_state.dart';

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
      appBar: AppBar(
        title: Text(strings.myTicketsTitle),
        actions: const [LanguageSwitcher()],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: tickets.when(
          loading: () => ListView(
            physics: AlwaysScrollableScrollPhysics(),
            children: const [SizedBox(height: 220, child: LoadingState())],
          ),
          error: (error, stack) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: 260,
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
                  children: [SizedBox(height: 260, child: _NoTicketsState())],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) => _TicketHistoryCard(
                    ticket: items[index],
                    onTap: () =>
                        context.push('$ticketsPath/${items[index].id}'),
                  ),
                ),
        ),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.noTicketsTitle),
            const SizedBox(height: 8),
            Text(strings.noTicketsBody, textAlign: TextAlign.center),
          ],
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
    return Card(
      child: ListTile(
        key: Key('ticket-${ticket.id}'),
        onTap: onTap,
        title: Text(strings.ticketNumber(ticket.sequenceNo)),
        subtitle: Text(
          '${strings.ticketStatus}: ${ticketStatusLabel(strings, ticket.status)}',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
