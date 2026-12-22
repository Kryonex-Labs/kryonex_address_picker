import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../models/address_field_spec.dart';

/// A single configurable detail field: label, input, optional quick-fill
/// chips, and an inline error message.
class DetailField extends StatelessWidget {
  const DetailField({
    super.key,
    required this.spec,
    required this.controller,
    required this.error,
    required this.colors,
    required this.theme,
    required this.label,
    required this.hint,
    required this.onSubmitted,
  });

  final AddressFieldSpec spec;
  final TextEditingController controller;
  final String? error;
  final FColors colors;
  final FThemeData theme;
  final String label;
  final String? hint;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: controller),
            label: Row(
              children: [
                if (spec.icon != null) ...[
                  Icon(spec.icon, size: 16, color: colors.mutedForeground),
                  const SizedBox(width: 6),
                ],
                Text(label),
              ],
            ),
            hint: hint,
            maxLines: spec.maxLines,
            maxLength: spec.maxLength,
            keyboardType: spec.keyboardType,
            textInputAction: spec.textInputAction,
            error: error != null ? Text(error!) : null,
            onSubmit: (_) => onSubmitted(),
          ),
          if (spec.quickFills != null && spec.quickFills!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final value in spec.quickFills!)
                    _QuickFillChip(
                      label: value,
                      colors: colors,
                      theme: theme,
                      onTap: () => controller.text = value,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Tappable suggestion chip that fills its field with a preset value.
class _QuickFillChip extends StatelessWidget {
  const _QuickFillChip({
    required this.label,
    required this.colors,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final FColors colors;
  final FThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: colors.muted.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colors.border.withValues(alpha: 0.5)),
          ),
          child: Text(
            label,
            style: theme.typography.body.xs.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
