import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'models/address_label_type.dart';
import 'models/saved_address.dart';
import 'models/selected_address.dart';
import 'models/structured_address.dart';
import 'screens/address_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_pin_screen.dart';
import 'theme/picker_theme.dart';

/// Shows the address picker as a full-screen page.
///
/// Returns a [SelectedAddress] if the user completes the flow, or `null` if
/// they dismiss the picker at any point.
///
/// ```dart
/// final result = await showAddressPicker(context);
/// if (result != null) {
///   print(result.address.displayName);
///   print(result.details?.apt);
/// }
/// ```
///
/// With no [initialLatLng] the flow opens on the home screen (search + saved
/// addresses). Pass [initialLatLng] to open the map-pin screen directly at that
/// coordinate (e.g. an edit-address flow); the search field then pushes the home
/// screen rather than exiting the picker.
///
/// Pass [initialLabelType] (and, for [AddressLabelType.other], the custom
/// [initialLabel]) to preselect the label chip on the detail screen, e.g. when
/// editing a saved address. A type missing from
/// [AddressPickerConfig.labelOptions] is ignored.
Future<SelectedAddress?> showAddressPicker(
  BuildContext context, {
  AddressPickerConfig? config,
  LatLng? initialLatLng,
  AddressLabelType? initialLabelType,
  String? initialLabel,
}) {
  final effectiveConfig = config ?? const AddressPickerConfig();

  return Navigator.of(context).push<SelectedAddress>(
    MaterialPageRoute(
      builder: (_) => _AddressPickerFlow(
        config: effectiveConfig,
        initialLatLng: initialLatLng,
        initialLabelType: initialLabelType,
        initialLabel: initialLabel,
      ),
    ),
  );
}

/// Internal widget that orchestrates the multi-screen picker flow.
class _AddressPickerFlow extends StatefulWidget {
  const _AddressPickerFlow({
    required this.config,
    this.initialLatLng,
    this.initialLabelType,
    this.initialLabel,
  });

  final AddressPickerConfig config;
  final LatLng? initialLatLng;
  final AddressLabelType? initialLabelType;
  final String? initialLabel;

  @override
  State<_AddressPickerFlow> createState() => _AddressPickerFlowState();
}

class _AddressPickerFlowState extends State<_AddressPickerFlow> {
  /// Guards against a double-tap on Save/Confirm firing [_returnResult] twice,
  /// which would `popUntil` past the host's own routes.
  bool _returning = false;

  void _onSearchResultSelected(StructuredAddress address) =>
      _pushMapPin(address: address);

  void _onUseCurrentLocation(LatLng latLng) => _pushMapPin(latLng: latLng);

  void _onAddNewAddress() => _pushMapPin();

  void _onSavedSelected(SavedAddress saved) =>
      _returnResult(SelectedAddress.fromSaved(saved));

  /// Pushes the map-pin screen. Its search field pops back to whatever is below
  /// (the home screen), never out of the picker.
  void _pushMapPin({StructuredAddress? address, LatLng? latLng}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MapPinScreen(
          config: widget.config,
          initialAddress: address,
          initialLatLng: latLng,
          onConfirm: _onMapConfirmed,
          onSearchTap: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  /// Pushes the home screen above a root map (the [initialLatLng] flow), so the
  /// search field still reaches search without exiting the picker.
  void _pushHome() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _buildHome()));
  }

  Widget _buildHome() {
    return HomeScreen(
      config: widget.config,
      onSearchResultSelected: _onSearchResultSelected,
      onUseCurrentLocation: _onUseCurrentLocation,
      onAddNewAddress: _onAddNewAddress,
      onSavedSelected: _onSavedSelected,
    );
  }

  void _onMapConfirmed(StructuredAddress address) {
    if (!widget.config.showDetailScreen) {
      _returnResult(SelectedAddress(address: address));
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailsScreen(
          config: widget.config,
          address: address,
          initialLabelType: widget.initialLabelType,
          initialLabel: widget.initialLabel,
          // "Change" pops back to the map-pin screen.
          onChange: () => Navigator.of(context).pop(),
          onSave: (result) => _returnResult(
            SelectedAddress(
              address: address,
              details: result.details,
              label: result.label,
              labelType: result.labelType,
              receiver: result.receiver,
            ),
          ),
        ),
      ),
    );
  }

  void _returnResult(SelectedAddress result) {
    if (_returning) return;
    _returning = true;
    final navigator = Navigator.of(context);
    final flowRoute = ModalRoute.of(context);

    // Pop the intermediate screens stacked above the flow, then pop the flow
    // route itself with the result so it reaches the `showAddressPicker` caller.
    navigator.popUntil((route) => route == flowRoute);
    navigator.pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final latLng = widget.initialLatLng;
    if (latLng != null) {
      return MapPinScreen(
        config: widget.config,
        initialAddress: null,
        initialLatLng: latLng,
        onConfirm: _onMapConfirmed,
        onSearchTap: _pushHome,
      );
    }
    return _buildHome();
  }
}
