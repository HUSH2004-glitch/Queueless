import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/shared/widgets/language_switcher.dart';
import 'package:mobile/shared/widgets/primary_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final user = ref.watch(authProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.profileTitle),
        actions: const [LanguageSwitcher()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            title: Text(strings.profileName),
            subtitle: Text(user?.fullName ?? ''),
          ),
          ListTile(
            title: Text(strings.profileEmail),
            subtitle: Text(user?.email ?? ''),
          ),
          ListTile(
            title: Text(strings.profileLanguage),
            subtitle: Text(user?.language.toUpperCase() ?? ''),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: strings.logout,
            onPressed: () async {
              try {
                await ref.read(authProvider.notifier).logout();
              } on Exception {
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(strings.logoutFailed)));
              }
            },
          ),
        ],
      ),
    );
  }
}
