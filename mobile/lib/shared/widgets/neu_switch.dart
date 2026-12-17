import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Neumorphic on/off control with a localized caller-provided semantic label.
class NeuSwitch extends StatelessWidget {
  const NeuSwitch({
    required this.value,
    required this.label,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final String label;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    return Semantics(
      label: label,
      toggled: value,
      enabled: onChanged != null,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: tokens.accent,
        inactiveTrackColor: tokens.surfaceInset,
        thumbColor: WidgetStatePropertyAll(tokens.surfaceRaised),
        trackOutlineColor: WidgetStatePropertyAll(tokens.border),
      ),
    );
  }
}
