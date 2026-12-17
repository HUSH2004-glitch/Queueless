import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Surface elevation treatment for Functionalist Neumorphism containers.
enum NeuSurfaceVariant { raised, inset, flat }

/// Builds a raised neumorphic [BoxDecoration] using dual directional shadows
/// `(6, 6, blur 14)` lowlight and `(-6, -6, blur 14)` highlight, or a crisp
/// `1.5px` solid-bordered flat decoration in Minimal mode.
BoxDecoration neuRaisedDecoration(
  QueuelessTokens tokens, {
  double radius = NeuRadii.card,
  Color? color,
  Color? borderColor,
}) {
  final effectiveRadius = BorderRadius.circular(radius);
  if (tokens.isMinimal) {
    return BoxDecoration(
      color: color ?? tokens.surfaceRaised,
      borderRadius: effectiveRadius,
      border: Border.all(
        color: borderColor ?? tokens.border,
        width: tokens.borderWidth,
      ),
    );
  }

  return BoxDecoration(
    color: color ?? tokens.surfaceRaised,
    borderRadius: effectiveRadius,
    border: borderColor != null
        ? Border.all(color: borderColor, width: 1.5)
        : null,
    boxShadow: [
      BoxShadow(
        color: tokens.lowlight,
        offset: const Offset(6, 6),
        blurRadius: 14,
      ),
      BoxShadow(
        color: tokens.highlight,
        offset: const Offset(-6, -6),
        blurRadius: 14,
      ),
    ],
  );
}

/// Builds a flat [BoxDecoration] without shadows; adds a `1.5px` solid border
/// in Minimal mode.
BoxDecoration neuFlatDecoration(
  QueuelessTokens tokens, {
  double radius = NeuRadii.card,
  Color? color,
  Color? borderColor,
}) {
  final effectiveRadius = BorderRadius.circular(radius);
  if (tokens.isMinimal) {
    return BoxDecoration(
      color: color ?? tokens.canvas,
      borderRadius: effectiveRadius,
      border: Border.all(
        color: borderColor ?? tokens.border,
        width: tokens.borderWidth,
      ),
    );
  }

  return BoxDecoration(
    color: color ?? tokens.canvas,
    borderRadius: effectiveRadius,
    border: borderColor != null
        ? Border.all(color: borderColor, width: 1.2)
        : null,
  );
}

/// Custom painter that renders recessed inner shadows by clipping to the target
/// [RRect] and painting offset blurred strokes inside the clip boundary.
///
/// In Minimal mode, shadows are omitted in favor of a flat fill and a `1.5px`
/// solid border.
class NeuInsetPainter extends CustomPainter {
  const NeuInsetPainter({
    required this.tokens,
    required this.radius,
    this.fillColor,
    this.borderColor,
    this.shadowDepth = 4.0,
    this.blurSigma = 6.0,
  });

  final QueuelessTokens tokens;
  final double radius;
  final Color? fillColor;
  final Color? borderColor;
  final double shadowDepth;
  final double blurSigma;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final clampedRadius = radius.clamp(0.0, size.shortestSide / 2);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(clampedRadius));

    final fillPaint = Paint()
      ..color = fillColor ?? tokens.surfaceInset
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rrect, fillPaint);

    if (tokens.isMinimal) {
      final borderPaint = Paint()
        ..color = borderColor ?? tokens.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = tokens.borderWidth;
      canvas.drawRRect(rrect.deflate(tokens.borderWidth / 2), borderPaint);
      return;
    }

    canvas.save();
    canvas.clipRRect(rrect);

    final darkShadowPaint = Paint()
      ..color = tokens.lowlight.withValues(alpha: tokens.isDark ? 0.95 : 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = shadowDepth * 2
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blurSigma);
    canvas.drawRRect(
      rrect.shift(Offset(shadowDepth * 0.75, shadowDepth * 0.75)),
      darkShadowPaint,
    );

    final lightHighlightPaint = Paint()
      ..color = tokens.highlight.withValues(alpha: tokens.isDark ? 0.8 : 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = shadowDepth * 2
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blurSigma);
    canvas.drawRRect(
      rrect.shift(Offset(-shadowDepth * 0.75, -shadowDepth * 0.75)),
      lightHighlightPaint,
    );

    canvas.restore();

    if (borderColor != null) {
      final accentBorder = Paint()
        ..color = borderColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRRect(rrect.deflate(0.75), accentBorder);
    }
  }

  @override
  bool shouldRepaint(covariant NeuInsetPainter oldDelegate) {
    return oldDelegate.tokens != tokens ||
        oldDelegate.radius != radius ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowDepth != shadowDepth ||
        oldDelegate.blurSigma != blurSigma;
  }
}
