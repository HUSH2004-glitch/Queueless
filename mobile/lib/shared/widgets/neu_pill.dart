import 'package:flutter/material.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// An inset pill badge for compact read-only metadata such as queue wait times,
/// counts, or status summaries.
class NeuPill extends StatelessWidget {
  const NeuPill({
    required this.label,
    this.leading,
    this.textColor,
    this.mono = false,
    this.semanticsLabel,
    super.key,
  });

  final String label;
  final Widget? leading;
  final Color? textColor;
  final bool mono;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final baseStyle = Theme.of(context).textTheme.labelMedium;
    final style = baseStyle?.copyWith(
      color: textColor ?? tokens.text,
      fontFamily: mono ? NeuFonts.mono : baseStyle.fontFamily,
      fontWeight: FontWeight.w600,
    );

    return Semantics(
      container: true,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: NeuSurface(
        variant: NeuSurfaceVariant.inset,
        borderRadius: NeuRadii.pill,
        padding: const EdgeInsets.symmetric(
          horizontal: NeuSpacing.s12,
          vertical: NeuSpacing.s8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: NeuSpacing.s8),
            ],
            Flexible(
              child: Text(
                label,
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
