import 'address_label_type.dart';

/// All user-visible copy used by the address picker, in one place.
///
/// Every string the picker can render — screen titles, button labels, hints,
/// menu items, semantic labels, tooltips, snackbars and errors — is a field
/// here. Hosts localize the picker by passing a translated instance to
/// [AddressPickerConfig.strings]; there is no `intl` / ARB dependency.
///
/// Interpolated copy (e.g. a formatted distance) is exposed as a function so
/// the default constructor can stay `const`. The defaults are English.
///
/// ```dart
/// AddressPickerConfig(
///   strings: AddressPickerStrings(
///     homeTitle: 'Seleccionar ubicación',
///     confirmLocation: 'Confirmar ubicación',
///     distance: (km) => km < 1
///         ? '${(km * 1000).round()} m'
///         : '${km.toStringAsFixed(1)} km',
///   ),
/// );
/// ```
class AddressPickerStrings {
  const AddressPickerStrings({
    // Home screen.
    this.homeTitle = 'Select location',
    this.searchHint = 'Search address',
    this.useCurrentLocation = 'Use my current location',
    this.addNewAddress = 'Add new address',
    this.requestFromFriend = 'Request address from friend',
    this.savedAddresses = 'Saved addresses',
    // Map-pin screen.
    this.mapTitle = 'Select your location',
    this.mapSearchHint = 'Search for apartment, street name…',
    this.pinTooltipTitle = 'Deliver to this location',
    this.pinTooltipSubtitle = 'Move the map to set the exact spot',
    this.confirmLocation = 'Confirm location',
    this.selectLocationPrompt = 'Move the map to select a location',
    // Detail screen.
    this.detailsTitle = 'Add Address Details',
    this.detailSheetSubtitle,
    this.saveAddress = 'Save address',
    this.editLocationTooltip = 'Edit location',
    this.changeLocation = 'Change',
    this.addAddressSectionTitle = 'Add address',
    this.labelSectionTitle = 'Add address label',
    this.customLabelTitle = 'Label name',
    this.customLabelHint = "e.g. Mom's place, Gym",
    this.receiverSectionTitle = 'Add receiver details',
    this.receiverNameLabel = "Receiver's Name",
    this.receiverPhoneLabel = "Receiver's Phone Number",
    this.pickContact = 'Pick a contact',
    // Default field labels (resolved when an AddressFieldSpec has a null label).
    this.houseFloorLabel = 'House No. & Floor',
    this.buildingBlockLabel = 'Building & Block No. (Optional)',
    this.landmarkAreaLabel = 'Landmark & Area Name (Optional)',
    // Per-row menu + actions.
    this.edit = 'Edit',
    this.delete = 'Delete',
    // Semantic labels + tooltips.
    this.back = 'Back',
    this.shareAddress = 'Share address',
    this.moreOptions = 'More options',
    this.locateMe = 'Use my current location',
    this.clearSearch = 'Clear search',
    this.pinSemanticLabel = 'Selected location pin',
    // Errors + empty states.
    this.resolveAddressError =
        'Could not resolve the address. Please try again.',
    this.searchError = 'Search failed. Please try again.',
    this.reverseGeocodeError =
        'Could not resolve the address at this location.',
    this.locationServiceDisabled =
        'Location services are disabled. Please enable them in Settings.',
    this.locationPermissionDenied = 'Location permission denied.',
    this.locationPermissionDeniedForever =
        'Location permission permanently denied. Please enable it in Settings.',
    this.locationUnavailable = 'Failed to get current location.',
    this.noResults = 'No results found',
    // Interpolated / enum-keyed copy (top-level fns keep the ctor const).
    this.distance = _defaultDistance,
    this.labelName = _defaultLabelName,
    this.fieldRequired = _defaultFieldRequired,
  });

  // ─── Home ──────────────────────────────────────────────────────────────────
  final String homeTitle;
  final String searchHint;
  final String useCurrentLocation;
  final String addNewAddress;
  final String requestFromFriend;
  final String savedAddresses;

  // ─── Map pin ───────────────────────────────────────────────────────────────
  final String mapTitle;
  final String mapSearchHint;
  final String pinTooltipTitle;
  final String pinTooltipSubtitle;
  final String confirmLocation;
  final String selectLocationPrompt;

