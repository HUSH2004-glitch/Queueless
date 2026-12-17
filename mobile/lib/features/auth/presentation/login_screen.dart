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
import 'package:mobile/shared/widgets/neu_surface.dart';
import 'package:mobile/shared/widgets/neu_text_field.dart';
import 'package:mobile/shared/widgets/brand_logo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(authProvider.notifier)
          .login(_emailController.text, _passwordController.text);
    } on ApiException catch (error) {
      if (mounted) {
        _showError(error.localizedMessage(AppLocalizations.of(context)!));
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
                      const Center(child: BrandLogo(compact: true)),
                      const SizedBox(height: NeuSpacing.s24),
                      Text(
                        strings.loginTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: NeuSpacing.s8),
                      Text(
                        strings.loginSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: tokens.muted),
                      ),
                      const SizedBox(height: NeuSpacing.s24),
                      NeuTextField(
                        fieldKey: const Key('loginEmailField'),
                        labelText: strings.emailLabel,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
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
                        fieldKey: const Key('loginPasswordField'),
                        labelText: strings.passwordLabel,
                        controller: _passwordController,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        validator: (value) => value == null || value.isEmpty
                            ? strings.passwordRequired
                            : null,
                      ),
                      const SizedBox(height: NeuSpacing.s24),
                      NeuButton(
                        key: const Key('loginSubmitButton'),
                        label: strings.loginButton,
                        variant: NeuButtonVariant.primary,
                        isLoading: _isSubmitting,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: NeuSpacing.s12),
                      NeuButton(
                        label: strings.createAccountPrompt,
                        variant: NeuButtonVariant.secondary,
                        onPressed: () => context.go(registerPath),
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
