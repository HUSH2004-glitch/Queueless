import 'package:flutter/material.dart';
import 'package:mobile/core/theme/tokens.dart';

/// Announces progress through a multi-step flow using text and an indicator.
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    required this.currentStep,
    required this.stepCount,
    required this.label,
    super.key,
  }) : assert(stepCount > 0),
       assert(currentStep >= 0 && currentStep < stepCount);

  final int currentStep;
  final int stepCount;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    return Semantics(
      label: label,
      value: '${currentStep + 1}/$stepCount',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(NeuRadii.pill),
                child: LinearProgressIndicator(
                  value: (currentStep + 1) / stepCount,
                  minHeight: 8,
                  backgroundColor: tokens.surfaceInset,
                  valueColor: AlwaysStoppedAnimation(tokens.accent),
                ),
              ),
            ),
            const SizedBox(width: NeuSpacing.s12),
            Text('${currentStep + 1}/$stepCount'),
          ],
        ),
      ),
    );
  }
}