  // ─── Detail screen ─────────────────────────────────────────────────────────
  final String detailsTitle;
  final String? detailSheetSubtitle;
  final String saveAddress;
  final String editLocationTooltip;

  /// Label for the outlined "Change" button on the address summary row.
  final String changeLocation;

  /// Section header above the address detail fields ("Add address").
  final String addAddressSectionTitle;
  final String labelSectionTitle;

  /// Label for the free-text field shown when the "Other" label chip is picked.
  final String customLabelTitle;

  /// Hint for the custom-label field (e.g. "e.g. Mom's place, Gym").
  final String customLabelHint;

  final String receiverSectionTitle;
  final String receiverNameLabel;
  final String receiverPhoneLabel;

  /// Semantic label for the "pick a contact" affordance on the receiver field.
  final String pickContact;

  // ─── Default field labels ──────────────────────────────────────────────────
  final String houseFloorLabel;
  final String buildingBlockLabel;
  final String landmarkAreaLabel;

  // ─── Menu + actions ────────────────────────────────────────────────────────
  final String edit;
  final String delete;

  // ─── Semantic labels + tooltips ────────────────────────────────────────────
  final String back;
  final String shareAddress;
  final String moreOptions;
  final String locateMe;
  final String clearSearch;

  /// Semantic label for the map's centre location pin.
  final String pinSemanticLabel;

  // ─── Errors + empty states ─────────────────────────────────────────────────
  final String resolveAddressError;
  final String searchError;
  final String reverseGeocodeError;

  /// Shown when device location services are turned off.
  final String locationServiceDisabled;

  /// Shown when the user denies the location permission prompt.
  final String locationPermissionDenied;

  /// Shown when location permission is permanently denied.
  final String locationPermissionDeniedForever;

  /// Shown for any other current-location failure.
  final String locationUnavailable;

  final String noResults;

  // ─── Interpolated / enum-keyed ─────────────────────────────────────────────

  /// Formats a distance in kilometres for the saved-address rows.
  /// Default renders `1.4 km`, and `< 1 km` as metres (`850 m`).
  final String Function(double km) distance;

  /// Human-readable name for a label chip / saved-address row.
  final String Function(AddressLabelType type) labelName;

  /// Builds the validation message shown when a required field [label] is empty.
  /// Default renders `<label> is required`.
  final String Function(String label) fieldRequired;

  /// Resolves the label for a default [AddressFieldSpec] by its `key`, used when
  /// the spec declares no explicit label. Unknown keys fall back to the key.
  String fieldLabel(String key) => switch (key) {
    'houseFloor' => houseFloorLabel,
    'buildingBlock' => buildingBlockLabel,
    'landmarkArea' => landmarkAreaLabel,
    _ => key,
  };

  /// Resolves the hint for a default [AddressFieldSpec] by its `key`. The
  /// built-in defaults have no hint; override via a custom spec.
  String? fieldHint(String key) => null;

