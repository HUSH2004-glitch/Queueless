import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Bilingual pill chip displaying `"EN / اردو"` to toggle English and Urdu.
class LanguageChip extends StatelessWidget {
  const LanguageChip({
    required this.currentLanguageCode,
    required this.onPressed,
    this.semanticsLabel,
    super.key,
  });

  final String currentLanguageCode;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  bool get _isEnabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final strings = AppLocalizations.of(context);
    final isUrdu = currentLanguageCode == 'ur';
    final resolvedSemantics =
        semanticsLabel ??
        (isUrdu
            ? (strings?.switchToEnglish ?? 'Switch to English')
            : (strings?.switchToUrdu ?? 'Switch to Urdu'));

    final enStyle = TextStyle(
      fontFamily: NeuFonts.ui,
      fontSize: 13,
      fontWeight: !isUrdu ? FontWeight.w700 : FontWeight.w500,
      color: !_isEnabled
          ? tokens.muted
          : (!isUrdu ? tokens.accent : tokens.muted),
    );
    final dividerStyle = TextStyle(
      fontFamily: NeuFonts.ui,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: tokens.muted,
    );
    final urStyle = TextStyle(
      fontFamily: NeuFonts.urdu,
      fontSize: 14,
      fontWeight: isUrdu ? FontWeight.w700 : FontWeight.w400,
      color: !_isEnabled
          ? tokens.muted
          : (isUrdu ? tokens.accent : tokens.muted),
    );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: resolvedSemantics,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(NeuRadii.pill),
          onTap: _isEnabled ? onPressed : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: tokens.minTouchTarget,
              minWidth: tokens.minTouchTarget,
            ),
            child: NeuSurface(
              variant: _isEnabled
                  ? NeuSurfaceVariant.raised
                  : NeuSurfaceVariant.flat,
              borderRadius: NeuRadii.pill,
              borderColor: tokens.isMinimal ? tokens.border : null,
              padding: const EdgeInsets.symmetric(
                horizontal: NeuSpacing.s16,
                vertical: NeuSpacing.s12,
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('EN', style: enStyle),
                    Text(' / ', style: dividerStyle),
                    Text('اردو', style: urStyle),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
