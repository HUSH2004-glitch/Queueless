import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/language_provider.dart';
import 'package:mobile/core/l10n/numerals.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/features/accessibility/application/accessibility_provider.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/features/auth/data/user_profile.dart';
import 'package:mobile/features/profile/application/profile_preferences_provider.dart';
import 'package:mobile/features/profile/data/profile_repository.dart';
import 'package:mobile/features/profile/data/user_preferences.dart';
import 'package:mobile/shared/widgets/error_state.dart';
import 'package:mobile/shared/widgets/language_chip.dart';
import 'package:mobile/shared/widgets/loading_state.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_chip.dart';
import 'package:mobile/shared/widgets/neu_pill.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/neu_text_field.dart';
import 'package:mobile/shared/widgets/status_dot.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  String? _seededUserId;
  bool _savingProfile = false;
  bool _changingPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _seedFields(UserProfile user) {
    if (_seededUserId == user.id) return;
    _seededUserId = user.id;
    _nameController.text = user.fullName;
    _phoneController.text = user.phone ?? '';
  }

  Future<void> _saveProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    final strings = AppLocalizations.of(context)!;
    setState(() => _savingProfile = true);
    try {
      final updated = await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            fullName: _nameController.text,
            phone: _phoneController.text,
          );
      ref.read(authProvider.notifier).replaceUser(updated);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.profileSaved)));
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.localizedMessage(strings))),
        );
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    final strings = AppLocalizations.of(context)!;
    setState(() => _changingPassword = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .changePassword(
            currentPassword: _currentPasswordController.text,
            newPassword: _newPasswordController.text,
          );
      _currentPasswordController.clear();
      _newPasswordController.clear();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.passwordChangedSuccess)));
      }
    } on ApiException catch (error) {
      if (mounted) {
        final msg = error.kind == ApiFailureKind.validation
            ? strings.wrongCurrentPassword
            : error.localizedMessage(strings);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _changingPassword = false);
    }
  }

  Future<void> _confirmSignOut() async {
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.signOutConfirmTitle),
        content: Text(strings.signOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.logout),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(authProvider.notifier).logout();
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.logoutFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    final locale = Localizations.localeOf(context);
    final authAsync = ref.watch(authProvider);
    final prefsAsync = ref.watch(profilePreferencesProvider);
    final saveStatus = ref.watch(preferencesSaveStatusProvider);
    final letterPattern = RegExp(r'\p{L}', unicode: true);

    return Scaffold(
      appBar: NeuAppBar(
        onAccessibilityPressed: () => openAccessibilitySettings(context),
      ),
      body: authAsync.when(
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(
          message: error is ApiException
              ? error.localizedMessage(strings)
              : strings.serverError,
          onRetry: () => ref.invalidate(authProvider),
        ),
        data: (user) {
          if (user != null) _seedFields(user);
          final prefs = prefsAsync.asData?.value ?? UserPreferences.defaults;
          final initials = _initials(user?.fullName ?? 'Q');

          return ListView(
            padding: const EdgeInsets.all(NeuSpacing.s16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.profileTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  _SaveStatusPill(status: saveStatus),
                ],
              ),
              const SizedBox(height: NeuSpacing.s16),
              // Header avatar + name + read-only email
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s20),
                child: Row(
                  children: [
                    NeuSurface(
                      variant: NeuSurfaceVariant.inset,
                      borderRadius: NeuRadii.pill,
                      width: 56,
                      height: 56,
                      child: Center(
                        child: Text(
                          initials,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: tokens.accent),
                        ),
                      ),
                    ),
                    const SizedBox(width: NeuSpacing.s16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? '',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: NeuSpacing.s4),
                          Text(
                            user?.email ?? '',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NeuSpacing.s16),
              NeuButton(
                key: const Key('openHelpAndReportsButton'),
                label: strings.helpAndReports,
                icon: Icons.support_agent_rounded,
                variant: NeuButtonVariant.secondary,
                onPressed: () => context.push(reportsPath),
              ),
              const SizedBox(height: NeuSpacing.s16),
              // Editable full name + phone + read-only email + language
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s20),
                child: Form(
                  key: _profileFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.accountSection,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        fieldKey: const Key('profileFullNameField'),
                        labelText: strings.fullNameLabel,
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) return strings.fullNameRequired;
                          if (trimmed.length < 2) {
                            return strings.fullNameTooShort;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        fieldKey: const Key('profilePhoneField'),
                        labelText: strings.phoneFieldLabel,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          if (trimmed.length < 7 || trimmed.length > 32) {
                            return strings.phoneInvalid;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        labelText: strings.profileEmail,
                        controller: TextEditingController(
                          text: user?.email ?? '',
                        ),
                        readOnly: true,
                        enabled: false,
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.profileLanguage,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          LanguageChip(
                            currentLanguageCode: locale.languageCode,
                            onPressed: () {
                              final next = locale.languageCode == 'ur'
                                  ? const Locale('en')
                                  : const Locale('ur');
                              ref
                                  .read(languageProvider.notifier)
                                  .setLocale(next, updateProfile: user != null);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: NeuSpacing.s20),
                      NeuButton(
                        key: const Key('saveProfileButton'),
                        label: strings.saveProfile,
                        isLoading: _savingProfile,
                        onPressed: _saveProfile,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: NeuSpacing.s16),
              // Appearance & Minimal Mode
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.appearanceSection,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: NeuSpacing.s12),
                    Text(
                      strings.themeLabel,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: NeuSpacing.s8),
                    Wrap(
                      spacing: NeuSpacing.s8,
                      runSpacing: NeuSpacing.s8,
                      children: [
                        for (final entry in [
                          ('light', strings.themeModeLight),
                          ('dark', strings.themeModeDark),
                          ('system', strings.themeModeSystem),
                        ])
                          NeuChip(
                            key: Key('theme-chip-${entry.$1}'),
                            label: entry.$2,
                            selected: prefs.theme == entry.$1,
                            onSelected: (_) => ref
                                .read(profilePreferencesProvider.notifier)
                                .updatePreferences(
                                  prefs.copyWith(theme: entry.$1),
                                ),
                          ),
                      ],
                    ),
                    const SizedBox(height: NeuSpacing.s16),
                    SwitchListTile.adaptive(
                      key: const Key('minimalModeSwitch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.minimalModeLabel),
                      subtitle: Text(strings.minimalModeHelp),
                      value: prefs.minimalMode,
                      onChanged: (value) => ref
                          .read(profilePreferencesProvider.notifier)
                          .updatePreferences(
                            prefs.copyWith(minimalMode: value),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NeuSpacing.s16),
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.remindersTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: NeuSpacing.s4),
                    Text(strings.remindersExplanation),
                    SwitchListTile.adaptive(
                      key: const Key('remindersEnabledSwitch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.remindersEnabledLabel),
                      value: prefs.remindersEnabled,
                      onChanged: (value) => ref
                          .read(profilePreferencesProvider.notifier)
                          .updatePreferences(
                            prefs.copyWith(remindersEnabled: value),
                          ),
                    ),
                    Wrap(
                      spacing: NeuSpacing.s8,
                      runSpacing: NeuSpacing.s8,
                      children: [
                        for (final minutes in const [
                          5,
                          10,
                          15,
                          30,
                          45,
                          60,
                          90,
                          120,
                        ])
                          NeuChip(
                            key: Key('reminder-minutes-$minutes'),
                            label: strings.reminderMinutes(minutes),
                            selected: prefs.reminderMinutes.contains(minutes),
                            onSelected: prefs.remindersEnabled
                                ? (_) {
                                    final next = [...prefs.reminderMinutes];
                                    next.contains(minutes)
                                        ? next.remove(minutes)
                                        : next.add(minutes);
                                    if (next.isNotEmpty)
                                      ref
                                          .read(
                                            profilePreferencesProvider.notifier,
                                          )
                                          .updatePreferences(
                                            prefs.copyWith(
                                              reminderMinutes: next,
                                            ),
                                          );
                                  }
                                : null,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NeuSpacing.s16),
              // Accessibility & Voice
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.accessibilitySection,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: NeuSpacing.s12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(strings.textScaleLabel),
                        NeuPill(
                          label: formatLocaleDigits(
                            strings.textScaleValue(
                              (prefs.textScale * 100).round(),
                            ),
                            locale: locale,
                            useUrduNumerals: prefs.urduNumerals,
                          ),
                          mono: true,
                        ),
                      ],
                    ),
                    Slider(
                      key: const Key('profileTextScaleSlider'),
                      min: 1.0,
                      max: 2.0,
                      divisions: 4,
                      value: prefs.textScale.clamp(1.0, 2.0),
                      label: '${(prefs.textScale * 100).round()}%',
                      onChanged: (value) => ref
                          .read(profilePreferencesProvider.notifier)
                          .updatePreferences(prefs.copyWith(textScale: value)),
                    ),
                    NeuSurface(
                      variant: NeuSurfaceVariant.inset,
                      padding: const EdgeInsets.all(NeuSpacing.s12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.livePreviewTitle,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: NeuSpacing.s4),
                          Text(
                            strings.livePreviewBody,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: NeuSpacing.s12),
                    SwitchListTile.adaptive(
                      key: const Key('highContrastSwitch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.highContrastLabel),
                      subtitle: Text(strings.highContrastHelp),
                      value: prefs.highContrast,
                      onChanged: (value) => ref
                          .read(profilePreferencesProvider.notifier)
                          .updatePreferences(
                            prefs.copyWith(highContrast: value),
                          ),
                    ),
                    SwitchListTile.adaptive(
                      key: const Key('largeButtonsSwitch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.largeButtonsLabel),
                      subtitle: Text(strings.largeButtonsHelp),
                      value: prefs.largeButtons,
                      onChanged: (value) => ref
                          .read(profilePreferencesProvider.notifier)
                          .updatePreferences(
                            prefs.copyWith(largeButtons: value),
                          ),
                    ),
                    SwitchListTile.adaptive(
                      key: const Key('reduceMotionSwitch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.reduceMotionLabel),
                      subtitle: Text(strings.reduceMotionHelp),
                      value: prefs.reduceMotion,
                      onChanged: (value) => ref
                          .read(profilePreferencesProvider.notifier)
                          .updatePreferences(
                            prefs.copyWith(reduceMotion: value),
                          ),
                    ),
                    SwitchListTile.adaptive(
                      key: const Key('urduNumeralsSwitch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.urduNumeralsLabel),
                      subtitle: Text(strings.urduNumeralsHelp),
                      value: prefs.urduNumerals,
                      onChanged: (value) => ref
                          .read(profilePreferencesProvider.notifier)
                          .setUrduNumerals(value),
                    ),
                    SwitchListTile.adaptive(
                      key: const Key('voiceEnabledSwitch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.voiceEnabledLabel),
                      value: prefs.voiceEnabled,
                      onChanged: (value) {
                        if (!value) {
                          ref.read(turnAnnouncementServiceProvider).stop();
                        }
                        ref
                            .read(profilePreferencesProvider.notifier)
                            .updatePreferences(
                              prefs.copyWith(
                                voiceEnabled: value,
                                voiceFrequency:
                                    value && prefs.voiceFrequency == 'off'
                                    ? 'once'
                                    : prefs.voiceFrequency,
                              ),
                            );
                      },
                    ),
                    const SizedBox(height: NeuSpacing.s8),
                    Text(
                      strings.voiceFrequencyLabel,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: NeuSpacing.s8),
                    Wrap(
                      spacing: NeuSpacing.s8,
                      runSpacing: NeuSpacing.s8,
                      children: [
                        for (final entry in [
                          ('off', strings.announcementsOff),
                          ('once', strings.announceOnceWhenCalled),
                          ('every_change', strings.voiceEveryChange),
                        ])
                          NeuChip(
                            label: entry.$2,
                            selected: prefs.voiceFrequency == entry.$1,
                            onSelected: (_) {
                              if (entry.$1 == 'off') {
                                ref
                                    .read(turnAnnouncementServiceProvider)
                                    .stop();
                              }
                              ref
                                  .read(profilePreferencesProvider.notifier)
                                  .updatePreferences(
                                    prefs.copyWith(
                                      voiceFrequency: entry.$1,
                                      voiceEnabled: entry.$1 != 'off',
                                    ),
                                  );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NeuSpacing.s16),
              // Change password
              NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s20),
                child: Form(
                  key: _passwordFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.changePasswordTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        fieldKey: const Key('currentPasswordField'),
                        labelText: strings.currentPasswordLabel,
                        controller: _currentPasswordController,
                        obscureText: true,
                        validator: (value) => value == null || value.isEmpty
                            ? strings.passwordRequired
                            : null,
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        fieldKey: const Key('newPasswordField'),
                        labelText: strings.newPasswordLabel,
                        controller: _newPasswordController,
                        obscureText: true,
                        validator: (value) {
                          final password = value ?? '';
                          if (password.length < 8) {
                            return strings.passwordTooShort;
                          }
                          if (!letterPattern.hasMatch(password) ||
                              !RegExp(r'\d').hasMatch(password)) {
                            return strings.passwordRequiresLetterAndNumber;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: NeuSpacing.s20),
                      NeuButton(
                        key: const Key('changePasswordButton'),
                        label: strings.changePasswordButton,
                        variant: NeuButtonVariant.secondary,
                        isLoading: _changingPassword,
                        onPressed: _changePassword,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: NeuSpacing.s24),
              NeuButton(
                key: const Key('signOutButton'),
                label: strings.logout,
                variant: NeuButtonVariant.danger,
                onPressed: _confirmSignOut,
              ),
              const SizedBox(height: NeuSpacing.s16),
            ],
          );
        },
      ),
    );
  }
}

class _SaveStatusPill extends StatelessWidget {
  const _SaveStatusPill({required this.status});

  final SaveFeedbackStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    return switch (status) {
      SaveFeedbackStatus.idle => const SizedBox.shrink(),
      SaveFeedbackStatus.saving => NeuPill(
        label: strings.savingLabel,
        leading: const StatusDot(tone: StatusDotTone.warning, size: 8),
      ),
      SaveFeedbackStatus.saved => NeuPill(
        label: strings.preferencesSaved,
        textColor: tokens.success,
        leading: const StatusDot(tone: StatusDotTone.success, size: 8),
      ),
      SaveFeedbackStatus.error => NeuPill(
        label: strings.preferencesSaveFailed,
        textColor: tokens.danger,
        leading: const StatusDot(tone: StatusDotTone.danger, size: 8),
      ),
    };
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return 'Q';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first)
      .toUpperCase();
}
