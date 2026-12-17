import 'package:flutter/material.dart';
import 'package:mobile/core/theme/motion.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Visual variant for [NeuButton].
enum NeuButtonVariant { primary, secondary, danger, cta }

/// Functionalist Neumorphism action button supporting primary (teal/mint),
/// secondary (canvas), danger (red), and CTA (orange) variants, with loading
/// and disabled states and a 48dp (56dp in Minimal mode) minimum touch target.
class NeuButton extends StatefulWidget {
  const NeuButton({
    required this.label,
    required this.onPressed,
    this.variant = NeuButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticsLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final NeuButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final String? semanticsLabel;

  @override
  State<NeuButton> createState() => _NeuButtonState();
}

class _NeuButtonState extends State<NeuButton> {
  bool _pressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final (bgColor, fgColor) = switch (widget.variant) {
      NeuButtonVariant.primary => (tokens.accent, tokens.onAccent),
      NeuButtonVariant.secondary => (tokens.surfaceRaised, tokens.text),
      NeuButtonVariant.danger => (tokens.danger, tokens.onDanger),
      NeuButtonVariant.cta => (tokens.cta, tokens.onCta),
    };

    final effectiveBg = _isEnabled
        ? bgColor
        : (widget.variant == NeuButtonVariant.secondary
              ? tokens.surfaceInset
              : bgColor.withValues(alpha: 0.45));
    final effectiveFg = _isEnabled
        ? fgColor
        : (widget.variant == NeuButtonVariant.secondary
              ? tokens.muted
              : fgColor.withValues(alpha: 0.85));

    final minHeight = tokens.minTouchTarget;
    final duration = NeuMotion.pressDuration(context);

    final decoration = !_isEnabled
        ? neuFlatDecoration(
            tokens,
            radius: NeuRadii.button,
            color: effectiveBg,
            borderColor: tokens.isMinimal ? tokens.muted : null,
          )
        : (_pressed && !tokens.isMinimal
              ? neuFlatDecoration(
                  tokens,
                  radius: NeuRadii.button,
                  color: effectiveBg,
                )
              : neuRaisedDecoration(
                  tokens,
                  radius: NeuRadii.button,
                  color: effectiveBg,
                ));

    final labelStyle = Theme.of(context).textTheme.labelLarge
        ?.copyWith(color: effectiveFg, fontWeight: FontWeight.w600);

    final buttonBody = AnimatedContainer(
      duration: duration,
      curve: NeuMotion.curve,
      constraints: BoxConstraints(minHeight: minHeight, minWidth: minHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: NeuSpacing.s20,
        vertical: NeuSpacing.s12,
      ),
      decoration: decoration,
      child: Center(
        widthFactor: widget.expand ? null : 1,
        child: widget.isLoading
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(effectiveFg),
                ),
              )
            : Row(
                mainAxisSize: widget.expand
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 18, color: effectiveFg),
                    const SizedBox(width: NeuSpacing.s8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      style: labelStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.semanticsLabel ?? widget.label,
      onTap: _isEnabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(NeuRadii.button),
          onTap: _isEnabled ? widget.onPressed : null,
          onHighlightChanged: _isEnabled
              ? (value) {
                  if (_pressed != value) setState(() => _pressed = value);
                }
              : null,
          child: widget.expand
              ? SizedBox(width: double.infinity, child: buttonBody)
              : buttonBody,
        ),
      ),
    );
  }
}
