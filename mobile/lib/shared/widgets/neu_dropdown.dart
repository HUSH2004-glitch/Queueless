import 'package:flutter/material.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Inset dropdown field using the application's shared text and surface tokens.
class NeuDropdown<T> extends StatelessWidget {
  const NeuDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
    super.key,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: NeuSpacing.s8),
        NeuSurface(
          variant: NeuSurfaceVariant.inset,
          borderRadius: NeuRadii.button,
          padding: const EdgeInsets.symmetric(horizontal: NeuSpacing.s12),
          child: DropdownButtonFormField<T>(
            initialValue: value,
            items: items,
            onChanged: onChanged,
            validator: validator,
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            dropdownColor: tokens.surfaceRaised,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}
