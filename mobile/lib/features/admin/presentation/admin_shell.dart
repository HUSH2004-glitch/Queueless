import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_list_tile.dart';
import 'package:mobile/shared/widgets/neu_search_field.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import '../application/admin_provider.dart';
import '../data/admin_models.dart';
import '../data/admin_repository.dart';

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key});
  @override ConsumerState<AdminShell> createState() => _AdminShellState();
}
class _AdminShellState extends ConsumerState<AdminShell> {
  int index = 0;
  @override Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final labels = [s.adminOverview, s.adminUsers, s.adminBusinesses, s.adminReports, s.adminMore];
    final icons = [Icons.dashboard_outlined, Icons.people_outline, Icons.storefront_outlined, Icons.inbox_outlined, Icons.more_horiz];
    final body = switch (index) { 0 => const _Overview(), 1 => const _Users(), 2 => const _Businesses(), 3 => const _Reports(), _ => const _More() };
    return Scaffold(
      appBar: AppBar(title: Text(labels[index]), actions: [
        IconButton(tooltip: s.accessibilitySettings, icon: const Icon(Icons.accessibility_new), onPressed: () => openAccessibilitySettings(context)),
        IconButton(tooltip: s.adminNotifications, icon: const Icon(Icons.notifications_none), onPressed: () {}),
        IconButton(tooltip: s.logout, icon: const Icon(Icons.logout), onPressed: () => ref.read(authProvider.notifier).logout()),
      ]),
      body: wide ? Row(children: [
        NavigationRail(selectedIndex: index, onDestinationSelected: (value) => setState(() => index = value), labelType: NavigationRailLabelType.all,
          destinations: [for (var i = 0; i < labels.length; i++) NavigationRailDestination(icon: Icon(icons[i]), label: Text(labels[i]))]),
        Expanded(child: body),
      ]) : body,
      bottomNavigationBar: wide ? null : NavigationBar(selectedIndex: index, onDestinationSelected: (value) => setState(() => index = value),
        destinations: [for (var i = 0; i < labels.length; i++) NavigationDestination(icon: Icon(icons[i]), label: labels[i])]),
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview();
  @override Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    return ref.watch(adminOverviewProvider).when(
      loading: () => const LoadingState(),
      error: (error, stack) => ErrorState(message: s.serverError, onRetry: () => ref.invalidate(adminOverviewProvider)),
      data: (overview) => ListView(padding: const EdgeInsets.all(20), children: [
        Wrap(spacing: 12, runSpacing: 12, children: [
          _stat(s.adminUsers, overview.users), _stat(s.adminBusinesses, overview.businesses),
          _stat(s.adminActiveQueues, overview.activeQueues), _stat(s.adminOpenReports, overview.openReports),
          _stat(s.adminTicketsToday, overview.ticketsToday),
        ]),
        const SizedBox(height: 24), Text(s.adminLatestAudit, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (overview.audit.isEmpty) Text(s.adminNoAudit)
        else ...overview.audit.map((entry) => NeuListTile(title: Text(entry.action),
          subtitle: Text('${entry.targetType} · ${entry.reason}'), leading: const Icon(Icons.history))),
      ]),
    );
  }
  Widget _stat(String label, int value) => NeuSurface(width: 170, padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label), const SizedBox(height: 8), Text(value.toString(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
    ]));
}

class _Users extends ConsumerStatefulWidget {
  const _Users();
  @override ConsumerState<_Users> createState() => _UsersState();
}
class _UsersState extends ConsumerState<_Users> {
  String search = '';
  @override Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: NeuSearchField(hintText: s.adminSearchUsers,
        onChanged: (value) => setState(() => search = value))),
      Expanded(child: ref.watch(adminUsersProvider(search)).when(
        loading: () => const LoadingState(),
        error: (e, st) => ErrorState(message: s.serverError, onRetry: () => ref.invalidate(adminUsersProvider(search))),
        data: (items) => ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _userTile(context, items[index])),
      )),
    ]);
  }
  Widget _userTile(BuildContext context, AdminUser user) {
    final s = AppLocalizations.of(context)!;
    final self = ref.read(authProvider).asData?.value?.id == user.id;
    final blocked = self || user.role == 'ADMIN';
    return NeuListTile(title: Text(user.name), subtitle: Text('${user.email} · ${user.role}'),
      leading: Icon(user.active ? Icons.person : Icons.person_off),
      trailing: TextButton(onPressed: blocked ? null : () => _change(user),
        child: Text(user.active ? s.adminSuspend : s.adminReactivate)));
  }
  Future<void> _change(AdminUser user) async {
    final s = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final reason = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(user.active ? s.adminSuspend : s.adminReactivate),
      content: TextField(controller: controller, decoration: InputDecoration(labelText: s.adminReason)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(s.cancelAction)),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text), child: Text(s.confirmAction)),
      ],
    ));
    if (!mounted || reason == null || reason.trim().isEmpty) return;
    await ref.read(adminRepositoryProvider).setUserSuspended(user.id, suspended: user.active, reason: reason);
    ref.invalidate(adminUsersProvider(search));
  }
}

class _Businesses extends ConsumerStatefulWidget {
  const _Businesses();
  @override ConsumerState<_Businesses> createState() => _BusinessesState();
}
class _BusinessesState extends ConsumerState<_Businesses> {
  String search = '';
  @override Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: NeuSearchField(hintText: s.adminSearchBusinesses,
        onChanged: (value) => setState(() => search = value))),
      Expanded(child: ref.watch(adminBusinessesProvider(search)).when(
        loading: () => const LoadingState(),
        error: (e, st) => ErrorState(message: s.serverError, onRetry: () => ref.invalidate(adminBusinessesProvider(search))),
        data: (items) => ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final business = items[index];
            return NeuListTile(title: Text(business.name),
              subtitle: Text('${business.category} · ${business.verified ? s.adminVerified : s.adminUnverified}'),
              leading: Icon(business.verified ? Icons.verified : Icons.storefront),
              trailing: TextButton(onPressed: () async {
                await ref.read(adminRepositoryProvider).updateBusiness(business.id, verified: !business.verified, reason: s.adminVerificationChanged);
                ref.invalidate(adminBusinessesProvider(search));
              }, child: Text(business.verified ? s.adminUnverify : s.adminVerify)));
          }),
      )),
    ]);
  }
}
class _Reports extends StatelessWidget {
  const _Reports();
  @override Widget build(BuildContext context) => Center(child: Text(AppLocalizations.of(context)!.adminReports));
}
class _More extends ConsumerWidget {
  const _More();
  @override Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    return ListView(padding: const EdgeInsets.all(20), children: [
      NeuButton(label: s.adminAuditLog, icon: Icons.history, onPressed: () {}),
      const SizedBox(height: 12),
      NeuButton(label: s.adminAnnouncements, icon: Icons.campaign_outlined, onPressed: () {}),
      const SizedBox(height: 12),
      NeuButton(label: s.accessibilitySettings, icon: Icons.settings_outlined, onPressed: () => context.push(profilePath)),
    ]);
  }
}

