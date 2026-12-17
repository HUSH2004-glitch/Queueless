import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Centralized dialog presenter using the neumorphic surface and text colors.
abstract final class NeuDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    required List<Widget> actions,
    bool barrierDismissible = true,
  }) {
    final tokens = QueuelessTokens.of(context);
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(NeuSpacing.s24),
        titlePadding: EdgeInsets.zero,
        contentPadding: EdgeInsets.zero,
        actionsPadding: EdgeInsets.zero,
        title: null,
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: NeuSurface(
            padding: const EdgeInsets.all(NeuSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: tokens.text),
                ),
                const SizedBox(height: NeuSpacing.s16),
                content,
                const SizedBox(height: NeuSpacing.s16),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: NeuSpacing.s8,
                  runSpacing: NeuSpacing.s8,
                  children: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
