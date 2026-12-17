import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/localized_text.dart';
import 'package:mobile/core/l10n/numerals.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/features/discovery/data/business.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/features/profile/application/profile_preferences_provider.dart';
import 'package:mobile/features/ticket/data/ticket_repository.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_pill.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/status_dot.dart';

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
      appBar: NeuAppBar(
        showBackButton: true,
        onAccessibilityPressed: () => openAccessibilitySettings(context),
      ),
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
    final tokens = QueuelessTokens.of(context);
    final locale = Localizations.localeOf(context);
    final useUrduNumerals =
        ref.watch(profilePreferencesProvider).asData?.value.urduNumerals ??
        false;
    final business = details.business;
    final queueOpen = business.queueStatus == 'OPEN';
    final isPaused = business.queueStatus == 'PAUSED';
    final statusTone = queueOpen
        ? StatusDotTone.success
        : (isPaused ? StatusDotTone.warning : StatusDotTone.danger);

    return ListView(
      padding: const EdgeInsets.all(NeuSpacing.s16),
      children: [
        NeuSurface(
          padding: const EdgeInsets.all(NeuSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      localizedText(
                        english: business.name,
                        urdu: business.nameUr,
                        languageCode: Localizations.localeOf(context).languageCode,
                      ),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(width: NeuSpacing.s8),
                  NeuPill(
                    label: _queueLabel(strings, business.queueStatus),
                    leading: StatusDot(tone: statusTone, size: 8),
                  ),
                ],
              ),
              const SizedBox(height: NeuSpacing.s8),
              Text(
                _categoryLabel(strings, business.category),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (business.address != null) ...[
                const SizedBox(height: NeuSpacing.s4),
                Text(
                  business.address!,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: tokens.muted),
                ),
              ],
              if (business.description != null) ...[
                const SizedBox(height: NeuSpacing.s12),
                Text(
                  localizedText(
                    english: business.description!,
                    urdu: business.descriptionUr,
                    languageCode: Localizations.localeOf(context).languageCode,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: NeuSpacing.s20),
        NeuSurface(
          padding: const EdgeInsets.all(NeuSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.businessServices,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (details.services.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: NeuSpacing.s16),
                  child: Text(strings.noServices),
                )
              else ...[
                const SizedBox(height: NeuSpacing.s12),
                NeuSurface(
                  variant: NeuSurfaceVariant.inset,
                  borderRadius: NeuRadii.button,
                  padding: const EdgeInsets.symmetric(
                    horizontal: NeuSpacing.s12,
                    vertical: NeuSpacing.s4,
                  ),
                  child: DropdownButtonFormField<String>(
                    key: const Key('serviceSelector'),
                    initialValue: _selectedServiceId,
                    decoration: InputDecoration(
                      labelText: strings.chooseService,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    items: [
                      for (final service in details.services)
                        DropdownMenuItem(
                          value: service.id,
                          child: Text(
                            formatLocaleDigits(
                              [
                                localizedText(
                                  english: service.name,
                                  urdu: service.nameUr,
                                  languageCode: Localizations.localeOf(context).languageCode,
                                ),
                                strings.serviceDuration(service.expectedDurationMin),
                              ].join(' · '),
                              locale: locale,
                              useUrduNumerals: useUrduNumerals,
                            ),
                          ),
                        ),
                    ],
                    onChanged: (serviceId) {
                      setState(() => _selectedServiceId = serviceId);
                    },
                  ),
                ),
                const SizedBox(height: NeuSpacing.s16),
                if (!queueOpen)
                  Padding(
                    padding: const EdgeInsets.only(bottom: NeuSpacing.s12),
                    child: Text(
                      strings.queueNotOpen,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: tokens.warning),
                    ),
                  ),
                NeuButton(
                  key: const Key('joinQueueButton'),
                  label: strings.joinQueue,
                  variant: NeuButtonVariant.primary,
                  isLoading: _isJoining,
                  onPressed: queueOpen ? () => _join(details) : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: NeuSpacing.s16),
        NeuButton(
          key: const Key('reportBusinessProblemButton'),
          label: strings.reportProblem,
          variant: NeuButtonVariant.secondary,
          icon: Icons.flag_outlined,
          onPressed: () =>
              context.push(reportCreateLocation(businessId: business.id)),
        ),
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
