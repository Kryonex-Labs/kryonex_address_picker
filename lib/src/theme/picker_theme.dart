import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:latlong2/latlong.dart';

import '../models/address_field_spec.dart';
import '../models/address_label_type.dart';
import '../models/address_picker_strings.dart';
import '../models/saved_address.dart';
import '../services/fallback_geocoding_service.dart';
import '../services/geocoding_service.dart';
import '../services/google_places_service.dart';
import '../services/photon_service.dart';

/// Controls how the map tiles emulate dark mode via a [ColorFilter].
enum MapDarkMode {
  /// Follow the resolved ForUI theme brightness ([FColors.brightness]) — the
  /// picker's own theme, never the host's ambient [ThemeData] (default).
  auto,

  /// Force light tiles — no filter applied.
  light,

  /// Force dark tiles — an invert + lighten [ColorFilter] is applied to the
  /// OpenStreetMap tiles. No hue rotation.
  dark,
}

/// Map SDK used by the confirmation screen.
enum AddressPickerMapProvider {
  /// OpenStreetMap tiles rendered with `flutter_map` (default).
  openStreetMap,

  /// Google Maps rendered with `google_maps_flutter`.
  ///
  /// The host application must configure a Google Maps SDK API key for each
  /// target platform supported by the app.
  googleMaps,
}

/// Declarative configuration for the map attribution widget.
///
/// Pass `null` as [AddressPickerConfig.attributionStyle] to disable
/// attribution entirely. The default factory [AddressPickerAttribution.osmDefault]
/// renders the required OpenStreetMap attribution to comply with OSM tile
/// usage policy.
class AddressPickerAttribution {
  const AddressPickerAttribution({
    required this.text,
    this.uri,
    this.backgroundColor,
    this.textStyle,
    this.alignment = MapAttributionAlignment.bottomRight,
  });

  /// Standard OpenStreetMap attribution, required by OSM tile usage policy.
  static const AddressPickerAttribution osm = AddressPickerAttribution(
    text: '© OpenStreetMap contributors',
    uri: 'https://openstreetmap.org/copyright',
    // Anchor to the start side so it never sits under the locate-me FAB
    // (bottom-end) on the map-pin screen.
    alignment: MapAttributionAlignment.bottomLeft,
  );

  /// Attribution label shown on the map.
  final String text;

  /// Optional URL opened when the user taps the attribution.
  final String? uri;

  /// Background color of the attribution chip.
  final Color? backgroundColor;

  /// Text style for the attribution label.
  final TextStyle? textStyle;

  /// Where to anchor the attribution widget on the map.
  final MapAttributionAlignment alignment;
}

/// Alignment options for [AddressPickerAttribution].
///
/// These are **directional** (text-direction aware): [bottomLeft] anchors to the
/// bottom-*start* edge and [bottomRight] to the bottom-*end* edge, so they flip
/// correctly under RTL. The names are kept for API stability — they describe LTR
/// layout, not absolute screen sides.
enum MapAttributionAlignment { bottomLeft, bottomRight }

/// Visual treatment of the app-bar back button on the picker screens.
///
/// All three keep a 48dp tap target and a 24dp icon that flips under RTL.
enum PickerBackButtonStyle {
  /// Bare icon button — no border, no fill (default).
  plain,

  /// A 40dp circle outlined with [FColors.border].
  outlined,

  /// A 40dp circle with a soft [FColors.secondary] fill and no border.
  filled,
}

/// Configuration for the address picker.
///
/// All fields are optional — sensible defaults are applied. Pass
/// this to [showAddressPicker] to customize behavior.
class AddressPickerConfig {
  const AddressPickerConfig({
    this.theme,
    this.materialTheme,
    this.initialLocation,
    this.countryCodes,
    this.localeAwareSearch = true,
    this.searchLanguage,
    this.showDetailScreen = true,
    this.detailFields,
    this.mapProvider = AddressPickerMapProvider.openStreetMap,
    this.mapZoom = 16.0,
    this.sheetBlurSigma = 18.0,
    this.sheetCornerRadius = 28.0,
    this.sheetAccentColor,
    this.showDragHandle = true,
    this.sheetDismissible = true,
    this.sheetEnableDrag = true,
    this.mapDarkMode = MapDarkMode.auto,
    this.pinBuilder,
    this.confirmButtonStyle,
    this.attributionStyle = AddressPickerAttribution.osm,
    this.googleMapsApiKey,
    this.geocodingService,
    this.osmUserAgentPackageName = 'com.kryonex.address_picker',
    // Host-owned saved addresses + callbacks.
    this.savedAddresses = const [],
    this.onShareAddress,
    this.onEditAddress,
    this.onDeleteAddress,
    this.onRequestFromFriend,
    this.onPickContact,
    // Localized copy (all user-visible strings live here).
    this.strings = const AddressPickerStrings(),
    // Non-string behaviour.
    this.requestFromFriendIcon = FLucideIcons.messageCircle,
    this.showPinTooltip = true,
    this.labelOptions = const [
      AddressLabelType.home,
      AddressLabelType.work,
      AddressLabelType.other,
    ],
    this.showAddressLabel = true,
    this.requireAddressLabel = false,
    this.showReceiverDetails = true,
    this.dialCode = '+91',
    this.backButtonStyle = PickerBackButtonStyle.plain,
  });

