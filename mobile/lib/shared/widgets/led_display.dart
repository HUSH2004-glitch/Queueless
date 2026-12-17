import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Recessed amber-on-dark monospace LED readout panel for `NOW SERVING`,
/// the active ticket number, `NEXT` ticket, and queue details.
class LedDisplay extends StatelessWidget {
  const LedDisplay({
    required this.nowServing,
    required this.nextTicket,
    required this.details,
    this.nowServingLabel,
    this.nextLabel,
    this.semanticsLabel,
    super.key,
  });

  final String nowServing;
  final String nextTicket;
  final String details;
  final String? nowServingLabel;
  final String? nextLabel;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final strings = AppLocalizations.of(context);
    final servingHeader =
        nowServingLabel ?? strings?.nowServingCaps ?? 'NOW SERVING';
    final nextHeader = nextLabel ?? strings?.nextCaps ?? 'NEXT';
    final resolvedSemantics =
        semanticsLabel ??
        '$servingHeader $nowServing, $nextHeader $nextTicket, $details';

    final amberShadows = tokens.isMinimal
        ? null
        : [
            Shadow(
              color: tokens.ledAmber.withValues(alpha: 0.45),
              blurRadius: 10,
            ),
          ];

    final ledBezelTokens = tokens.isMinimal
        ? tokens
        : tokens.copyWith(
            highlight: const Color(0xFF332618),
            lowlight: const Color(0xFF090603),
          );

    return Semantics(
      container: true,
      label: resolvedSemantics,
      excludeSemantics: true,
      child: CustomPaint(
        painter: NeuInsetPainter(
          tokens: ledBezelTokens,
          radius: NeuRadii.card,
          fillColor: tokens.ledBg,
          borderColor: tokens.isMinimal ? tokens.border : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(NeuSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    servingHeader,
                    style: TextStyle(
                      fontFamily: NeuFonts.mono,
                      fontFamilyFallback: const [NeuFonts.ui, NeuFonts.urdu],
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: tokens.ledMuted,
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tokens.ledAmber,
                      boxShadow: tokens.isMinimal
                          ? null
                          : [
                              BoxShadow(
                                color: tokens.ledAmber.withValues(alpha: 0.65),
                                blurRadius: 8,
                              ),
                            ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NeuSpacing.s8),
              Text(
                nowServing,
                style: TextStyle(
                  fontFamily: NeuFonts.mono,
                  fontFamilyFallback: const [NeuFonts.ui, NeuFonts.urdu],
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  height: 1.05,
                  color: tokens.ledAmber,
                  shadows: amberShadows,
                ),
              ),
              const SizedBox(height: NeuSpacing.s12),
              Container(
                height: tokens.isMinimal ? 1.5 : 1,
                color: tokens.ledMuted.withValues(
                  alpha: tokens.isMinimal ? 1.0 : 0.35,
                ),
              ),
              const SizedBox(height: NeuSpacing.s12),
              Row(
                children: [
                  Text(
                    '$nextHeader ',
                    style: TextStyle(
                      fontFamily: NeuFonts.mono,
                      fontFamilyFallback: const [NeuFonts.ui, NeuFonts.urdu],
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                      color: tokens.ledMuted,
                    ),
                  ),
                  Text(
                    nextTicket,
                    style: TextStyle(
                      fontFamily: NeuFonts.mono,
                      fontFamilyFallback: const [NeuFonts.ui, NeuFonts.urdu],
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: tokens.ledAmber,
                      shadows: amberShadows,
                    ),
                  ),
                  const SizedBox(width: NeuSpacing.s12),
                  Expanded(
                    child: Text(
                      details,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: NeuFonts.mono,
                        fontFamilyFallback: const [NeuFonts.ui, NeuFonts.urdu],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: tokens.ledMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
