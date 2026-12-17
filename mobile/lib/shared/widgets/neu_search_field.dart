import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/neumorphism.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:mobile/shared/widgets/neu_surface.dart';

/// Recessed neumorphic search input with leading search icon and optional
/// clear button.
class NeuSearchField extends StatefulWidget {
  const NeuSearchField({
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.enabled = true,
    this.semanticsLabel,
    super.key,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onCleared;
  final bool enabled;
  final String? semanticsLabel;

  @override
  State<NeuSearchField> createState() => _NeuSearchFieldState();
}

class _NeuSearchFieldState extends State<NeuSearchField> {
  late final TextEditingController _ownController;
  TextEditingController get _effectiveController =>
      widget.controller ?? _ownController;

  @override
  void initState() {
    super.initState();
    _ownController = TextEditingController();
    _effectiveController.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant NeuSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController).removeListener(_onTextChanged);
      _effectiveController.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_onTextChanged);
    _ownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = QueuelessTokens.of(context);
    final clearTooltip =
        AppLocalizations.of(context)?.clearSearch ?? 'Clear search';
    final hasText = _effectiveController.text.isNotEmpty;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticsLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.minTouchTarget),
        child: NeuSurface(
          variant: NeuSurfaceVariant.inset,
          borderRadius: NeuRadii.button,
          padding: const EdgeInsetsDirectional.only(
            start: NeuSpacing.s16,
            end: NeuSpacing.s4,
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 20,
                color: widget.enabled
                    ? tokens.muted
                    : tokens.muted.withValues(alpha: 0.6),
              ),
              const SizedBox(width: NeuSpacing.s12),
              Expanded(
                child: TextField(
                  controller: _effectiveController,
                  enabled: widget.enabled,
                  readOnly: !widget.enabled,
                  onChanged: widget.enabled ? widget.onChanged : null,
                  onSubmitted: widget.enabled ? widget.onSubmitted : null,
                  textInputAction: TextInputAction.search,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: widget.enabled ? tokens.text : tokens.muted,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: tokens.muted),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: NeuSpacing.s12,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              if (hasText && widget.enabled)
                IconButton(
                  tooltip: clearTooltip,
                  constraints: BoxConstraints(
                    minWidth: tokens.minTouchTarget,
                    minHeight: tokens.minTouchTarget,
                  ),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: tokens.muted,
                  ),
                  onPressed: () {
                    _effectiveController.clear();
                    widget.onChanged?.call('');
                    widget.onCleared?.call();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