  /// Explicit ForUI theme. Takes highest priority.
  final FThemeData? theme;

  /// Material theme to auto-bridge to ForUI. Used when [theme] is null.
  final ThemeData? materialTheme;

  /// Fallback map camera center when no coordinate is supplied (used by the
  /// confirm screen only). Defaults to San Francisco. To open the map at a
  /// specific saved location, pass `initialLatLng` to `showAddressPicker`.
  final LatLng? initialLocation;

  /// ISO 3166-1 alpha-2 country codes to filter geocoding results.
  /// Example: `['us', 'ca']` for US and Canada only.
  /// When set, this takes priority over [localeAwareSearch].
  final List<String>? countryCodes;

  /// When `true` (default), the device locale is used to automatically
  /// restrict search results to the user's country.
  ///
  /// Priority order:
  /// 1. [countryCodes] — explicit codes always win.
  /// 2. [localeAwareSearch] `true` — auto-detect from device locale.
  /// 3. [localeAwareSearch] `false` — global, no country filter.
  final bool localeAwareSearch;

  /// Explicit language code (e.g. `'fr'`) for geocoding search/reverse requests.
  ///
  /// When `null` (default) and [localeAwareSearch] is `true`, the picker derives
  /// the language from the ambient [Localizations] locale (falling back to the
  /// platform locale). Set this to override that derivation.
  final String? searchLanguage;

  /// Whether to show the address detail sheet (apt, floor, notes).
  /// Default: true.
  final bool showDetailScreen;

  /// Which detail fields to show, and in what order.
  ///
  /// Compose [AddressFieldSpec] presets ([AddressFieldSpec.apt],
  /// [AddressFieldSpec.floor], [AddressFieldSpec.deliveryNotes]) with your own
  /// custom fields. Defaults to all three built-in fields.
  final List<AddressFieldSpec>? detailFields;

  /// Map SDK used by the confirmation screen.
  ///
  /// Defaults to [AddressPickerMapProvider.openStreetMap]. When set to
  /// [AddressPickerMapProvider.googleMaps], the host application must also
  /// complete the platform setup required by `google_maps_flutter`.
  final AddressPickerMapProvider mapProvider;

  /// Default zoom level when centering the map on an address.
  final double mapZoom;

  /// Gaussian blur sigma applied behind the frosted-glass sheet. Default: 18.
  final double sheetBlurSigma;

  /// Corner radius of the sheet's top edge. Default: 28.
  final double sheetCornerRadius;

  /// Accent colour for the save button's glow. Defaults to the theme primary.
  final Color? sheetAccentColor;

  /// Whether to show the drag handle at the top of the sheet. Default: true.
  final bool showDragHandle;

  /// Whether tapping the scrim dismisses the sheet. Default: true.
  final bool sheetDismissible;

  /// Whether the sheet can be dragged down to dismiss. Default: true.
  final bool sheetEnableDrag;

  /// Controls tile dark-mode emulation. [MapDarkMode.auto] (default) follows
  /// the resolved ForUI theme brightness ([FColors.brightness]), not the host's
  /// ambient [ThemeData].
  final MapDarkMode mapDarkMode;

  /// Custom OpenStreetMap pin widget builder. When null, a default [MapPin] is
  /// rendered using the resolved [FColors.primary] as its color.
  ///
  /// Google Maps uses its native default marker because its SDK markers are
  /// bitmap descriptors rather than Flutter widgets.
  final WidgetBuilder? pinBuilder;

  /// Style applied to the Confirm Address button.
  ///
  /// When null, a default style is derived from [sheetAccentColor] ?? the
  /// resolved [FColors.primary].
  final ButtonStyle? confirmButtonStyle;

