import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/accessibility/data/accessibility_preferences.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/profile/application/profile_preferences_provider.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';
import 'package:mobile/shared/widgets/primary_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

const accessibilityOfferShownKey = 'accessibility_offer_shown';

Future<void> maybeShowAccessibilityOffer(BuildContext context) async {
  await Future<void>.delayed(const Duration(milliseconds: 1500));
  if (!context.mounted) return;
  final storage = await SharedPreferences.getInstance();
  if (storage.getBool(accessibilityOfferShownKey) ?? false) return;
  await storage.setBool(accessibilityOfferShownKey, true);
  if (!context.mounted) return;
  final strings = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(context).showMaterialBanner(
    MaterialBanner(
      content: Text(
        '${strings.accessibilityOfferTitle}: ${strings.accessibilityOfferBody}',
      ),
      actions: [
        TextButton(
          onPressed: () => ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
          child: Text(strings.notNow),
        ),
        TextButton(
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
            openAccessibilitySettings(context);
          },
          child: Text(strings.openAccessibilitySettings),
        ),
      ],
    ),
  );
}

Future<void> openAccessibilitySettings(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => const AccessibilitySettingsScreen(),
    ),
  );
}

class AccessibilitySettingsScreen extends ConsumerStatefulWidget {
  const AccessibilitySettingsScreen({super.key});

  @override
  ConsumerState<AccessibilitySettingsScreen> createState() =>
      _AccessibilitySettingsScreenState();
}

class _AccessibilitySettingsScreenState
    extends ConsumerState<AccessibilitySettingsScreen> {
  late AccessibilityPreferences _draft;
  bool _saving = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _draft =
        ref.read(authProvider).asData?.value?.accessibilityPreferences ??
        AccessibilityPreferences.defaults;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final savedPreferences = ref
        .watch(authProvider)
        .asData
        ?.value
        ?.accessibilityPreferences;
    final preferences = _dirty ? _draft : savedPreferences ?? _draft;
    final profilePreferences =
        ref.watch(profilePreferencesProvider).asData?.value ??
        UserPreferences.defaults;
    return Scaffold(
      appBar: AppBar(title: Text(strings.accessibilityTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            strings.accessibilityIntro,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Text(
            strings.textScaleLabel,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(strings.textScaleHelp),
          Semantics(
            label: strings.textScaleLabel,
            value: strings.textScaleValue(
              (preferences.textScale * 100).round(),
            ),
            child: Slider(
              key: const Key('accessibility-text-scale'),
              value: preferences.textScale,
              min: 1,
              max: 2,
              divisions: 4,
              label: strings.textScaleValue(
                (preferences.textScale * 100).round(),
              ),
              semanticFormatterCallback: (value) =>
                  strings.textScaleValue((value * 100).round()),
              onChanged: _saving
                  ? null
                  : (value) => setState(() {
                      _draft = preferences.copyWith(textScale: value);
                      _dirty = true;
                    }),
            ),
          ),
          Center(
            child: Text(
              strings.textScaleValue((preferences.textScale * 100).round()),
              key: const Key('accessibility-text-scale-value'),
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            key: const Key('accessibility-high-contrast'),
            contentPadding: EdgeInsets.zero,
            title: Text(strings.highContrastLabel),
            subtitle: Text(strings.highContrastHelp),
            value: preferences.highContrast,
            onChanged: _saving
                ? null
                : (value) => setState(() {
                    _draft = preferences.copyWith(highContrast: value);
                    _dirty = true;
                  }),
          ),
          SwitchListTile(
            key: const Key('accessibility-large-buttons'),
            contentPadding: EdgeInsets.zero,
            title: Text(strings.largeButtonsLabel),
            subtitle: Text(strings.largeButtonsHelp),
            value: preferences.largeButtons,
            onChanged: _saving
                ? null
                : (value) => setState(() {
                    _draft = preferences.copyWith(largeButtons: value);
                    _dirty = true;
                  }),
          ),
          const SizedBox(height: 16),
          Text(
            strings.announcementFrequencyLabel,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<AnnouncementFrequency>(
            key: const Key('accessibility-announcement-frequency'),
            initialValue: preferences.announcementFrequency,
            decoration: InputDecoration(
              labelText: strings.announcementFrequencyLabel,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(
                value: AnnouncementFrequency.off,
                child: Text(strings.announcementsOff),
              ),
              DropdownMenuItem(
                value: AnnouncementFrequency.once,
                child: Text(strings.announceOnceWhenCalled),
              ),
            ],
            onChanged: _saving
                ? null
                : (value) {
                    if (value == null) return;
                    setState(() {
                      _draft = preferences.copyWith(
                        announcementFrequency: value,
                      );
                      _dirty = true;
                    });
                  },
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            key: const Key('save-accessibility-settings'),
            label: strings.saveAccessibilitySettings,
            isLoading: _saving,
            onPressed: _saving ? null : () => _save(preferences),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            key: const Key('accessibility-simple-mode'),
            contentPadding: EdgeInsets.zero,
            title: Text(strings.minimalModeLabel),
            subtitle: Text(strings.minimalModeHelp),
            value: profilePreferences.minimalMode,
            onChanged: (value) => ref
                .read(profilePreferencesProvider.notifier)
                .updatePreferences(
                  profilePreferences.copyWith(minimalMode: value),
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(AccessibilityPreferences preferences) async {
    final strings = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      final user = ref.read(authProvider).asData?.value;
      if (user != null) {
        await ref
            .read(authProvider.notifier)
            .updateAccessibilityPreferences(preferences);
      }
      if (user == null) {
        final current =
            ref.read(profilePreferencesProvider).asData?.value ??
            UserPreferences.defaults;
        await ref
            .read(profilePreferencesProvider.notifier)
            .updatePreferences(
              current.copyWith(
                textScale: preferences.textScale,
                highContrast: preferences.highContrast,
                largeButtons: preferences.largeButtons,
                voiceEnabled:
                    preferences.announcementFrequency !=
                    AnnouncementFrequency.off,
                voiceFrequency: preferences.announcementFrequency.apiValue,
              ),
            );
      }
      _dirty = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.accessibilitySettingsSaved)),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.localizedMessage(strings))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
