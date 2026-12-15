import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/discovery/data/business.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

class BusinessDetailsScreen extends ConsumerStatefulWidget {
  const BusinessDetailsScreen({required this.businessId, super.key});

  final String businessId;

  @override
  ConsumerState<BusinessDetailsScreen> createState() =>
      _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends ConsumerState<BusinessDetailsScreen> {
  String? _selectedServiceId;
  bool _isJoining = false;

  Future<void> _refresh() async {
    final _ = await ref.refresh(
      businessDetailsProvider(widget.businessId).future,
    );
  }

  Future<void> _join(BusinessDetails details) async {
    final queueId = details.business.queueId;
    final serviceId = _selectedServiceId;
    if (queueId == null || serviceId == null) return;

    setState(() => _isJoining = true);
    final strings = AppLocalizations.of(context)!;
    try {
      final ticket = await ref
          .read(ticketRepositoryProvider)
          .joinQueue(queueId, serviceId);
      ref.invalidate(customerTicketsProvider);
      if (mounted) context.go('$ticketsPath/${ticket.id}');
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.localizedMessage(strings))),
        );
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final details = ref.watch(businessDetailsProvider(widget.businessId));

    return Scaffold(
      appBar: AppBar(title: Text(strings.discoverTitle)),
      body: details.when(
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(
          message: error is ApiException
              ? error.localizedMessage(strings)
              : strings.businessNotFound,
          onRetry: () =>
              ref.invalidate(businessDetailsProvider(widget.businessId)),
        ),
        data: (details) => RefreshIndicator(
          onRefresh: _refresh,
          child: _buildDetails(context, strings, details),
        ),
      ),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    AppLocalizations strings,
    BusinessDetails details,
  ) {
    final business = details.business;
    final queueOpen = business.queueStatus == 'OPEN';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(business.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(_categoryLabel(strings, business.category)),
        if (business.address != null) ...[
          const SizedBox(height: 4),
          Text(business.address!),
        ],
        if (business.description != null) ...[
          const SizedBox(height: 12),
          Text(business.description!),
        ],
        const SizedBox(height: 16),
        Chip(
          label: Text(_queueLabel(strings, business.queueStatus)),
          avatar: Icon(
            queueOpen ? Icons.check_circle_outline : Icons.pause_circle_outline,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          strings.businessServices,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (details.services.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(strings.noServices),
          )
        else ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            key: const Key('serviceSelector'),
            initialValue: _selectedServiceId,
            decoration: InputDecoration(labelText: strings.chooseService),
            items: [
              for (final service in details.services)
                DropdownMenuItem(
                  value: service.id,
                  child: Text(
                    '${service.name} · ${strings.serviceDuration(service.expectedDurationMin)}',
                  ),
                ),
            ],
            onChanged: (serviceId) {
              setState(() => _selectedServiceId = serviceId);
            },
          ),
          const SizedBox(height: 16),
          if (!queueOpen)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(strings.queueNotOpen),
            ),
          PrimaryButton(
            key: const Key('joinQueueButton'),
            label: strings.joinQueue,
            isLoading: _isJoining,
            onPressed: queueOpen ? () => _join(details) : null,
          ),
        ],
      ],
    );
  }
}

String _categoryLabel(AppLocalizations strings, String category) {
  return switch (category) {
    'BARBER' => strings.categoryBarber,
    'SALON' => strings.categorySalon,
    'CLINIC' => strings.categoryClinic,
    'REPAIR' => strings.categoryRepair,
    'GOVERNMENT' => strings.categoryGovernment,
    _ => strings.categoryOther,
  };
}

String _queueLabel(AppLocalizations strings, String? status) {
  return switch (status) {
    'OPEN' => strings.queueOpen,
    'PAUSED' => strings.queuePaused,
    _ => strings.queueClosed,
  };
}
