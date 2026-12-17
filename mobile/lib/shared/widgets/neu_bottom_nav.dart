import 'package:flutter/material.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Destination metadata for [NeuBottomNav].
@immutable
class NeuBottomNavItem {
  const NeuBottomNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.semanticsLabel,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String? semanticsLabel;
}

/// Three-destination neumorphic bottom navigation bar where the active
/// destination displays a filled icon and bold label inside an inset pill.
class NeuBottomNav extends StatelessWidget {
  const NeuBottomNav({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  final List<NeuBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    assert(items.length == 3, 'NeuBottomNav expects 3 destinations');
    final tokens = QueuelessTokens.of(context);
    final isEnabled = onTap != null;

    return NeuSurface(
      variant: NeuSurfaceVariant.raised,
      borderRadius: NeuRadii.card,
      padding: const EdgeInsets.symmetric(
        horizontal: NeuSpacing.s8,
        vertical: NeuSpacing.s8,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _NavTabButton(
                item: items[i],
                selected: i == selectedIndex,
                enabled: isEnabled,
                onTap: isEnabled ? () => onTap!(i) : null,
                tokens: tokens,
              ),
            ),
        ],
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.item,
    required this.selected,
    required this.enabled,
    required this.onTap,
    required this.tokens,
  });

  final NeuBottomNavItem item;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final QueuelessTokens tokens;

  @override
  Widget build(BuildContext context) {
    final color = !enabled
        ? tokens.muted
        : (selected ? tokens.accent : tokens.muted);

    final tabContent = ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NeuSpacing.s8,
          vertical: NeuSpacing.s8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? item.activeIcon : item.icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: NeuSpacing.s4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: item.semanticsLabel ?? item.label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(NeuRadii.button),
          onTap: onTap,
          child: selected
              ? NeuSurface(
                  variant: NeuSurfaceVariant.inset,
                  borderRadius: NeuRadii.button,
                  borderColor: tokens.isMinimal ? tokens.accent : null,
                  child: tabContent,
                )
              : tabContent,
        ),
      ),
    );
  }
}
