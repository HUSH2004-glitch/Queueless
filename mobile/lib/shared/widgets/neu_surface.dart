import 'package:flutter/material.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';

/// A neumorphic container supporting [NeuSurfaceVariant.raised],
/// [NeuSurfaceVariant.inset], and [NeuSurfaceVariant.flat] treatments.
///
/// Automatically collapses shadows to flat `1.5px` solid borders when Minimal
/// mode is active.
class NeuSurface extends StatelessWidget {
  const NeuSurface({
    required this.child,
    this.variant = NeuSurfaceVariant.raised,
    this.borderRadius = NeuRadii.card,
    this.padding,
    this.color,
    this.borderColor,
    this.width,
    this.height,
    this.semanticsLabel,
    this.semanticsContainer = false,
    super.key,
  });

  final Widget child;
  final NeuSurfaceVariant variant;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double? width;
  final double? height;
  final String? semanticsLabel;
  final bool semanticsContainer;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    Widget surface;
    if (variant == NeuSurfaceVariant.inset) {
      surface = SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: NeuInsetPainter(
            tokens: tokens,
            radius: borderRadius,
            fillColor: color,
            borderColor: borderColor,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: content,
          ),
        ),
      );
    } else {
      final decoration = variant == NeuSurfaceVariant.raised
          ? neuRaisedDecoration(
              tokens,
              radius: borderRadius,
              color: color,
              borderColor: borderColor,
            )
          : neuFlatDecoration(
              tokens,
              radius: borderRadius,
              color: color,
              borderColor: borderColor,
            );
      surface = Container(
        width: width,
        height: height,
        decoration: decoration,
        child: Material(type: MaterialType.transparency, child: content),
      );
    }

    if (semanticsLabel != null || semanticsContainer) {
      return Semantics(
        container: true,
        explicitChildNodes: semanticsLabel != null,
        label: semanticsLabel,
        child: surface,
      );
    }
    return surface;
  }
}
