import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/language_provider.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/theme_controller.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/shared/widgets/empty_state.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/help_sheet.dart';
import 'package:mobile/shared/widgets/language_chip.dart';
import 'package:mobile/shared/widgets/led_display.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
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
import 'package:mobile/shared/widgets/neu_text_field.dart';
import 'package:mobile/shared/widgets/offline_banner.dart';
import 'package:mobile/shared/widgets/position_dial.dart';
import 'package:mobile/shared/widgets/skeleton_loader.dart';
import 'package:mobile/shared/widgets/step_indicator.dart';
import 'package:mobile/shared/widgets/status_dot.dart';
import 'package:mobile/shared/widgets/theme_switch.dart';
import 'package:mobile/shared/widgets/ticket_plate.dart';

/// Development-only design system gallery mounted at `/dev/gallery`.
///
/// Allows toggling the persisted app theme (`Light`, `Dark`, `System`,
/// `Minimal`) and previews every component in Light, Dark, and Minimal modes.
class DevGalleryScreen extends ConsumerWidget {
  const DevGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final activeMode =
        ref.watch(themeControllerProvider).asData?.value ?? AppThemeMode.system;
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final resolvedActive = resolveVisualMode(activeMode, platformBrightness);
    final currentLocale =
        ref.watch(languageProvider).asData?.value ?? const Locale('en');

