import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Ceramic & Jade runtime logo selected from the checked-in branding kit.
///
/// The PNG fallback is intentional: the project has no SVG renderer dependency,
/// and the source kit supplies matching raster exports for Light, Dark, and
/// Simple mode use.
class BrandLogo extends StatelessWidget {
  const BrandLogo({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final variant = tokens.isDark ? 'on_dark' : 'on_light';
    final asset = compact
        ? 'assets/queueless/logos/$variant/symbol.png'
        : 'assets/queueless/logos/$variant/horizontal.png';

    return Image.asset(
      asset,
      width: compact ? 48 : 156,
      height: compact ? 48 : 44,
      fit: BoxFit.contain,
      semanticLabel: compact ? null : AppLocalizations.of(context)!.appTitle,
    );
  }
}
