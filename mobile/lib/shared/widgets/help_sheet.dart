import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Presents a concise, accessible explanation in a modal bottom sheet.
abstract final class HelpSheet {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String message,
    required String closeLabel,
  }) async {
    final tokens = QueuelessTokens.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: tokens.surfaceRaised,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(NeuSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: NeuSpacing.s12),
              Text(message, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: NeuSpacing.s20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(closeLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