    return Scaffold(
      appBar: NeuAppBar(
        onAccessibilityPressed: () => openAccessibilitySettings(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(NeuSpacing.s16),
        children: [
          NeuSurface(
            padding: const EdgeInsets.all(NeuSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.galleryTokensSection,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: NeuSpacing.s12),
                Wrap(
                  spacing: NeuSpacing.s8,
                  runSpacing: NeuSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ThemeSwitch(
                      isDark: resolvedActive == ResolvedVisualMode.dark,
                      onChanged: (_) => ref
                          .read(themeControllerProvider.notifier)
                          .toggleLightDark(platformBrightness),
                    ),
                    LanguageChip(
                      currentLanguageCode: currentLocale.languageCode,
                      onPressed: () {
                        final next = currentLocale.languageCode == 'ur'
                            ? const Locale('en')
                            : const Locale('ur');
                        ref
                            .read(languageProvider.notifier)
                            .setLocale(next, updateProfile: false);
                      },
                    ),
                    for (final entry in [
                      (AppThemeMode.light, strings.themeModeLight),
                      (AppThemeMode.dark, strings.themeModeDark),
                      (AppThemeMode.system, strings.themeModeSystem),
                      (AppThemeMode.minimal, strings.themeModeMinimal),
                    ])
                      NeuChip(
                        label: entry.$2,
                        selected: activeMode == entry.$1,
                        onSelected: (_) => ref
                            .read(themeControllerProvider.notifier)
                            .setMode(entry.$1),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: NeuSpacing.s24),
          DesignSystemGalleryPanel(
            key: const ValueKey('gallery-panel-light'),
            title: strings.themeModeLight,
            mode: ResolvedVisualMode.light,
            locale: currentLocale,
          ),
          const SizedBox(height: NeuSpacing.s24),
          DesignSystemGalleryPanel(
            key: const ValueKey('gallery-panel-dark'),
            title: strings.themeModeDark,
            mode: ResolvedVisualMode.dark,
            locale: currentLocale,
          ),
          const SizedBox(height: NeuSpacing.s24),
          DesignSystemGalleryPanel(
            key: const ValueKey('gallery-panel-minimal'),
            title: strings.themeModeMinimal,
            mode: ResolvedVisualMode.minimal,
            locale: currentLocale,
          ),
        ],
      ),
    );
  }
}

/// Self-contained showcase panel rendering the shared design-system components
/// under a specific [ResolvedVisualMode] (`light`, `dark`, or `minimal`).
class DesignSystemGalleryPanel extends StatefulWidget {
  const DesignSystemGalleryPanel({
    required this.title,
    required this.mode,
    this.locale = const Locale('en'),
    super.key,
  });

  final String title;
  final ResolvedVisualMode mode;
  final Locale locale;

  @override
  State<DesignSystemGalleryPanel> createState() =>
      _DesignSystemGalleryPanelState();
}

class _DesignSystemGalleryPanelState extends State<DesignSystemGalleryPanel> {
  bool _chipSelected = true;
  bool _switchValue = true;
  double _sliderValue = 0.5;
  String _selectedMode = 'light';
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appMode = switch (widget.mode) {
      ResolvedVisualMode.light => AppThemeMode.light,
      ResolvedVisualMode.dark => AppThemeMode.dark,
      ResolvedVisualMode.minimal => AppThemeMode.minimal,
    };
    final theme = buildAppTheme(mode: appMode, locale: widget.locale);
    final tokens = theme.extension<QueuelessTokens>()!;
    final strings = AppLocalizations.of(context);
    final media = MediaQuery.of(context);

    return Theme(
      data: theme,
      child: MediaQuery(
        data: media.copyWith(
          textScaler: effectiveTextScaler(
            media,
            userScale: 1.0,
            tokens: tokens,
          ),
        ),
        child: Builder(
          builder: (context) {
            return Container(
              padding: const EdgeInsets.all(NeuSpacing.s20),
              decoration: BoxDecoration(
                color: tokens.canvas,
                borderRadius: BorderRadius.circular(NeuRadii.card),
                border: Border.all(
                  color: tokens.isMinimal
                      ? tokens.border
                      : tokens.lowlight.withValues(alpha: 0.6),
                  width: tokens.isMinimal ? tokens.borderWidth : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      NeuPill(
                        label: strings?.queueOpen ?? 'Open',
                        leading: StatusDot(
                          tone: StatusDotTone.success,
                          semanticsLabel: strings?.queueOpen ?? 'Open',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NeuSpacing.s16),
                  Row(
                    children: [
                      Expanded(
                        child: NeuSurface(
                          variant: NeuSurfaceVariant.raised,
                          padding: EdgeInsets.all(NeuSpacing.s16),
                          child: Text(strings!.galleryRaised),
                        ),
                      ),
                      const SizedBox(width: NeuSpacing.s12),
                      Expanded(
                        child: NeuSurface(
                          variant: NeuSurfaceVariant.inset,
                          padding: EdgeInsets.all(NeuSpacing.s16),
                          child: Text(strings!.galleryInset),
                        ),
                      ),
                      const SizedBox(width: NeuSpacing.s12),
                      Expanded(
                        child: NeuSurface(
                          variant: NeuSurfaceVariant.flat,
                          padding: EdgeInsets.all(NeuSpacing.s16),
                          child: Text(strings!.galleryFlat),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NeuSpacing.s16),
                  NeuButton(
                    label: strings?.joinQueue ?? 'Join queue',
                    variant: NeuButtonVariant.primary,
                    onPressed: () {},
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: NeuButton(
                          label: strings?.callNextAction ?? 'Call next',
                          variant: NeuButtonVariant.cta,
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(width: NeuSpacing.s12),
                      Expanded(
                        child: NeuButton(
                          label: strings?.keepTicket ?? 'Keep ticket',
                          variant: NeuButtonVariant.secondary,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  Row(
                    children: [
                      Expanded(
                        child: NeuButton(
                          label: strings?.cancelTicket ?? 'Cancel ticket',
                          variant: NeuButtonVariant.danger,
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(width: NeuSpacing.s12),
                      Expanded(
                        child: NeuButton(
                          label: strings?.loading ?? 'Loading',
                          isLoading: true,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: NeuSpacing.s16),
                  NeuSearchField(
                    hintText:
                        strings?.searchBusinesses ?? 'Search by business name',
                  ),
                  const SizedBox(height: NeuSpacing.s16),
                  NeuTextField(
                    labelText: strings?.emailLabel ?? 'Email',
                    hintText: strings?.emailLabel ?? 'Email',
                  ),
                  const SizedBox(height: NeuSpacing.s16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      NeuIconButton(
                        icon: Icons.help_outline,
                        tooltip: strings?.helpTitle ?? 'Help',
                        onPressed: () => HelpSheet.show(
                          context: context,
                          title: strings?.helpTitle ?? 'Help',
                          message:
                              strings?.galleryTokensSection ?? 'Design system',
                          closeLabel: strings?.closeAction ?? 'Close',
                        ),
                      ),
                      NeuSwitch(
                        value: _switchValue,
                        label: strings?.themeModeDark ?? 'Dark mode',
                        onChanged: (value) =>
                            setState(() => _switchValue = value),
                      ),
                    ],
                  ),
                  NeuSlider(
                    value: _sliderValue,
                    min: 0,
                    max: 1,
                    divisions: 10,
                    label: strings?.textScaleLabel ?? 'Scale',
                    valueLabel: _sliderValue.toStringAsFixed(1),
                    onChanged: (value) => setState(() => _sliderValue = value),
                  ),
                  NeuDropdown<String>(
                    label: strings?.themeLabel ?? 'Theme',
                    value: _selectedMode,
                    items: [
                      DropdownMenuItem(
                        value: 'light',
                        child: Text(strings?.themeModeLight ?? 'Light'),
                      ),
                      DropdownMenuItem(
                        value: 'dark',
                        child: Text(strings?.themeModeDark ?? 'Dark'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedMode = value);
                    },
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  NeuListTile(
                    title: Text(strings?.ownerQueueTitle ?? 'Queue'),
                    subtitle: Text(strings?.queueOpen ?? 'Open'),
                    leading: const Icon(Icons.queue),
                    trailing: const Icon(Icons.chevron_right),
                    semanticsLabel: strings?.ownerQueueTitle ?? 'Queue',
                    onTap: () {},
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  SizedBox(height: 96, child: const LoadingState()),
                  const SizedBox(height: NeuSpacing.s12),
                  SizedBox(height: 160, child: const EmptyState()),
                  const SizedBox(height: NeuSpacing.s12),
                  SizedBox(
                    height: 220,
                    child: ErrorState(
                      message:
                          strings?.serverError ?? 'Service is unavailable.',
                      onRetry: () {},
                    ),
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  OfflineBanner(
                    message: strings?.connectionOffline ?? 'Offline',
                    retryLabel: strings?.retry ?? 'Retry',
                    onRetry: () {},
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  StepIndicator(
                    currentStep: 1,
                    stepCount: 3,
                    label: strings?.registerTitle ?? 'Registration',
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  const SkeletonLoader(height: 32),
                  const SizedBox(height: NeuSpacing.s12),
                  NeuButton(
                    label: strings?.devGalleryTitle ?? 'Open dialog',
                    onPressed: () => NeuDialog.show<void>(
                      context: context,
                      title: strings?.devGalleryTitle ?? 'Gallery',
                      content: Text(
                        strings?.galleryTokensSection ?? 'Design system',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(strings?.closeAction ?? 'Close'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: NeuSpacing.s12),
                  NeuButton(
                    label: strings?.retry ?? 'Show snackbar',
                    variant: NeuButtonVariant.secondary,
                    onPressed: () => NeuSnackbar.show(
                      context: context,
                      message: strings?.queueUpdated ?? 'Updated',
                      actionLabel: strings?.undoAction ?? 'Undo',
                      onAction: () {},
                    ),
                  ),
                  const SizedBox(height: NeuSpacing.s16),
                  Wrap(
                    spacing: NeuSpacing.s12,
                    runSpacing: NeuSpacing.s12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      NeuChip(
                        label: strings?.categoryBarber ?? 'Barber',
                        selected: _chipSelected,
                        onSelected: (v) => setState(() => _chipSelected = v),
                      ),
                      NeuChip(
                        label: strings?.categoryClinic ?? 'Clinic',
                        selected: !_chipSelected,
                        onSelected: (v) => setState(() => _chipSelected = !v),
                      ),
                      ThemeSwitch(
                        isDark: widget.mode == ResolvedVisualMode.dark,
                        onChanged: (_) {},
                      ),
                      LanguageChip(
                        currentLanguageCode: widget.locale.languageCode,
                        onPressed: () {},
                      ),
                      const StatusDot(
                        tone: StatusDotTone.success,
                        semanticsLabel: 'Online',
                      ),
                      const StatusDot(
                        tone: StatusDotTone.warning,
                        semanticsLabel: 'Paused',
                      ),
                      const StatusDot(
                        tone: StatusDotTone.danger,
                        semanticsLabel: 'Closed',
                      ),
                    ],
                  ),
                  const SizedBox(height: NeuSpacing.s20),
                  TicketPlate(
                    businessName: 'Crescent Barber Co.',
                    ticketNumber: 12,
                    serviceName: 'Classic Haircut',
                    statusLabel: strings?.statusWaiting ?? 'Waiting',
                    statusTone: StatusDotTone.accent,
                  ),
                  const SizedBox(height: NeuSpacing.s20),
                  const Center(
                    child: PositionDial(
                      position: 3,
                      total: 12,
                      etaText: '~12 min',
                    ),
                  ),
                  const SizedBox(height: NeuSpacing.s20),
                  const LedDisplay(
                    nowServing: '#09',
                    nextTicket: '#10',
                    details: '12 WAITING',
                  ),
                  const SizedBox(height: NeuSpacing.s20),
                  NeuBottomNav(
                    selectedIndex: _navIndex,
                    onTap: (index) => setState(() => _navIndex = index),
                    items: [
                      NeuBottomNavItem(
                        label: strings?.discoverTab ?? 'Discover',
                        icon: Icons.explore_outlined,
                        activeIcon: Icons.explore,
                      ),
                      NeuBottomNavItem(
                        label: strings?.ticketsTab ?? 'My tickets',
                        icon: Icons.confirmation_number_outlined,
                        activeIcon: Icons.confirmation_number,
                      ),
                      NeuBottomNavItem(
                        label: strings?.profileTab ?? 'Profile',
                        icon: Icons.person_outline,
                        activeIcon: Icons.person,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
