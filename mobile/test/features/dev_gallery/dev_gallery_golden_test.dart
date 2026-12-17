import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/dev_gallery/presentation/dev_gallery_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/load_fonts.dart';

Widget _panelApp(ResolvedVisualMode mode, String title) {
  final appMode = switch (mode) {
    ResolvedVisualMode.light => AppThemeMode.light,
    ResolvedVisualMode.dark => AppThemeMode.dark,
    ResolvedVisualMode.minimal => AppThemeMode.minimal,
  };
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(mode: appMode),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: DesignSystemGalleryPanel(title: title, mode: mode),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadBundledTestFonts();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final entry in [
    (ResolvedVisualMode.light, 'Light', 'goldens/dev_gallery_light.png'),
    (ResolvedVisualMode.dark, 'Dark', 'goldens/dev_gallery_dark.png'),
    (ResolvedVisualMode.minimal, 'Minimal', 'goldens/dev_gallery_minimal.png'),
  ]) {
    testWidgets('gallery golden matches in ${entry.$2} mode', (tester) async {
      tester.view.physicalSize = const Size(444, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_panelApp(entry.$1, entry.$2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await expectLater(
        find.byType(DesignSystemGalleryPanel),
        matchesGoldenFile(entry.$3),
      );
    });
  }

  testWidgets('DevGalleryScreen renders all 3 modes and switches themes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAppTheme(mode: AppThemeMode.light),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const DevGalleryScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('gallery-panel-light')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('gallery-panel-dark')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('gallery-panel-dark')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('gallery-panel-minimal')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('gallery-panel-minimal')), findsOneWidget);
  });
}
