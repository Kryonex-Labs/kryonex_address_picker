import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../models/address_label_type.dart';
import '../models/address_picker_strings.dart';
import 'saved_address_row.dart' show iconForLabelType;

/// Single-select chip row for the "Add address label" section. Chip text comes
/// from [AddressPickerStrings.labelName]; the icon from [iconForLabelType].
class LabelChips extends StatelessWidget {
  const LabelChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.colors,
    required this.theme,
    required this.strings,
  });

  final List<AddressLabelType> options;
  final AddressLabelType? selected;
  final ValueChanged<AddressLabelType> onSelected;
  final FColors colors;
  final FThemeData theme;
  final AddressPickerStrings strings;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final type in options)
          _Chip(
            label: strings.labelName(type),
            icon: iconForLabelType(type),
            isSelected: type == selected,
            colors: colors,
            theme: theme,
            onTap: () => onSelected(type),
          ),
      ],
    );
  }
}

/// Free-text field for naming an "Other" address label. Shown directly under
/// the chip row when [AddressLabelType.other] is selected. Styled like the
/// detail fields (typography sm); limited to 30 characters with the counter
/// suppressed to avoid clutter.
class CustomLabelField extends StatelessWidget {
  const CustomLabelField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.strings,
    required this.theme,
    required this.colors,
    required this.onSubmitted,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final AddressPickerStrings strings;
  final FThemeData theme;
  final FColors colors;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: fieldKey,
      padding: const EdgeInsets.only(top: 12),
      child: FTextField(
        control: FTextFieldControl.managed(controller: controller),
        label: Text(strings.customLabelTitle),
        hint: strings.customLabelHint,
        maxLength: 30,
        counterBuilder: (_, _, _, _) => null,
        textInputAction: TextInputAction.done,
        onSubmit: (_) => onSubmitted(),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.colors,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final FColors colors;
  final FThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? colors.primary : colors.foreground;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Semantics(
          button: true,
          selected: isSelected,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.primary.withValues(alpha: 0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? colors.primary
                    : colors.border.withValues(alpha: 0.6),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.typography.body.sm.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
