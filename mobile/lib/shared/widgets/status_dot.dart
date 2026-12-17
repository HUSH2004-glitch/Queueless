import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Semantic color tone for [StatusDot].
enum StatusDotTone { success, warning, danger, accent, muted }

/// Compact semantic status dot with accessible semantics and optional halo.
class StatusDot extends StatelessWidget {
  const StatusDot({
    required this.tone,
    this.size = 10,
    this.semanticsLabel,
    super.key,
  });

  final StatusDotTone tone;
  final double size;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final color = switch (tone) {
      StatusDotTone.success => tokens.success,
      StatusDotTone.warning => tokens.warning,
      StatusDotTone.danger => tokens.danger,
      StatusDotTone.accent => tokens.accent,
      StatusDotTone.muted => tokens.muted,
    };

    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: tokens.isMinimal
            ? Border.all(color: tokens.border, width: 1.5)
            : null,
        boxShadow: tokens.isMinimal
            ? null
            : [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
      ),
    );

    if (semanticsLabel == null) return dot;
    return Semantics(label: semanticsLabel, child: dot);
  }
}
