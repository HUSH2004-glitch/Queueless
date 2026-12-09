import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/loading_state.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      body: auth.hasError
          ? ErrorState(
              message: strings.sessionRestoreFailed,
              onRetry: () => ref.invalidate(authProvider),
            )
          : const LoadingState(),
    );
  }
}
