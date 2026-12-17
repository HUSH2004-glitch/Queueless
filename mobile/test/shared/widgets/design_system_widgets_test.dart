import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/help_sheet.dart';
import 'package:mobile/shared/widgets/language_chip.dart';
import 'package:mobile/shared/widgets/led_display.dart';
import 'package:mobile/shared/widgets/neu_bottom_nav.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_chip.dart';
import 'package:mobile/shared/widgets/neu_dialog.dart';
import 'package:mobile/shared/widgets/neu_dropdown.dart';
import 'package:mobile/shared/widgets/neu_icon_button.dart';
import 'package:mobile/shared/widgets/neu_list_tile.dart';
import 'package:mobile/shared/widgets/neu_pill.dart';
import 'package:mobile/shared/widgets/neu_search_field.dart';
import 'package:mobile/shared/widgets/neu_slider.dart';
import 'package:mobile/shared/widgets/neu_snackbar.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/neu_switch.dart';
import 'package:mobile/shared/widgets/offline_banner.dart';
import 'package:mobile/shared/widgets/position_dial.dart';
import 'package:mobile/shared/widgets/skeleton_loader.dart';
import 'package:mobile/shared/widgets/step_indicator.dart';
import 'package:mobile/shared/widgets/status_dot.dart';
import 'package:mobile/shared/widgets/theme_switch.dart';
import 'package:mobile/shared/widgets/ticket_plate.dart';

