import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/shared/widgets/language_switcher.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({required this.isOwner, super.key});

  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final title = isOwner ? strings.ownerHomeTitle : strings.customerHomeTitle;
    final body = isOwner ? strings.ownerHomeBody : strings.customerHomeBody;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          const LanguageSwitcher(),
          IconButton(
            tooltip: strings.logout,
            onPressed: () async {
              try {
                await ref.read(authProvider.notifier).logout();
              } on ApiException {
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(strings.logoutFailed)));
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(body, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
