import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Shows a themed message with an optional action, commonly used for Undo.
abstract final class NeuSnackbar {
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show({
    required BuildContext context,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final tokens = QueuelessTokens.of(context);
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: tokens.canvas)),
        duration: duration,
        backgroundColor: tokens.text,
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: tokens.canvas,
                onPressed: onAction,
              ),
      ),
    );
  }
}
