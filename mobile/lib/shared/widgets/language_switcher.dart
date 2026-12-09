import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/language_provider.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';

class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final language = ref.watch(languageProvider).asData?.value.languageCode;
    final target = language == 'ur' ? const Locale('en') : const Locale('ur');
    final tooltip = language == 'ur'
        ? strings.switchToEnglish
        : strings.switchToUrdu;

    return IconButton(
      tooltip: tooltip,
      onPressed: () async {
        final authenticated = ref.read(authProvider).asData?.value != null;
        try {
          await ref
              .read(languageProvider.notifier)
              .setLocale(target, updateProfile: authenticated);
        } on ApiException {
          if (!context.mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.languageUpdateFailed)));
        }
      },
      icon: Text(target.languageCode.toUpperCase()),
    );
  }
}
