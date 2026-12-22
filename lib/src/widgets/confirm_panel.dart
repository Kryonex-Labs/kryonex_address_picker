import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../models/address_picker_strings.dart';
import '../models/structured_address.dart';

/// Bottom panel on the map-pin screen: the resolved place name + locality and
/// the confirm button. [onConfirm] is `null` while the address is unresolved.
class ConfirmPanel extends StatelessWidget {
  const ConfirmPanel({
    super.key,
    required this.address,
    required this.isLoading,
    required this.strings,
    required this.theme,
    required this.colors,
    required this.confirmStyle,
    required this.accent,
    required this.onConfirm,
  });

  final StructuredAddress? address;
  final bool isLoading;
  final AddressPickerStrings strings;
  final FThemeData theme;
  final FColors colors;
  final ButtonStyle? confirmStyle;
  final Color accent;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(
          top: BorderSide(color: colors.border.withValues(alpha: 0.5)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              ),
            )
          else ...[
            Text(
              address?.primaryLine ?? strings.selectLocationPrompt,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.body.md.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (address != null && address!.secondaryLine.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                address!.secondaryLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style:
                  confirmStyle ??
                  FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: colors.primaryForeground,
                    disabledBackgroundColor: colors.muted,
                    disabledForegroundColor: colors.mutedForeground,
                    textStyle: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
              onPressed: onConfirm,
              child: Text(strings.confirmLocation),
            ),
          ),
        ],
      ),
    );
  }
}
