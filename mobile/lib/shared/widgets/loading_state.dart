import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Accessible, themed progress placeholder for loading feature data.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    return Center(
      child: Semantics(
        label: strings.loading,
        child: NeuSurface(
          variant: NeuSurfaceVariant.inset,
          padding: const EdgeInsets.all(NeuSpacing.s24),
          child: CircularProgressIndicator(color: tokens.accent),
        ),
      ),
    );
  }
}
