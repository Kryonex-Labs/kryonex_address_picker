import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:latlong2/latlong.dart';

import '../models/address_picker_strings.dart';
import '../models/structured_address.dart';
import '../theme/picker_theme.dart';
import 'map_pin.dart';
import 'map_view.dart';

/// Rounded, non-interactive map preview with a centred pin, used at the top of
/// the detail screen.
class DetailMapPreview extends StatelessWidget {
  const DetailMapPreview({
    super.key,
    required this.config,
    required this.center,
    required this.useDarkTiles,
    required this.pinColor,
    required this.theme,
  });

  final AddressPickerConfig config;
  final LatLng center;
  final bool useDarkTiles;
  final Color pinColor;
  final FThemeData theme;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 200,
        child: Stack(
          children: [
            Positioned.fill(
              child: MapView(
                config: config,
                center: center,
                useDarkTiles: useDarkTiles,
                theme: theme,
                interactive: false,
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child:
                      config.pinBuilder?.call(context) ??
                      MapPin(
                        color: pinColor,
                        semanticLabel: config.strings.pinSemanticLabel,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Address summary: pin icon, primary / secondary line, outlined "Change".
class AddressSummaryRow extends StatelessWidget {
  const AddressSummaryRow({
    super.key,
    required this.address,
    required this.colors,
    required this.theme,
    required this.changeLabel,
    required this.onChange,
  });

  final StructuredAddress address;
  final FColors colors;
  final FThemeData theme;
  final String changeLabel;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.location_on_outlined, size: 22, color: colors.foreground),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                address.primaryLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.md.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (address.secondaryLine.isNotEmpty)
                Text(
                  address.secondaryLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.xs.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.primary,
            textStyle: theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(color: colors.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: onChange,
          child: Text(changeLabel),
        ),
      ],
    );
  }
}

/// Bold section header used between detail-screen sections.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, this.theme, this.colors, {super.key});

  final String text;
  final FThemeData theme;
  final FColors colors;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: theme.typography.body.md.copyWith(
        color: colors.foreground,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Receiver name + phone fields. The contacts affordance on the name field is
/// shown only when [onPickContact] is non-null; the phone field shows the
/// configured [dialCode] as a prefix.
class ReceiverFields extends StatelessWidget {
  const ReceiverFields({
    super.key,
    required this.name,
    required this.phone,
    required this.strings,
    required this.dialCode,
    required this.onPickContact,
    required this.theme,
    required this.colors,
  });

  final TextEditingController name;
  final TextEditingController phone;
  final AddressPickerStrings strings;
  final String dialCode;
  final VoidCallback? onPickContact;
  final FThemeData theme;
  final FColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FTextField(
          control: FTextFieldControl.managed(controller: name),
          hint: strings.receiverNameLabel,
          textInputAction: TextInputAction.next,
          suffixBuilder: onPickContact == null
              ? null
              : (context, style, variants) => Semantics(
                  button: true,
                  label: strings.pickContact,
                  child: IconButton(
                    icon: const Icon(FLucideIcons.contact, size: 20),
                    onPressed: onPickContact,
                  ),
                ),
        ),
        const SizedBox(height: 12),
        FTextField(
          control: FTextFieldControl.managed(controller: phone),
          hint: strings.receiverPhoneLabel,
          keyboardType: TextInputType.phone,
          prefixBuilder: (context, style, variants) => Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
            child: Text(
              dialCode,
              style: theme.typography.body.sm.copyWith(
                color: colors.foreground,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sticky bottom save button. [onSave] is `null` while required fields are
/// invalid, which disables the button.
class SaveBar extends StatelessWidget {
  const SaveBar({
    super.key,
    required this.label,
    required this.theme,
    required this.colors,
    required this.accent,
    required this.onSave,
  });

  final String label;
  final FThemeData theme;
  final FColors colors;
  final Color accent;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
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
          onPressed: onSave,
          child: Text(label),
        ),
      ),
    );
  }
}
