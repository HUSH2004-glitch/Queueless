import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/motion.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Sun/moon neumorphic toggle switch for Light and Dark theme selection.
class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({
    required this.isDark,
    required this.onChanged,
    this.semanticsLabel,
    super.key,
  });

  final bool isDark;
  final ValueChanged<bool>? onChanged;
  final String? semanticsLabel;

  bool get _isEnabled => onChanged != null;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final strings = AppLocalizations.of(context);
    final resolvedLabel =
        semanticsLabel ??
        (isDark
            ? (strings?.switchThemeToLight ?? 'Switch to light mode')
            : (strings?.switchThemeToDark ?? 'Switch to dark mode'));

    final trackHeight = tokens.minTouchTarget;
    final trackWidth = trackHeight * 1.85;
    final thumbSize = trackHeight - 10;

    return Semantics(
      button: true,
      toggled: isDark,
      enabled: _isEnabled,
      label: resolvedLabel,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(NeuRadii.pill),
          onTap: _isEnabled ? () => onChanged!(!isDark) : null,
          child: SizedBox(
            width: trackWidth,
            height: trackHeight,
            child: CustomPaint(
              painter: NeuInsetPainter(
                tokens: tokens,
                radius: NeuRadii.pill,
                fillColor: tokens.surfaceInset,
              ),
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8),
                          child: Icon(
                            Icons.wb_sunny_rounded,
                            size: 16,
                            color: isDark ? tokens.muted : tokens.warning,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: Icon(
                            Icons.nightlight_round,
                            size: 16,
                            color: isDark ? tokens.accent : tokens.muted,
                          ),
                        ),
                      ],
                    ),
                    AnimatedAlign(
                      duration: NeuMotion.switchDuration(context),
                      curve: NeuMotion.curve,
                      alignment: isDark
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Container(
                        width: thumbSize,
                        height: thumbSize,
                        decoration: neuRaisedDecoration(
                          tokens,
                          radius: NeuRadii.pill,
                          color: _isEnabled
                              ? tokens.surfaceRaised
                              : tokens.surfaceInset,
                          borderColor: tokens.isMinimal ? tokens.border : null,
                        ),
                        child: Icon(
                          isDark
                              ? Icons.nightlight_round
                              : Icons.wb_sunny_rounded,
                          size: 18,
                          color: _isEnabled
                              ? (isDark ? tokens.accent : tokens.warning)
                              : tokens.muted,
                        ),
                      ),
                    ),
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
