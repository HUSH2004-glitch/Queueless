import 'package:flutter/material.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Inline offline status with an optional retry action.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    required this.message,
    this.retryLabel,
    this.onRetry,
    super.key,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,
      child: NeuSurface(
        variant: NeuSurfaceVariant.inset,
        borderRadius: NeuRadii.control,
        padding: const EdgeInsetsDirectional.fromSTEB(
          NeuSpacing.s12,
          NeuSpacing.s8,
          NeuSpacing.s8,
          NeuSpacing.s8,
        ),
        child: Row(
          children: [
            Icon(Icons.wifi_off_rounded, color: tokens.warning, size: 20),
            const SizedBox(width: NeuSpacing.s8),
            Expanded(child: Text(message)),
            if (retryLabel != null && onRetry != null)
              TextButton(onPressed: onRetry, child: Text(retryLabel!)),
          ],
        ),
      ),
    );
  }
}
