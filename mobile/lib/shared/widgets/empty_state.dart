import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.emptyStateTitle),
            const SizedBox(height: 8),
            Text(strings.emptyStateBody, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
