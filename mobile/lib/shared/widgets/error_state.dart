import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Explains a failed request and offers one clear retry action.
class ErrorState extends StatelessWidget {
  const ErrorState({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Center(
      child: NeuSurface(
        padding: const EdgeInsets.all(NeuSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              strings.errorStateTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: NeuSpacing.s8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: NeuSpacing.s16),
            NeuButton(
              label: strings.retry,
              variant: NeuButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
