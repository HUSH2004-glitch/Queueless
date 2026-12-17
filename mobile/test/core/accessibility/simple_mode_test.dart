import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';
import 'package:mobile/shared/widgets/position_dial.dart';

void main() {
  test('Simple mode preference round-trips through local storage JSON', () {
    const original = UserPreferences(
      minimalMode: true,
      textScale: 1.5,
      highContrast: true,
      largeButtons: true,
      reduceMotion: true,
      voiceEnabled: false,
    );
    final restored = UserPreferences.fromJson(original.toLocalJson());
    expect(restored.minimalMode, isTrue);
    expect(restored.textScale, 1.5);
    expect(restored.highContrast, isTrue);
    expect(restored.largeButtons, isTrue);
    expect(restored.reduceMotion, isTrue);
  });

  testWidgets('Simple mode replaces the ticket dial with plain information', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(mode: AppThemeMode.minimal),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Center(child: PositionDial(position: 3, etaText: '9–15 min')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Position'), findsOneWidget);
    expect(find.text('Estimated wait 9–15 min'), findsOneWidget);
    expect(
      QueuelessTokens.of(tester.element(find.text('3'))).minTouchTarget,
      56,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
