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
import 'package:mobile/shared/widgets/empty_state.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_chip.dart';
import 'package:mobile/shared/widgets/neu_search_field.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/status_dot.dart';

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  final _queryController = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final _ = await ref.refresh(
      businessSearchProvider((query: _query, category: _category)).future,
    );
  }

  void _applyQuery(String value) {
    final trimmed = value.trim();
    if (_query != trimmed) {
      setState(() => _query = trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final useUrduNumerals =
        ref.watch(profilePreferencesProvider).asData?.value.urduNumerals ??
        false;
    final filters = (query: _query, category: _category);
    final results = ref.watch(businessSearchProvider(filters));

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.discoverTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: NeuSpacing.s4),
                Text(
                  strings.discoverDescription,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: QueuelessTokens.of(context).muted),
                ),
                const SizedBox(height: NeuSpacing.s12),
                NeuSearchField(
                  key: const Key('businessSearchField'),
                  controller: _queryController,
                  hintText: strings.searchBusinesses,
                  onChanged: _applyQuery,
                  onSubmitted: _applyQuery,
                  onCleared: () => _applyQuery(''),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 60,
            child: ListView(
              key: const Key('businessCategoryFilter'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: NeuSpacing.s16,
                vertical: NeuSpacing.s4,
              ),
              children: [
                NeuChip(
                  label: strings.allCategories,
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final category in BusinessCategory.values) ...[
                  const SizedBox(width: NeuSpacing.s8),
                  NeuChip(
                    key: Key('category-chip-${category.apiValue}'),
                    label: _categoryLabel(strings, category.apiValue),
                    selected: _category == category.apiValue,
                    onSelected: (_) => setState(
                      () => _category = _category == category.apiValue
                          ? null
                          : category.apiValue,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: results.when(
                loading: () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 180, child: LoadingState()),
                  ],
                ),
                error: (error, stack) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 280,
                      child: ErrorState(
                        message: _errorMessage(error, strings),
                        onRetry: () =>
                            ref.invalidate(businessSearchProvider(filters)),
                      ),
                    ),
                  ],
                ),
                data: (businesses) => businesses.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 260, child: EmptyState()),
                        ],
                      )
                    : ListView(
                        key: const Key('businessResults'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(NeuSpacing.s16),
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  formatLocaleDigits(
                                    strings.businessesNearby(businesses.length),
                                    locale: locale,
                                    useUrduNumerals: useUrduNumerals,
                                  ),
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: QueuelessTokens.of(context)
                                            .muted,
                                      ),
                                ),
                              ),
                              if (businesses.any(
                                (business) => business.distanceKm != null,
                              ))
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.near_me_outlined,
                                      size: 18,
                                      color: QueuelessTokens.of(context).muted,
                                    ),
                                    const SizedBox(width: NeuSpacing.s4),
                                    Text(strings.nearYou),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: NeuSpacing.s12),
                          for (
                            var index = 0;
                            index < businesses.length;
                            index++
                          ) ...[
                            _BusinessCard(
                              business: businesses[index],
                              locale: locale,
                              useUrduNumerals: useUrduNumerals,
                              onTap: () => context.push(
                                '$businessPath/${businesses[index].id}',
                              ),
                            ),
                            if (index < businesses.length - 1)
                              const SizedBox(height: NeuSpacing.s16),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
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

String _errorMessage(Object error, AppLocalizations strings) {
  if (error is ApiException) return error.localizedMessage(strings);
  return strings.serverError;
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({
    required this.business,
    required this.locale,
    required this.useUrduNumerals,
    required this.onTap,
  });

  final BusinessSummary business;
  final Locale locale;
  final bool useUrduNumerals;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    final isOpen = business.queueStatus == 'OPEN';
    final isPaused = business.queueStatus == 'PAUSED';

    final statusTone = isOpen
        ? StatusDotTone.success
        : (isPaused
              ? StatusDotTone.warning
              : (business.queueStatus == 'CLOSED'
                    ? StatusDotTone.danger
                    : StatusDotTone.muted));
    final statusText = isOpen
        ? strings.queueOpen
        : (isPaused
              ? strings.queuePaused
              : (business.queueStatus == 'CLOSED'
                    ? strings.queueClosed
                    : strings.queueStatus));
    final statusColor = isOpen
        ? tokens.success
        : (isPaused
              ? tokens.warning
              : (business.queueStatus == 'CLOSED'
                    ? tokens.danger
                    : tokens.muted));

    final metaParts = <String>[
      _categoryLabel(strings, business.category),
      if (business.distanceKm != null)
        formatLocaleDigits(
          strings.distanceKm(business.distanceKm!.toStringAsFixed(1)),
          locale: locale,
          useUrduNumerals: useUrduNumerals,
        ),
      if (business.address != null && business.address!.trim().isNotEmpty)
        business.address!.trim(),
    ];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('business-${business.id}'),
        borderRadius: BorderRadius.circular(NeuRadii.card),
        onTap: onTap,
        child: NeuSurface(
          padding: const EdgeInsets.all(NeuSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Semantics(
                    label: strings.categoryIconLabel(
                      _categoryLabel(strings, business.category),
                    ),
                    child: NeuSurface(
                      variant: NeuSurfaceVariant.inset,
                      borderRadius: NeuRadii.button,
                      width: 56,
                      height: 56,
                      child: Center(
                        child: Icon(
                          _categoryIcon(business.category),
                          color: tokens.accent,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: NeuSpacing.s12),
                  Expanded(
                    child: Text(
                      localizedText(
                        english: business.name,
                        urdu: business.nameUr,
                        languageCode: Localizations.localeOf(context)
                            .languageCode,
                      ),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: NeuSpacing.s8),
                  StatusDot(tone: statusTone, size: 10),
                ],
              ),
              const SizedBox(height: NeuSpacing.s8),
              Text(
                metaParts.join(' · '),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: tokens.muted),
              ),
              Divider(color: tokens.border),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      statusText,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: NeuButton(
                      label: isOpen ? strings.joinQueue : strings.viewAction,
                      variant: isOpen
                          ? NeuButtonVariant.primary
                          : NeuButtonVariant.secondary,
                      onPressed: onTap,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _categoryIcon(String category) {
  return switch (category) {
    'BARBER' => Icons.content_cut_rounded,
    'SALON' => Icons.storefront_outlined,
    'CLINIC' => Icons.local_hospital_outlined,
    'REPAIR' => Icons.build_outlined,
    'GOVERNMENT' => Icons.account_balance_outlined,
    _ => Icons.category_outlined,
  };
}