  AddressPickerStrings copyWith({
    String? homeTitle,
    String? searchHint,
    String? useCurrentLocation,
    String? addNewAddress,
    String? requestFromFriend,
    String? savedAddresses,
    String? mapTitle,
    String? mapSearchHint,
    String? pinTooltipTitle,
    String? pinTooltipSubtitle,
    String? confirmLocation,
    String? selectLocationPrompt,
    String? detailsTitle,
    String? detailSheetSubtitle,
    String? saveAddress,
    String? editLocationTooltip,
    String? changeLocation,
    String? addAddressSectionTitle,
    String? labelSectionTitle,
    String? customLabelTitle,
    String? customLabelHint,
    String? receiverSectionTitle,
    String? receiverNameLabel,
    String? receiverPhoneLabel,
    String? pickContact,
    String? houseFloorLabel,
    String? buildingBlockLabel,
    String? landmarkAreaLabel,
    String? edit,
    String? delete,
    String? back,
    String? shareAddress,
    String? moreOptions,
    String? locateMe,
    String? clearSearch,
    String? pinSemanticLabel,
    String? resolveAddressError,
    String? searchError,
    String? reverseGeocodeError,
    String? locationServiceDisabled,
    String? locationPermissionDenied,
    String? locationPermissionDeniedForever,
    String? locationUnavailable,
    String? noResults,
    String Function(double km)? distance,
    String Function(AddressLabelType type)? labelName,
    String Function(String label)? fieldRequired,
  }) {
    return AddressPickerStrings(
      homeTitle: homeTitle ?? this.homeTitle,
      searchHint: searchHint ?? this.searchHint,
      useCurrentLocation: useCurrentLocation ?? this.useCurrentLocation,
      addNewAddress: addNewAddress ?? this.addNewAddress,
      requestFromFriend: requestFromFriend ?? this.requestFromFriend,
      savedAddresses: savedAddresses ?? this.savedAddresses,
      mapTitle: mapTitle ?? this.mapTitle,
      mapSearchHint: mapSearchHint ?? this.mapSearchHint,
      pinTooltipTitle: pinTooltipTitle ?? this.pinTooltipTitle,
      pinTooltipSubtitle: pinTooltipSubtitle ?? this.pinTooltipSubtitle,
      confirmLocation: confirmLocation ?? this.confirmLocation,
      selectLocationPrompt: selectLocationPrompt ?? this.selectLocationPrompt,
      detailsTitle: detailsTitle ?? this.detailsTitle,
      detailSheetSubtitle: detailSheetSubtitle ?? this.detailSheetSubtitle,
      saveAddress: saveAddress ?? this.saveAddress,
      editLocationTooltip: editLocationTooltip ?? this.editLocationTooltip,
      changeLocation: changeLocation ?? this.changeLocation,
      addAddressSectionTitle:
          addAddressSectionTitle ?? this.addAddressSectionTitle,
      labelSectionTitle: labelSectionTitle ?? this.labelSectionTitle,
      customLabelTitle: customLabelTitle ?? this.customLabelTitle,
      customLabelHint: customLabelHint ?? this.customLabelHint,
      receiverSectionTitle: receiverSectionTitle ?? this.receiverSectionTitle,
      receiverNameLabel: receiverNameLabel ?? this.receiverNameLabel,
      receiverPhoneLabel: receiverPhoneLabel ?? this.receiverPhoneLabel,
      pickContact: pickContact ?? this.pickContact,
      houseFloorLabel: houseFloorLabel ?? this.houseFloorLabel,
      buildingBlockLabel: buildingBlockLabel ?? this.buildingBlockLabel,
      landmarkAreaLabel: landmarkAreaLabel ?? this.landmarkAreaLabel,
      edit: edit ?? this.edit,
      delete: delete ?? this.delete,
      back: back ?? this.back,
      shareAddress: shareAddress ?? this.shareAddress,
      moreOptions: moreOptions ?? this.moreOptions,
      locateMe: locateMe ?? this.locateMe,
      clearSearch: clearSearch ?? this.clearSearch,
      pinSemanticLabel: pinSemanticLabel ?? this.pinSemanticLabel,
      resolveAddressError: resolveAddressError ?? this.resolveAddressError,
      searchError: searchError ?? this.searchError,
      reverseGeocodeError: reverseGeocodeError ?? this.reverseGeocodeError,
      locationServiceDisabled:
          locationServiceDisabled ?? this.locationServiceDisabled,
      locationPermissionDenied:
          locationPermissionDenied ?? this.locationPermissionDenied,
      locationPermissionDeniedForever:
          locationPermissionDeniedForever ??
          this.locationPermissionDeniedForever,
      locationUnavailable: locationUnavailable ?? this.locationUnavailable,
      noResults: noResults ?? this.noResults,
      distance: distance ?? this.distance,
      labelName: labelName ?? this.labelName,
      fieldRequired: fieldRequired ?? this.fieldRequired,
    );
  }
}

String _defaultDistance(double km) {
  if (km < 1) return '${(km * 1000).round()} m';
  return '${km.toStringAsFixed(1)} km';
}

String _defaultLabelName(AddressLabelType type) => switch (type) {
  AddressLabelType.home => 'Home',
  AddressLabelType.work => 'Work',
  AddressLabelType.other || AddressLabelType.custom => 'Other',
};

String _defaultFieldRequired(String label) => '$label is required';
