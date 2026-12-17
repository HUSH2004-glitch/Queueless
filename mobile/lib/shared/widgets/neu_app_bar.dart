import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/language_provider.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/theme/theme_controller.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/shared/widgets/language_chip.dart';
import 'package:mobile/shared/widgets/brand_logo.dart';
import 'package:mobile/shared/widgets/neu_icon_button.dart';
import 'package:mobile/shared/widgets/theme_switch.dart';

/// Shared Functionalist Neumorphism app bar with locale, theme, and
/// accessibility controls.
class NeuAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const NeuAppBar({
    this.showBackButton = false,
    this.onAccessibilityPressed,
    this.actions = const [],
    super.key,
  });

  final bool showBackButton;
  final VoidCallback? onAccessibilityPressed;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    final language =
        ref.watch(languageProvider).asData?.value.languageCode ?? 'en';
    final themeMode =
        ref.watch(themeControllerProvider).asData?.value ?? AppThemeMode.system;
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final resolvedMode = resolveVisualMode(themeMode, platformBrightness);
    final canPop = showBackButton || Navigator.of(context).canPop();

    return Material(
      color: tokens.canvas,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: preferredSize.height,
          padding: const EdgeInsetsDirectional.fromSTEB(
            NeuSpacing.s16,
            NeuSpacing.s8,
            NeuSpacing.s16,
            NeuSpacing.s8,
          ),
          decoration: tokens.isMinimal
              ? BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: tokens.border,
                      width: tokens.borderWidth,
                    ),
                  ),
                )
              : null,
          child: Row(
            children: [
              if (canPop) ...[
                NeuIconButton(
                  tooltip: strings.backLabel,
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: NeuSpacing.s4),
              ],
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: const BrandLogo(),
                ),
              ),
              if (onAccessibilityPressed != null)
                NeuIconButton(
                  icon: Icons.accessibility_new_rounded,
                  tooltip: strings.accessibilitySettings,
                  onPressed: onAccessibilityPressed,
                ),
              ...actions,
              Tooltip(
                message: language == 'ur'
                    ? strings.switchToEnglish
                    : strings.switchToUrdu,
                child: LanguageChip(
                  currentLanguageCode: language,
                  onPressed: () async {
                    final target = language == 'ur'
                        ? const Locale('en')
                        : const Locale('ur');
                    final authenticated =
                        ref.read(authProvider).asData?.value != null;
                    try {
                      await ref
                          .read(languageProvider.notifier)
                          .setLocale(target, updateProfile: authenticated);
                    } on ApiException {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(strings.languageUpdateFailed)),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: NeuSpacing.s8),
              ThemeSwitch(
                isDark: resolvedMode == ResolvedVisualMode.dark,
                onChanged: (_) => ref
                    .read(themeControllerProvider.notifier)
                    .toggleLightDark(platformBrightness),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
