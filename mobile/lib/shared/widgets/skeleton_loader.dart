import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Static loading placeholder that avoids shimmer animation in reduced-motion
/// and Minimal mode.
class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({
    this.width,
    this.height = 16,
    this.borderRadius = NeuRadii.control,
    super.key,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Semantics(
      label: strings.loading,
      child: NeuSurface(
        variant: NeuSurfaceVariant.inset,
        borderRadius: borderRadius,
        width: width,
        height: height,
        child: const SizedBox.expand(),
      ),
    );
  }
}
