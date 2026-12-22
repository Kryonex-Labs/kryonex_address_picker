import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:latlong2/latlong.dart';

import '../models/address_picker_strings.dart';
import '../models/saved_address.dart';
import '../theme/picker_theme.dart';
import 'dashed_divider.dart';
import 'saved_address_row.dart';

IconData _trailingChevron(TextDirection d) => d == TextDirection.rtl
    ? FLucideIcons.chevronLeft
    : FLucideIcons.chevronRight;

/// The non-search home body: quick-action cards + the saved-addresses list.
class HomeBody extends StatelessWidget {
  const HomeBody({
    super.key,
    required this.config,
    required this.strings,
    required this.theme,
    required this.colors,
    required this.textDirection,
    required this.saved,
    required this.knownLocation,
    required this.locationLoading,
    required this.onCurrentLocationTap,
    required this.onAddNewAddress,
    required this.onSavedSelected,
    required this.onDeleted,
  });

  final AddressPickerConfig config;
  final AddressPickerStrings strings;
  final FThemeData theme;
  final FColors colors;
  final TextDirection textDirection;
  final List<SavedAddress> saved;
  final LatLng? knownLocation;
  final bool locationLoading;
  final VoidCallback onCurrentLocationTap;
  final VoidCallback onAddNewAddress;
  final ValueChanged<SavedAddress> onSavedSelected;

  /// Called with a [SavedAddress.id] after the host confirms its deletion.
  final ValueChanged<String> onDeleted;

  @override
  Widget build(BuildContext context) {
    final chevron = _trailingChevron(textDirection);
    final items = saved;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        _GroupCard(
          colors: colors,
          children: [
            _ActionTile(
              icon: FLucideIcons.locateFixed,
              label: strings.useCurrentLocation,
              theme: theme,
              colors: colors,
              emphasized: true,
              busy: locationLoading,
              onTap: onCurrentLocationTap,
            ),
            DashedDivider(color: colors.border.withValues(alpha: 0.6)),
            _ActionTile(
              icon: FLucideIcons.plus,
              label: strings.addNewAddress,
              theme: theme,
              colors: colors,
              emphasized: true,
              trailing: chevron,
              onTap: onAddNewAddress,
            ),
          ],
        ),
        if (config.onRequestFromFriend != null) ...[
          const SizedBox(height: 16),
          _GroupCard(
            colors: colors,
            children: [
              _ActionTile(
                icon:
                    config.requestFromFriendIcon ?? FLucideIcons.messageCircle,
                label: strings.requestFromFriend,
                theme: theme,
                colors: colors,
                trailing: chevron,
                onTap: config.onRequestFromFriend!,
              ),
            ],
          ),
        ],
        if (items.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text(
            strings.savedAddresses,
            style: theme.typography.body.md.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _GroupCard(
            colors: colors,
            padded: true,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  DashedDivider(color: colors.border.withValues(alpha: 0.6)),
                SavedAddressRow(
                  saved: items[i],
                  colors: colors,
                  theme: theme,
                  strings: strings,
                  currentLocation: knownLocation,
                  onTap: () => onSavedSelected(items[i]),
                  onShare: config.onShareAddress == null
                      ? null
                      : () => config.onShareAddress!(items[i]),
                  onEdit: config.onEditAddress == null
                      ? null
                      : () => config.onEditAddress!(items[i]),
                  onDelete: config.onDeleteAddress == null
                      ? null
                      : () => _delete(items[i]),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _delete(SavedAddress address) async {
    try {
      final confirmed = await config.onDeleteAddress!(address);
      if (confirmed) onDeleted(address.id);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AddressPicker] onDeleteAddress error: ${e.runtimeType}');
      }
    }
  }
}

/// A rounded, outlined card wrapping grouped tiles/rows.
class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.colors,
    required this.children,
    this.padded = false,
  });

  final FColors colors;
  final List<Widget> children;

  /// When `true`, adds horizontal padding (used for saved-address rows).
  final bool padded;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: padded ? 16 : 0),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border.withValues(alpha: 0.5)),
      ),
      child: Column(children: children),
    );
  }
}

/// A single tappable action row inside a [_GroupCard].
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.theme,
    required this.colors,
    required this.onTap,
    this.trailing,
    this.emphasized = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final FThemeData theme;
  final FColors colors;
  final VoidCallback onTap;
  final IconData? trailing;

  /// When `true`, renders in the primary colour (current location / add new).
  final bool emphasized;

  /// When `true`, shows a trailing spinner (e.g. while resolving location).
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final color = emphasized ? colors.primary : colors.foreground;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: theme.typography.body.sm.copyWith(
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (busy)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primary,
                  ),
                )
              else if (trailing != null)
                Icon(trailing, size: 20, color: colors.mutedForeground),
            ],
          ),
        ),
      ),
    );
  }
}
