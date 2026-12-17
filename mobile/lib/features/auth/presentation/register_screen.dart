import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/features/accessibility/presentation/accessibility_settings_screen.dart';
import 'package:mobile/features/auth/application/auth_provider.dart';
import 'package:mobile/shared/widgets/neu_app_bar.dart';
import 'package:mobile/shared/widgets/neu_button.dart';
import 'package:mobile/shared/widgets/neu_chip.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/neu_text_field.dart';
import 'package:mobile/shared/widgets/brand_logo.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'CUSTOMER';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) maybeShowAccessibilityOffer(context);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(authProvider.notifier)
          .register(
            email: _emailController.text,
            password: _passwordController.text,
            fullName: _nameController.text,
            role: _role,
            phone: _phoneController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.registrationSuccess),
        ),
      );
      context.go(loginPath);
    } on ApiException catch (error) {
      if (mounted) {
        final strings = AppLocalizations.of(context)!;
        _showError(
          error.kind == ApiFailureKind.conflict
              ? strings.accountAlreadyExists
              : error.localizedMessage(strings),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final tokens = QueuelessTokens.of(context);
    final letterPattern = RegExp(r'\p{L}', unicode: true);

    return Scaffold(
      appBar: NeuAppBar(
        onAccessibilityPressed: () => openAccessibilitySettings(context),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(NeuSpacing.s24),
              child: NeuSurface(
                padding: const EdgeInsets.all(NeuSpacing.s24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const BrandLogo(compact: true),
                      const SizedBox(height: NeuSpacing.s24),
                      Text(
                        strings.registerTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: NeuSpacing.s8),
                      Text(
                        strings.registerSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: tokens.muted),
                      ),
                      const SizedBox(height: NeuSpacing.s24),
                      NeuTextField(
                        labelText: strings.fullNameLabel,
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? strings.fullNameRequired
                            : null,
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        labelText: strings.emailLabel,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (email.isEmpty) return strings.emailRequired;
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(email)) {
                            return strings.emailInvalid;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        labelText: strings.phoneLabel,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: NeuSpacing.s16),
                      NeuTextField(
                        labelText: strings.passwordLabel,
                        controller: _passwordController,
                        obscureText: true,
                        autofillHints: const [AutofillHints.newPassword],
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
                      Text(
                        strings.chooseRole,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: tokens.muted),
                      ),
                      const SizedBox(height: NeuSpacing.s8),
                      Wrap(
                        spacing: NeuSpacing.s8,
                        runSpacing: NeuSpacing.s8,
                        children: [
                          NeuChip(
                            label: strings.customerRole,
                            selected: _role == 'CUSTOMER',
                            onSelected: (_) =>
                                setState(() => _role = 'CUSTOMER'),
                          ),
                          NeuChip(
                            label: strings.businessOwnerRole,
                            selected: _role == 'BUSINESS_OWNER',
                            onSelected: (_) =>
                                setState(() => _role = 'BUSINESS_OWNER'),
                          ),
                        ],
                      ),
                      const SizedBox(height: NeuSpacing.s24),
                      NeuButton(
                        label: strings.registerButton,
                        variant: NeuButtonVariant.primary,
                        isLoading: _isSubmitting,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: NeuSpacing.s12),
                      NeuButton(
                        label: strings.loginPrompt,
                        variant: NeuButtonVariant.secondary,
                        onPressed: () => context.go(loginPath),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
