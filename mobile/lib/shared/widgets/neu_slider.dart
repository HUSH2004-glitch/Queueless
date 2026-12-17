import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Accessible themed slider for bounded numeric settings.
class NeuSlider extends StatelessWidget {
  const NeuSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.label,
    required this.onChanged,
    this.divisions,
    this.valueLabel,
    super.key,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String label;
  final String? valueLabel;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    return Semantics(
      label: label,
      value: valueLabel ?? value.toStringAsFixed(1),
      child: Slider(
        value: value.clamp(min, max).toDouble(),
        min: min,
        max: max,
        divisions: divisions,
        label: valueLabel,
        onChanged: onChanged,
        activeColor: tokens.accent,
        inactiveColor: tokens.surfaceInset,
      ),
    );
  }
}
