import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Quiet, raised empty-state panel with localized title and guidance.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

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
              strings.emptyStateTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: NeuSpacing.s8),
            Text(strings.emptyStateBody, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
