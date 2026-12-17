import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/business_profile/presentation/business_profile_screen.dart';
import 'package:mobile/features/queue_management/presentation/queue_management_screen.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/language_switcher.dart';
import 'package:mobile/shared/widgets/loading_state.dart';

class OwnerShell extends ConsumerStatefulWidget {
  const OwnerShell({super.key});

  @override
  ConsumerState<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends ConsumerState<OwnerShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final business = ref.watch(ownedBusinessProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? strings.ownerQueueTitle
              : strings.businessProfileTitle,
        ),
        actions: [
          const LanguageSwitcher(),
          IconButton(
            key: const Key('ownerHelpAndReportsButton'),
            tooltip: strings.helpAndReports,
            onPressed: () => context.push(reportsPath),
            icon: const Icon(Icons.support_agent_rounded),
          ),
          IconButton(
            key: const Key('owner-accessibility-settings'),
            tooltip: strings.accessibilitySettings,
            onPressed: () => openAccessibilitySettings(context),
            icon: const Icon(Icons.accessibility_new),
          ),
          IconButton(
            tooltip: strings.logout,
            onPressed: () async {
              try {
                await ref.read(authProvider.notifier).logout();
              } on ApiException catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error.localizedMessage(strings))),
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: business.when(
        loading: () => const LoadingState(),
        error: (error, stackTrace) => ErrorState(
          message: error is ApiException
              ? error.localizedMessage(strings)
              : strings.serverError,
          onRetry: () => ref.invalidate(ownedBusinessProvider),
        ),
        data: (ownedBusiness) {
          if (ownedBusiness == null) {
            return BusinessProfileScreen(
              key: const ValueKey('create-business'),
              business: null,
            );
          }
          return IndexedStack(
            index: _selectedIndex,
            children: [
              QueueManagementScreen(business: ownedBusiness),
              BusinessProfileScreen(
                key: ValueKey(ownedBusiness.id),
                business: ownedBusiness,
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: business.asData?.value == null
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: [
                NavigationDestination(
                  key: const Key('owner-queue-tab'),
                  icon: const Icon(Icons.groups_outlined),
                  selectedIcon: const Icon(Icons.groups),
                  label: strings.ownerQueueTab,
                ),
                NavigationDestination(
                  key: const Key('owner-business-tab'),
                  icon: const Icon(Icons.storefront_outlined),
                  selectedIcon: const Icon(Icons.storefront),
                  label: strings.ownerBusinessTab,
                ),
              ],
            ),
    );
  }
}
