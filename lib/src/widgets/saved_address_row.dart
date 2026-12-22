import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:latlong2/latlong.dart';

import '../models/address_label_type.dart';
import '../models/address_picker_strings.dart';
import '../models/saved_address.dart';

/// Returns the icon representing a saved-address [AddressLabelType].
IconData iconForLabelType(AddressLabelType type) => switch (type) {
  AddressLabelType.home => FLucideIcons.house,
  AddressLabelType.work => FLucideIcons.briefcase,
  AddressLabelType.other || AddressLabelType.custom => FLucideIcons.mapPin,
};

enum _RowMenuAction { edit, delete }

/// A single saved-address row: label-type icon, label + optional distance,
/// a 2-line ellipsized address, an optional share button and an optional
/// overflow menu (Edit / Delete).
class SavedAddressRow extends StatelessWidget {
  const SavedAddressRow({
    super.key,
    required this.saved,
    required this.colors,
    required this.theme,
    required this.strings,
    required this.onTap,
    this.currentLocation,
    this.onShare,
    this.onEdit,
    this.onDelete,
  });

  final SavedAddress saved;
  final FColors colors;
  final FThemeData theme;
  final AddressPickerStrings strings;

  /// Called when the row body is tapped.
  final VoidCallback onTap;

  /// The user's current location, used to show distance. `null` hides it.
  final LatLng? currentLocation;

  final VoidCallback? onShare;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String? get _distanceLabel {
    final current = currentLocation;
    if (current == null) return null;
    final meters = const Distance().as(
      LengthUnit.Meter,
      current,
      saved.address.latLng,
    );
    return strings.distance(meters / 1000);
  }

  @override
  Widget build(BuildContext context) {
    final showMenu = onEdit != null || onDelete != null;
    final distanceLabel = _distanceLabel;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 2),
                child: Icon(
                  iconForLabelType(saved.type),
                  size: 22,
                  color: colors.foreground,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                // Merge label + distance + address into a single button node so
                // the row reads as one tappable item, not three fragments.
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              saved.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.body.sm.copyWith(
                                color: colors.foreground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (distanceLabel != null)
                            Text(
                              '  •  $distanceLabel',
                              // Drop the decorative bullet from the a11y reading.
                              semanticsLabel: distanceLabel,
                              style: theme.typography.body.xs.copyWith(
                                color: colors.mutedForeground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        saved.address.displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.xs.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (onShare != null)
                IconButton(
                  icon: Icon(
                    FLucideIcons.share,
                    size: 20,
                    color: colors.foreground,
                  ),
                  tooltip: strings.shareAddress,
                  onPressed: onShare,
                ),
              if (showMenu)
                PopupMenuButton<_RowMenuAction>(
                  icon: Icon(
                    FLucideIcons.ellipsisVertical,
                    size: 20,
                    color: colors.foreground,
                  ),
                  tooltip: strings.moreOptions,
                  onSelected: (action) {
                    switch (action) {
                      case _RowMenuAction.edit:
                        onEdit?.call();
                      case _RowMenuAction.delete:
                        onDelete?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      PopupMenuItem(
                        value: _RowMenuAction.edit,
                        child: Text(
                          strings.edit,
                          style: theme.typography.body.sm.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                      ),
                    if (onDelete != null)
                      PopupMenuItem(
                        value: _RowMenuAction.delete,
                        child: Text(
                          strings.delete,
                          style: theme.typography.body.sm.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