Widget _wrap(
  Widget child, {
  AppThemeMode mode = AppThemeMode.light,
  Locale locale = const Locale('en'),
}) {
  final theme = buildAppTheme(mode: mode, locale: locale);
  final tokens = theme.extension<QueuelessTokens>()!;
  return MaterialApp(
    theme: theme,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, body) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: effectiveTextScaler(
            media,
            userScale: 1.0,
            tokens: tokens,
          ),
        ),
        child: body!,
      );
    },
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('stage-one controls expose behavior and accessible labels', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var iconPressed = false;
    var switchValue = false;
    var sliderValue = 0.5;
    String? selectedValue = 'light';
    var tilePressed = false;

    await tester.pumpWidget(
      _wrap(
        ListView(
          children: [
            NeuIconButton(
              icon: Icons.help_outline,
              tooltip: 'Help',
              onPressed: () => iconPressed = true,
            ),
            NeuSwitch(
              value: switchValue,
              label: 'Enable setting',
              onChanged: (value) => switchValue = value,
            ),
            NeuSlider(
              value: sliderValue,
              min: 0,
              max: 1,
              label: 'Text size',
              onChanged: (value) => sliderValue = value,
            ),
            NeuDropdown<String>(
              label: 'Theme',
              value: selectedValue,
              items: const [
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
              ],
              onChanged: (value) => selectedValue = value,
            ),
            NeuListTile(
              title: const Text('Queue'),
              semanticsLabel: 'Queue details',
              onTap: () => tilePressed = true,
            ),
            const OfflineBanner(message: 'Offline'),
            const StepIndicator(currentStep: 1, stepCount: 3, label: 'Setup'),
            const SkeletonLoader(height: 24),
          ],
        ),
      ),
    );

    expect(find.bySemanticsLabel('Help'), findsOneWidget);
    expect(find.bySemanticsLabel('Enable setting'), findsOneWidget);
    expect(find.bySemanticsLabel('Text size'), findsOneWidget);
    expect(find.bySemanticsLabel('Queue details'), findsOneWidget);
    final offlineSemantics = tester.widget<Semantics>(
      find
          .descendant(
            of: find.byType(OfflineBanner),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(offlineSemantics.properties.label, 'Offline');
    expect(offlineSemantics.properties.liveRegion, isTrue);

    await tester.tap(find.bySemanticsLabel('Help'));
    await tester.pump();
    expect(iconPressed, isTrue);
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(switchValue, isTrue);
    await tester.ensureVisible(find.byType(NeuListTile));
    await tester.tap(find.byType(NeuListTile));
    await tester.pump();
    expect(tilePressed, isTrue);

    await tester.ensureVisible(find.byType(DropdownButton<String>));
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(selectedValue, 'dark');

    await tester.ensureVisible(find.byType(Slider));
    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await tester.pump();
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 0);
    expect(slider.max, 1);
    expect(sliderValue, isNot(0.5));
    semantics.dispose();
  });

  testWidgets('NeuDialog, HelpSheet, and Undo snackbar present actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var undoPressed = false;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                key: const Key('open-neu-dialog'),
                onPressed: () => NeuDialog.show<void>(
                  context: context,
                  title: 'Confirm',
                  content: const Text('Continue?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
                child: const Text('Dialog'),
              ),
              TextButton(
                key: const Key('open-help-sheet'),
                onPressed: () => HelpSheet.show(
                  context: context,
                  title: 'Help',
                  message: 'Queue help',
                  closeLabel: 'Close',
                ),
                child: const Text('Help sheet'),
              ),
              TextButton(
                key: const Key('show-undo-snackbar'),
                onPressed: () => NeuSnackbar.show(
                  context: context,
                  message: 'Removed',
                  actionLabel: 'Undo',
                  onAction: () => undoPressed = true,
                ),
                child: const Text('Snackbar'),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-neu-dialog')));
    await tester.pumpAndSettle();
    expect(find.text('Continue?'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-help-sheet')));
    await tester.pumpAndSettle();
    expect(find.text('Queue help'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('show-undo-snackbar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    expect(undoPressed, isTrue);
  });

  testWidgets('NeuSurface renders raised, inset, flat with semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuSurface(
              variant: NeuSurfaceVariant.raised,
              semanticsLabel: 'Raised surface',
              child: Text('Raised'),
            ),
            NeuSurface(
              variant: NeuSurfaceVariant.inset,
              semanticsLabel: 'Inset surface',
              child: Text('Inset'),
            ),
            NeuSurface(
              variant: NeuSurfaceVariant.flat,
              semanticsLabel: 'Flat surface',
              child: Text('Flat'),
            ),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Raised surface'), findsOneWidget);
    expect(find.bySemanticsLabel('Inset surface'), findsOneWidget);
    expect(find.bySemanticsLabel('Flat surface'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('NeuButton fires taps, ignores disabled/loading, has semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;

    await tester.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuButton(
              label: 'Join Queue',
              variant: NeuButtonVariant.primary,
              onPressed: () => taps++,
            ),
            const SizedBox(height: 8),
            const NeuButton(
              label: 'Disabled Action',
              variant: NeuButtonVariant.cta,
              onPressed: null,
            ),
            const SizedBox(height: 8),
            NeuButton(
              label: 'Busy Action',
              variant: NeuButtonVariant.danger,
              isLoading: true,
              onPressed: () => taps++,
            ),
          ],
        ),
      ),
    );

    expect(find.bySemanticsLabel('Join Queue'), findsOneWidget);
    expect(find.bySemanticsLabel('Disabled Action'), findsOneWidget);
    expect(find.bySemanticsLabel('Busy Action'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Join Queue'));
    await tester.tap(find.bySemanticsLabel('Disabled Action'));
    await tester.tap(find.bySemanticsLabel('Busy Action'));
    await tester.pump();
    expect(taps, 1);

    // Minimal mode guarantees >= 56dp height and >= 1.15 text scaling.
    await tester.pumpWidget(
      _wrap(
        NeuButton(label: 'Minimal Button', onPressed: () {}),
        mode: AppThemeMode.minimal,
      ),
    );
    final size = tester.getSize(find.byType(NeuButton));
    expect(size.height, greaterThanOrEqualTo(56));
    final ctx = tester.element(find.byType(NeuButton));
    expect(MediaQuery.textScalerOf(ctx).scale(10), greaterThanOrEqualTo(11.5));

    semantics.dispose();
  });

  testWidgets('NeuPill renders text and semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        const NeuPill(
          label: '~10 min wait',
          leading: StatusDot(tone: StatusDotTone.success),
        ),
      ),
    );
    expect(find.text('~10 min wait'), findsOneWidget);
    expect(find.bySemanticsLabel('~10 min wait'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('NeuChip fires onSelected and ignores disabled taps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var selected = false;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeuChip(
                  label: 'Barber',
                  selected: selected,
                  onSelected: (v) => setState(() => selected = v),
                ),
                const SizedBox(width: 8),
                NeuChip(
                  label: 'Locked',
                  selected: false,
                  enabled: false,
                  onSelected: (_) => selected = true,
                ),
              ],
            );
          },
        ),
      ),
    );

    expect(find.bySemanticsLabel('Barber'), findsOneWidget);
    expect(find.bySemanticsLabel('Locked'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Barber'));
    await tester.pump();
    expect(selected, isTrue);

    await tester.tap(find.bySemanticsLabel('Locked'));
    await tester.pump();
    expect(selected, isTrue);
    semantics.dispose();
  });

  testWidgets('NeuSearchField emits text, clears, and blocks disabled input', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    String? latest;
    await tester.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuSearchField(
              hintText: 'Search business',
              onChanged: (v) => latest = v,
            ),
            const SizedBox(height: 8),
            NeuSearchField(
              hintText: 'Disabled search',
              enabled: false,
              onChanged: (v) => latest = 'disabled:$v',
            ),
          ],
        ),
      ),
    );

    expect(find.bySemanticsLabel('Search business'), findsOneWidget);
    expect(find.bySemanticsLabel('Disabled search'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Crescent');
    await tester.pump();
    expect(latest, 'Crescent');

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(latest, '');

    // Pump an isolated disabled field so focus from the first field cannot
    // receive synthetic testTextInput events.
    await tester.pumpWidget(
      _wrap(
        NeuSearchField(
          hintText: 'Disabled search',
          enabled: false,
          onChanged: (v) => latest = 'disabled:$v',
        ),
      ),
    );
    await tester.tap(find.byType(NeuSearchField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(latest, '');
    semantics.dispose();
  });

  testWidgets('ThemeSwitch toggles and ignores disabled taps', (tester) async {
    final semantics = tester.ensureSemantics();
    var isDark = false;
    await tester.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ThemeSwitch(
              isDark: isDark,
              semanticsLabel: 'Toggle theme',
              onChanged: (v) => isDark = v,
            ),
            const SizedBox(height: 8),
            const ThemeSwitch(
              isDark: true,
              semanticsLabel: 'Disabled switch',
              onChanged: null,
            ),
          ],
        ),
      ),
    );

    expect(find.bySemanticsLabel('Toggle theme'), findsOneWidget);
    expect(find.bySemanticsLabel('Disabled switch'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Toggle theme'));
    await tester.pump();
    expect(isDark, isTrue);

    await tester.tap(find.bySemanticsLabel('Disabled switch'));
    await tester.pump();
    expect(isDark, isTrue);
    semantics.dispose();
  });

  testWidgets('LanguageChip renders EN / اردو, fires tap, ignores disabled', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LanguageChip(
              currentLanguageCode: 'en',
              semanticsLabel: 'Language toggle',
              onPressed: () => taps++,
            ),
            const SizedBox(height: 8),
            const LanguageChip(
              currentLanguageCode: 'ur',
              semanticsLabel: 'Language disabled',
              onPressed: null,
            ),
          ],
        ),
      ),
    );

    expect(find.text('EN'), findsNWidgets(2));
    expect(find.text('اردو'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Language toggle'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Language toggle'));
    await tester.tap(find.bySemanticsLabel('Language disabled'));
    await tester.pump();
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('StatusDot renders with semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        const StatusDot(
          tone: StatusDotTone.warning,
          semanticsLabel: 'Queue paused',
        ),
        mode: AppThemeMode.dark,
      ),
    );
    expect(find.bySemanticsLabel('Queue paused'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('TicketPlate renders uppercase business, mono ticket, and taps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        TicketPlate(
          businessName: 'Crescent Barber',
          ticketNumber: 12,
          serviceName: 'Haircut',
          statusLabel: 'Waiting',
          onTap: () => tapped = true,
        ),
      ),
    );
    expect(find.text('CRESCENT BARBER'), findsOneWidget);
    expect(find.text('TICKET #12'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Crescent Barber, TICKET #12, Waiting'),
      findsOneWidget,
    );

    await tester.tap(find.byType(TicketPlate));
    await tester.pump();
    expect(tapped, isTrue);
    semantics.dispose();
  });

  testWidgets('PositionDial renders ticks, position, ETA, and semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(const PositionDial(position: 3, total: 12, etaText: '~12 min')),
    );
    await tester.pumpAndSettle();
    expect(find.text('POSITION'), findsOneWidget);
    expect(find.text('#03'), findsOneWidget);
    expect(find.text('~12 min'), findsOneWidget);
    expect(find.bySemanticsLabel('POSITION 3, ~12 min'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('LedDisplay renders NOW SERVING, NEXT, details, and semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        const LedDisplay(
          nowServing: '#09',
          nextTicket: '#10',
          details: '8 WAITING',
        ),
      ),
    );
    expect(find.text('NOW SERVING'), findsOneWidget);
    expect(find.text('#09'), findsOneWidget);
    expect(find.text('#10'), findsOneWidget);
    expect(find.text('8 WAITING'), findsOneWidget);
    expect(
      find.bySemanticsLabel('NOW SERVING #09, NEXT #10, 8 WAITING'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets(
    'NeuBottomNav shows bold active + filled icon, fires tap, ignores disabled',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var selected = 0;
      const items = [
        NeuBottomNavItem(
          label: 'Discover',
          icon: Icons.explore_outlined,
          activeIcon: Icons.explore,
        ),
        NeuBottomNavItem(
          label: 'Tickets',
          icon: Icons.confirmation_number_outlined,
          activeIcon: Icons.confirmation_number,
        ),
        NeuBottomNavItem(
          label: 'Profile',
          icon: Icons.person_outline,
          activeIcon: Icons.person,
        ),
      ];

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return NeuBottomNav(
                items: items,
                selectedIndex: selected,
                onTap: (index) => setState(() => selected = index),
              );
            },
          ),
        ),
      );

      expect(find.byIcon(Icons.explore), findsOneWidget);
      expect(find.byIcon(Icons.confirmation_number_outlined), findsOneWidget);
      expect(find.bySemanticsLabel('Tickets'), findsOneWidget);

      final activeText = tester.widget<Text>(find.text('Discover'));
      expect(activeText.style?.fontWeight, FontWeight.w700);

      await tester.tap(find.bySemanticsLabel('Tickets'));
      await tester.pump();
      expect(selected, 1);
      expect(find.byIcon(Icons.confirmation_number), findsOneWidget);

      // Disabled nav ignores taps.
      await tester.pumpWidget(
        _wrap(const NeuBottomNav(items: items, selectedIndex: 0, onTap: null)),
      );
      await tester.tap(find.bySemanticsLabel('Profile'));
      await tester.pump();
      expect(selected, 1);
      semantics.dispose();
    },
  );
}
