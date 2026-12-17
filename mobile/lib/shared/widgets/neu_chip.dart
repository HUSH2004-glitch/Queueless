import 'package:flutter/material.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Selectable neumorphic chip.
///
/// Unselected chips render raised; selected chips depress into an inset well
/// (or show a solid accent border in Minimal mode).
class NeuChip extends StatelessWidget {
  const NeuChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.leading,
    this.enabled = true,
    this.semanticsLabel,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? leading;
  final bool enabled;
  final String? semanticsLabel;

  bool get _isInteractive => enabled && onSelected != null;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final fgColor = !_isInteractive
        ? tokens.muted
        : (selected ? tokens.accent : tokens.text);

    return Semantics(
      button: true,
      selected: selected,
      enabled: _isInteractive,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(NeuRadii.pill),
          onTap: _isInteractive ? () => onSelected!(!selected) : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: tokens.minTouchTarget,
              minWidth: tokens.minTouchTarget,
            ),
            child: NeuSurface(
              variant: selected
                  ? NeuSurfaceVariant.inset
                  : NeuSurfaceVariant.raised,
              borderRadius: NeuRadii.pill,
              borderColor: selected
                  ? tokens.accent
                  : (tokens.isMinimal ? tokens.border : null),
              padding: const EdgeInsets.symmetric(
                horizontal: NeuSpacing.s16,
                vertical: NeuSpacing.s12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: NeuSpacing.s8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: fgColor,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
