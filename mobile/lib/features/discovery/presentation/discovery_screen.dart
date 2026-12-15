import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/discovery/data/business.dart';
import 'package:mobile/features/discovery/data/discovery_repository.dart';
import 'package:mobile/shared/widgets/empty_state.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/language_switcher.dart';
import 'package:mobile/shared/widgets/loading_state.dart';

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

  void _search() {
    setState(() => _query = _queryController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final filters = (query: _query, category: _category);
    final results = ref.watch(businessSearchProvider(filters));

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.discoverTitle),
        actions: const [LanguageSwitcher()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                TextField(
                  key: const Key('businessSearchField'),
                  controller: _queryController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    labelText: strings.searchBusinesses,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: strings.searchBusinesses,
                      onPressed: _search,
                      icon: const Icon(Icons.arrow_forward),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  key: const Key('businessCategoryFilter'),
                  initialValue: _category,
                  decoration: InputDecoration(labelText: strings.categoryLabel),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(strings.allCategories),
                    ),
                    for (final category in _categories)
                      DropdownMenuItem<String?>(
                        value: category,
                        child: Text(_categoryLabel(strings, category)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _category = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: results.when(
                loading: () => ListView(
                  physics: AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 180, child: LoadingState()),
                  ],
                ),
                error: (error, stack) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 260,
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
                        children: [
                          const SizedBox(height: 260, child: EmptyState()),
                        ],
                      )
                    : ListView.separated(
                        key: const Key('businessResults'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: businesses.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) => _BusinessCard(
                          business: businesses[index],
                          onTap: () => context.push(
                            '$businessPath/${businesses[index].id}',
                          ),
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

const _categories = [
  'BARBER',
  'SALON',
  'CLINIC',
  'REPAIR',
  'GOVERNMENT',
  'OTHER',
];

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

String _errorMessage(Object error, AppLocalizations strings) {
  if (error is ApiException) return error.localizedMessage(strings);
  return strings.serverError;
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({required this.business, required this.onTap});

  final BusinessSummary business;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final statusColor = business.queueStatus == 'OPEN'
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outline;
    return Card(
      child: ListTile(
        key: Key('business-${business.id}'),
        onTap: onTap,
        title: Text(business.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_categoryLabel(strings, business.category)),
            if (business.address != null) Text(business.address!),
            if (business.distanceKm != null)
              Text(strings.distanceKm(business.distanceKm!.toStringAsFixed(1))),
          ],
        ),
        trailing: Chip(
          label: Text(_queueLabel(strings, business.queueStatus)),
          side: BorderSide(color: statusColor),
        ),
      ),
    );
  }
}
