import 'package:flutter/material.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Recessed neumorphic text form field with optional label, validation,
/// obscure toggle, and read-only support.
class NeuTextField extends StatelessWidget {
  const NeuTextField({
    required this.labelText,
    this.controller,
    this.hintText,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.onFieldSubmitted,
    this.onChanged,
    this.minLines,
    this.maxLines = 1,
    this.fieldKey,
    super.key,
  });

  final String labelText;
  final TextEditingController? controller;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final int? minLines;
  final int? maxLines;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          labelText,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: tokens.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: NeuSpacing.s8),
        NeuSurface(
          variant: NeuSurfaceVariant.inset,
          borderRadius: NeuRadii.button,
          padding: const EdgeInsets.symmetric(
            horizontal: NeuSpacing.s16,
            vertical: NeuSpacing.s4,
          ),
          child: TextFormField(
            key: fieldKey,
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            obscureText: obscureText,
            readOnly: readOnly,
            enabled: enabled,
            onFieldSubmitted: onFieldSubmitted,
            onChanged: onChanged,
            minLines: minLines,
            maxLines: maxLines,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: enabled && !readOnly ? tokens.text : tokens.muted,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: tokens.muted),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, size: 20, color: tokens.muted)
                  : null,
              suffixIcon: suffixIcon,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: NeuSpacing.s12,
              ),
              errorStyle: TextStyle(
                color: tokens.danger,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
