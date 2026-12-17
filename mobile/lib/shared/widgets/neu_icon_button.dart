import 'package:flutter/material.dart';
import 'package:mobile/core/theme/motion.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Tactile icon action with a minimum 48dp target and explicit semantics.
class NeuIconButton extends StatefulWidget {
  const NeuIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  State<NeuIconButton> createState() => _NeuIconButtonState();
}

class _NeuIconButtonState extends State<NeuIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final enabled = widget.onPressed != null;
    final inset = enabled && (_pressed || widget.selected);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.tooltip,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onPressed,
          onHighlightChanged: enabled
              ? (value) => setState(() => _pressed = value)
              : null,
          child: AnimatedContainer(
            duration: NeuMotion.pressDuration(context),
            width: tokens.minTouchTarget,
            height: tokens.minTouchTarget,
            decoration: inset
                ? neuFlatDecoration(tokens, radius: NeuRadii.pill)
                : neuRaisedDecoration(tokens, radius: NeuRadii.pill),
            child: Icon(
              widget.icon,
              color: enabled ? tokens.text : tokens.muted,
            ),
          ),
        ),
      ),
    );
  }
}
