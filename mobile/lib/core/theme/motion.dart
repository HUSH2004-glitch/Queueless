import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Motion durations and curves for Functionalist Neumorphism.
///
/// Animations collapse to [Duration.zero] in Minimal mode or when the platform
/// requests reduced motion (`MediaQuery.disableAnimationsOf(context)`).
abstract final class NeuMotion {
  static const Curve curve = Curves.easeOutCubic;

  static bool shouldAnimate(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    if (tokens.isMinimal || tokens.reduceMotion) return false;
    return !MediaQuery.disableAnimationsOf(context);
  }

  static Duration pressDuration(BuildContext context) => shouldAnimate(context)
      ? const Duration(milliseconds: 120)
      : Duration.zero;

  static Duration switchDuration(BuildContext context) => shouldAnimate(context)
      ? const Duration(milliseconds: 200)
      : Duration.zero;

  static Duration dialDuration(BuildContext context) => shouldAnimate(context)
      ? const Duration(milliseconds: 350)
      : Duration.zero;
}
