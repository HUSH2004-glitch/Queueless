import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/status_dot.dart';

/// Tactile industrial ticket plate with four corner screws, small-caps
/// business title, and monospace `TICKET #NN` identifier.
class TicketPlate extends StatelessWidget {
  const TicketPlate({
    required this.businessName,
    required this.ticketNumber,
    this.serviceName,
    this.statusLabel,
    this.statusTone = StatusDotTone.accent,
    this.ticketPrefix,
    this.onTap,
    this.semanticsLabel,
    super.key,
  });

  final String businessName;
  final int ticketNumber;
  final String? serviceName;
  final String? statusLabel;
  final StatusDotTone statusTone;
  final String? ticketPrefix;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final strings = AppLocalizations.of(context);
    final prefix = ticketPrefix ?? strings?.ticketCaps ?? 'TICKET';
    final formattedNumber = ticketNumber.toString().padLeft(2, '0');
    final ticketCode = '$prefix #$formattedNumber';
    final resolvedSemantics =
        semanticsLabel ??
        '$businessName, $ticketCode${statusLabel != null ? ', $statusLabel' : ''}';

    final plateContent = NeuSurface(
      variant: NeuSurfaceVariant.raised,
      borderRadius: NeuRadii.card,
      child: CustomPaint(
        painter: _ScrewPlatePainter(tokens: tokens),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NeuSpacing.s24,
            vertical: NeuSpacing.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      businessName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: tokens.muted,
                      ),
                    ),
                  ),
                  if (statusLabel != null) ...[
                    const SizedBox(width: NeuSpacing.s8),
                    StatusDot(tone: statusTone, size: 8),
                    const SizedBox(width: NeuSpacing.s8),
                    Text(
                      statusLabel!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: NeuSpacing.s12),
              Text(
                ticketCode,
                style: TextStyle(
                  fontFamily: NeuFonts.mono,
                  fontFamilyFallback: const [NeuFonts.ui, NeuFonts.urdu],
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: tokens.text,
                ),
              ),
              if (serviceName != null) ...[
                const SizedBox(height: NeuSpacing.s8),
                Text(
                  serviceName!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      enabled: onTap != null,
      label: resolvedSemantics,
      excludeSemantics: true,
      child: onTap == null
          ? plateContent
          : Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(NeuRadii.card),
                onTap: onTap,
                child: plateContent,
              ),
            ),
    );
  }
}

class _ScrewPlatePainter extends CustomPainter {
  const _ScrewPlatePainter({required this.tokens});

  final QueuelessTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    const margin = 12.0;
    const screwRadius = 3.5;
    final centers = [
      const Offset(margin, margin),
      Offset(size.width - margin, margin),
      Offset(margin, size.height - margin),
      Offset(size.width - margin, size.height - margin),
    ];

    final fillPaint = Paint()
      ..color = tokens.isMinimal ? tokens.surfaceInset : tokens.lowlight
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = tokens.isMinimal
          ? tokens.border
          : tokens.muted.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = tokens.isMinimal ? 1.5 : 1.0;
    final slotPaint = Paint()
      ..color = tokens.isMinimal
          ? tokens.border
          : tokens.muted.withValues(alpha: 0.7)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < centers.length; i++) {
      final center = centers[i];
      canvas.drawCircle(center, screwRadius, fillPaint);
      canvas.drawCircle(center, screwRadius, borderPaint);
      final angle = (i.isEven ? 1 : -1) * math.pi / 4;
      final dx = math.cos(angle) * (screwRadius - 1.0);
      final dy = math.sin(angle) * (screwRadius - 1.0);
      canvas.drawLine(
        center - Offset(dx, dy),
        center + Offset(dx, dy),
        slotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ScrewPlatePainter oldDelegate) =>
      oldDelegate.tokens != tokens;
}