  /// OpenStreetMap attribution widget configuration. Defaults to
  /// [AddressPickerAttribution.osm] (required by OSM tile usage policy). Set to
  /// `null` to suppress attribution. Google Maps manages its own attribution.
  final AddressPickerAttribution? attributionStyle;

  /// Google Maps API key for the Places API (New) and Geocoding API.
  ///
  /// When provided (and [geocodingService] is `null`), a
  /// [GooglePlacesService] is used as the primary geocoder (autocomplete via
  /// Places API + geocoding via Geocoding API) with automatic silent fallback
  /// to the free Photon service on any failure.
  ///
  /// When `null` the picker uses Photon exclusively (no API key required).
  final String? googleMapsApiKey;

  /// Fully custom geocoding service.
  ///
  /// Takes precedence over [googleMapsApiKey]. Useful when you need a
  /// custom backend, caching layer, or non-Google provider.
  ///
  /// **Important:** the caller owns the lifecycle of a custom service.
  /// [createGeocodingService] will return it as-is and the picker will
  /// _not_ call [GeocodingService.dispose] on it.
  final GeocodingService? geocodingService;

  /// OSM tile `userAgentPackageName`. Hosts **MUST** override this with their
  /// own application identifier to comply with the OpenStreetMap tile usage
  /// policy. Defaults to the package's own identifier.
  final String osmUserAgentPackageName;

  /// Host-owned saved addresses rendered on the home screen. The host owns
  /// their lifecycle; the picker reports intent via the callbacks below.
  final List<SavedAddress> savedAddresses;

  /// Called when the user taps "share" on a saved address.
  final void Function(SavedAddress)? onShareAddress;

  /// Called when the user taps "edit" on a saved address.
  final void Function(SavedAddress)? onEditAddress;

  /// Called when the user taps "delete" on a saved address. Return `true` to
  /// confirm removal (the host performs the actual deletion).
  final Future<bool> Function(SavedAddress)? onDeleteAddress;

  /// Called when the user taps "Request address from friend" (e.g. WhatsApp).
  final VoidCallback? onRequestFromFriend;

  /// Called to pick a contact for the receiver step. Returns the chosen
  /// contact's name and phone, or `null` if cancelled.
  final Future<({String name, String phone})?> Function()? onPickContact;

  /// All user-visible copy. Pass a translated [AddressPickerStrings] to
  /// localize the picker. Defaults to the English [AddressPickerStrings].
  final AddressPickerStrings strings;

  /// Icon for the "request address from friend" action. Defaults to
  /// [FLucideIcons.messageCircle] for visual consistency with the ForUI set.
  final IconData? requestFromFriendIcon;

  /// Whether to show the pin tooltip above the map marker. Default: true.
  final bool showPinTooltip;

  /// Label-type options offered when saving a new address (e.g. Home / Work /
  /// Other). Chip text comes from [AddressPickerStrings.labelName]; the icon
  /// from a fixed type→icon mapping.
  final List<AddressLabelType> labelOptions;

  /// Whether to show the address-label section (Home / Work / Other chips) on
  /// the detail screen. When `false`, the section is hidden and the saved
  /// result's `label` / `labelType` come back `null`. Default: true.
  final bool showAddressLabel;

  /// When `true` (and [showAddressLabel] is `true`), Save stays disabled until
  /// a label chip is selected, so the result always carries a `label`.
  final bool requireAddressLabel;

  /// Whether to show the receiver-details section. Default: true.
  final bool showReceiverDetails;

  /// Default international dialling code for the receiver phone field. This is a
  /// behaviour default, not locale-derived.
  final String dialCode;

  /// Visual treatment of the app-bar back button. Default:
  /// [PickerBackButtonStyle.plain].
  final PickerBackButtonStyle backButtonStyle;

  /// Builds the [GeocodingService] the picker should use.
  ///
  /// Resolution order:
  /// 1. [geocodingService] — returned verbatim (caller-managed lifecycle).
  /// 2. [googleMapsApiKey] set — Google primary, Photon fallback.
  /// 3. Neither — Photon only.
  GeocodingService createGeocodingService() {
    if (geocodingService != null) return geocodingService!;

    final photon = PhotonService();

    if (googleMapsApiKey != null && googleMapsApiKey!.isNotEmpty) {
      return FallbackGeocodingService(
        primary: GooglePlacesService(apiKey: googleMapsApiKey!),
        fallback: photon,
      );
    }

    return photon;
  }

  /// The detail fields to display, defaulting to the built-in set if not
  /// specified.
  List<AddressFieldSpec> get effectiveDetailFields =>
      detailFields ?? AddressFieldSpec.defaults;
}
