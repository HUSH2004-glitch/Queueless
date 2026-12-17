import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/motion.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Rotary 60-tick dial with progress arc and inset center well displaying
/// `POSITION`, large monospace queue number, and estimated wait (`ETA`).
class PositionDial extends StatelessWidget {
  const PositionDial({
    required this.position,
    required this.etaText,
    this.total = 10,
    this.progress,
    this.positionLabel,
    this.size = 220,
    this.semanticsLabel,
    super.key,
  });

  final int position;
  final int total;
  final String etaText;
  final double? progress;
  final String? positionLabel;
  final double size;
  final String? semanticsLabel;

  double get _resolvedProgress {
    if (progress != null) return progress!.clamp(0.0, 1.0);
    if (position <= 1) return 1.0;
    final denominator = math.max(total, position);
    return ((denominator - position + 1) / denominator).clamp(0.08, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final strings = AppLocalizations.of(context);
    final label = positionLabel ?? strings?.positionCaps ?? 'POSITION';
    final displayNumber = '#${position.toString().padLeft(2, '0')}';
    final resolvedSemantics = semanticsLabel ?? '$label $position, $etaText';
    final centerSize = size * 0.62;

    if (tokens.isMinimal) {
      return Semantics(
        container: true,
        label: resolvedSemantics,
        excludeSemantics: true,
        child: NeuSurface(
          variant: NeuSurfaceVariant.flat,
          borderRadius: NeuRadii.card,
          padding: const EdgeInsets.all(NeuSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings?.simplePosition ?? 'Position'),
              const SizedBox(height: NeuSpacing.s8),
              Text(
                position.toString(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: NeuSpacing.s8),
              Text(strings?.simpleEstimatedWait(etaText) ?? etaText),
            ],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: resolvedSemantics,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _resolvedProgress),
          duration: NeuMotion.dialDuration(context),
          curve: NeuMotion.curve,
          builder: (context, animatedProgress, child) {
            return Container(
              decoration: neuRaisedDecoration(tokens, radius: size / 2),
              child: CustomPaint(
                painter: _PositionDialPainter(
                  tokens: tokens,
                  progress: animatedProgress,
                ),
                child: child,
              ),
            );
          },
          child: Center(
            child: SizedBox(
              width: centerSize,
              height: centerSize,
              child: CustomPaint(
                painter: NeuInsetPainter(
                  tokens: tokens,
                  radius: centerSize / 2,
                  fillColor: tokens.surfaceInset,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(NeuSpacing.s12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.3,
                              color: tokens.muted,
                            ),
                      ),
                      const SizedBox(height: NeuSpacing.s4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          displayNumber,
                          style: TextStyle(
                            fontFamily: NeuFonts.mono,
                            fontFamilyFallback: const [NeuFonts.ui],
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            color: tokens.text,
                            height: 1.05,
                          ),
                        ),
                      ),
                      const SizedBox(height: NeuSpacing.s4),
                      Text(
                        etaText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: tokens.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PositionDialPainter extends CustomPainter {
  const _PositionDialPainter({required this.tokens, required this.progress});

  final QueuelessTokens tokens;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const tickCount = 60;
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.shortestSide / 2 - 8;
    final arcRadius = outerRadius - 10;

    final trackPaint = Paint()
      ..color = tokens.isMinimal
          ? tokens.border.withValues(alpha: 0.25)
          : tokens.lowlight.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, arcRadius, trackPaint);

    final activeSweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final arcPaint = Paint()
      ..color = tokens.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: arcRadius),
      -math.pi / 2,
      activeSweep,
      false,
      arcPaint,
    );

    final activeTicks = (tickCount * progress).round();
    for (var i = 0; i < tickCount; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / tickCount);
      final isMajor = i % 5 == 0;
      final tickInner = outerRadius - (isMajor ? 6.0 : 3.5);
      final tickOuter = outerRadius;
      final isActive = i < activeTicks;

      final tickPaint = Paint()
        ..color = isActive
            ? tokens.accent
            : (tokens.isMinimal
                  ? tokens.border.withValues(alpha: 0.45)
                  : tokens.muted.withValues(alpha: 0.4))
        ..strokeWidth = isMajor ? 2.0 : 1.2
        ..strokeCap = StrokeCap.round;

      final p1 = Offset(
        center.dx + math.cos(angle) * tickInner,
        center.dy + math.sin(angle) * tickInner,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * tickOuter,
        center.dy + math.sin(angle) * tickOuter,
      );
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PositionDialPainter oldDelegate) {
    return oldDelegate.tokens != tokens || oldDelegate.progress != progress;
  }
}
