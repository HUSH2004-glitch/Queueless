import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/tokens.dart';

double _linearize(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color color) {
  final r = _linearize(color.r);
  final g = _linearize(color.g);
  final b = _linearize(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  for (final tokens in [
    QueuelessTokens.light,
    QueuelessTokens.dark,
    QueuelessTokens.minimal,
  ]) {
    test('${tokens.mode.name} tokens meet WCAG contrast thresholds', () {
      for (final pair in tokens.contrastPairs) {
        final ratio = _contrastRatio(pair.foreground, pair.background);
        expect(
          ratio,
          greaterThanOrEqualTo(pair.minimumRatio),
          reason:
              '[${tokens.mode.name}] ${pair.name} contrast was '
              '${ratio.toStringAsFixed(2)}:1, expected >= ${pair.minimumRatio}:1',
        );
      }
    });
  }
}
