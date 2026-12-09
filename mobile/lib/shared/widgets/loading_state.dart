import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';

class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Center(
      child: Semantics(
        label: strings.loading,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}
