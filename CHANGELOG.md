# Changelog

## 0.2.2

### Added

- **Preselected label for edit flows** — `showAddressPicker(initialLabelType:,
  initialLabel:)` preselects the label chip on the detail screen; with
  `AddressLabelType.other`, `initialLabel` prefills the custom-name field. A
  type missing from `labelOptions` is ignored.
- **`requireAddressLabel`** (default `false`) — when the label section is
  shown, Save stays disabled until a label chip is selected, so the result
  always carries a `label`.

## 0.2.1

### Added

- **Custom "Other" label** — selecting the `Other` label chip reveals a 30-char
  free-text field (strings `customLabelTitle` / `customLabelHint`); the typed
  name is returned as `label` with `labelType` still `other`, and falls back to
  the default "Other" copy when left empty.

### Fixed

- **Back-button accessibility** — the app-bar back button now exposes a single
  merged semantics node (button + label + tap action) instead of nested nodes,
  and the outlined / filled styles use a ripple radius that matches their 40dp
  circle.

## 0.2.0

Breaking redesign of the entire flow: `Home → Map pin → Details`, with
host-owned saved addresses, receiver details, and a single `AddressPickerStrings`
for all copy.

### Breaking

- **New three-screen flow** — `HomeScreen` (search + saved addresses),
  `MapPinScreen` (pan a fixed centre pin), and a full-screen `DetailsScreen`.
  The standalone search screen and the modal detail sheet are removed
  (`SearchScreen`, `MapConfirmScreen`).
- **Recent addresses removed** — `maxRecentAddresses`, `RecentAddressesService`,
  its hook and widgets, and all local persistence of picks. Host-owned
  `savedAddresses` replace them.
- **Copy moved to `AddressPickerStrings`** — loose config strings
  (`searchHint`, `detailSheetTitle`, `detailSheetSubtitle`, `saveButtonLabel`)
  are now fields on `strings`.
- **`AddressFieldSpec.label` is now nullable** (resolved from
  `AddressPickerStrings` by `key` when null); the default field set changed to
  `houseAndFloor`, `buildingAndBlock`, `landmarkAndArea`.
- **`labelOptions`** is now `List<AddressLabelType>` (enum) instead of strings.
- **`GooglePlacesService.reverse`** throws on non-OK statuses (except
  `ZERO_RESULTS`, which returns `null`) so the Photon fallback runs.
- **`resolveTheme` no longer bridges the ambient Material `Theme`** — pass
  `materialTheme:` explicitly. Ambient `FTheme` is also not auto-detected
  (forui 0.27 exposes no nullable ambient lookup).

### Added

- **Host-owned saved addresses** rendered on Home, with `onShareAddress`,
  `onEditAddress`, `onDeleteAddress` (`Future<bool>`), `onRequestFromFriend`,
  and `onPickContact` callbacks. The host owns all persistence.
- **Receiver details** (`Receiver`: name / phone / dialCode), label chips,
  `showReceiverDetails`, `dialCode`, `requestFromFriendIcon`, `showPinTooltip`.
- **`showAddressLabel`** — hide the address-label section on the detail screen;
  when `false` the saved result's `label` / `labelType` come back `null`.
- **`AddressPickerStrings`** — every user-visible string (incl.
  `pinSemanticLabel`) in one place; no `intl` dependency. Interpolated copy
  (distance, label names, required messages) exposed as functions.
- `SelectedAddress` now carries `label`, `labelType`, `receiver`, and
  `savedAddressId` / `isSaved`.
- `LatLng`, `FThemeData`, `FTheme`, and `FColors` are re-exported from the
  package barrel, so hosts can use `initialLatLng:` and `config.theme` without a
  direct `latlong2` / `forui` dependency.
- **`backButtonStyle`** (`PickerBackButtonStyle`: `plain` / `outlined` /
  `filled`) — choose the app-bar back button look; all keep a 48dp tap target
  and a 24dp RTL-aware icon.

### Fixed

- **Security: API key + query redaction** — the API key and the query text
  (`address` / `latlng` / `input`) are stripped from the URI of every thrown
  exception, including transport-level `ClientException`s raised by
  `package:http`, so they never leak via a logged `toString()`.
- **Security: PII in `toString`** — `Receiver`, `SelectedAddress`,
  `AddressDetails`, `SavedAddress`, and now also `StructuredAddress`,
  `GeocodingResult`, and `PlacePrediction` no longer print name / phone /
  address / coordinate values.
- **Security: logs gated + redacted** — all `debugPrint` diagnostics run only
  under `kDebugMode`, and error logs now carry only the error `runtimeType`
  (no URI, query, coordinates, address text, or host-callback error detail).
- **HTTP timeouts** — every geocoding request (including Photon) now times out
  after 10s and triggers the fallback instead of hanging.
- **Robust autocomplete parsing** — a single malformed Google suggestion is
  skipped instead of dropping the whole result list.
- **Double-tap guard** — a fast double-tap on Save/Confirm can no longer
  `popUntil` past the host's own routes.
- **Live saved-address list** — Home now renders the host's current
  `savedAddresses` (minus confirmed deletions), so host updates show through.
- **Host-callback safety** — `onPickContact` and `onDeleteAddress` are wrapped
  in try/catch with `mounted` guards; the current-location hook guards state
  writes after awaits.
- **Localized location errors** — current-location failures now map to
  `AddressPickerStrings` instead of hardcoded English.
- **Accessibility** — the search clear button has a 48dp tap target, the
  read-only search field exposes button semantics, and saved-address rows merge
  into a single semantic node.
- **Reverse-geocode fallback** — Google reverse failures now propagate so the
  Photon fallback runs, instead of silently returning `null`.
- **Search icon on the map no longer exits the picker** — on the map-pin screen
  the search field pushes the home screen rather than popping out of the flow.
- **Theme & typography consistency** — all screens now draw colours, the font
  family, and a single ForUI type scale from the resolved `FThemeData` instead
  of leaking the ambient Material `Theme.of(context)`; `materialTheme` also
  bridges the host's body font family. The OSM attribution no longer renders a
  doubled `©` and sits clear of the locate-me button.
- Removed the unused `shared_preferences` dependency.

## 0.1.1

### Added
- `showAddressPicker(initialLatLng:)` — open the map directly at a saved
  coordinate with pin placed, skipping search. Use for edit-address flows (#14).
- Center-pin mode on `MapConfirmScreen` — fixed crosshair overlay lets users
  pan the map to fine-tune location. Reverse geocoding fires on camera idle
  (OSM: debounced `onPositionChanged`; Google Maps: native `onCameraIdle`).
  Tap-to-place still works alongside (#13).

## 0.1.0+1

### Fixed
- Host-theme border bleed on search bar (#11) — added explicit
  `focusedBorder: InputBorder.none` and `enabledBorder: InputBorder.none`
  so Material themes that define default `InputDecoration` borders cannot
  override the picker's borderless text field.

## 0.1.0

### Fixed
- **Material theme bridge is no longer a no-op** (#7) — `bridgeFromMaterial`
  now maps 14 `ColorScheme` fields onto ForUI `FColors` (`primary`,
  `primaryForeground`, `secondary`, `secondaryForeground`, `background`,
  `foreground`, `border`, `muted`, `mutedForeground`, `destructive`,
  `destructiveForeground`, `error`, `errorForeground`, `card`). Host apps
  using `AddressPickerConfig(materialTheme: Theme.of(context))` will now
  see their colors reflected in the picker.
- Search bar double-border artifact on focus — border width is now constant
  (`1.5`) instead of animating `1`→`1.5` alongside the color tween.
- "Pick on Map" button was near-invisible on light themes — replaced
  `FButton(variant: .outline)` with a Material `OutlinedButton` using
  explicit `foreground`/`border` colors.
- `_SearchBar` now rebuilds its border color tween on `didUpdateWidget`
  when bridged colors change (hot-reload / dynamic theme switch).
- Safe-area bottom padding added to the initial content `ListView`.

### Changed
- Upgraded `forui` from `^0.22.1` to `^0.27.6` and migrated to its new APIs
  (`FThemes` → `FTheme`, `typography.sm` → `typography.body.sm`).
- Upgraded `flutter_hooks` from `^0.20.0` to `^0.21.3`.
- Upgraded `geolocator` from `^13.0.0` to `^14.1.2`.
- Upgraded `latlong2` from `^0.9.0` to `^0.10.1`.

## 0.0.9

### Fixed
- Reverted `forui` dependency to `^0.22.1` and migrated to its flat typography
  and theme APIs:
  - `FTheme.neutral` → `FThemes.neutral` (predefined themes live on the
    `FThemes` extension in 0.22.x).
  - `theme.typography.display.xl2` → `theme.typography.xl2` (flat t-shirt
    size scale, no `display`/`body` groups).
  - `theme.typography.body.sm` / `.xs` → `theme.typography.sm` / `.xs`.
  - Removed `const` from `FCard(...)` constructor call (not const-constructible
    in 0.22.x).

## 0.0.8

### Added
- `AddressPickerMapProvider` and `AddressPickerConfig.mapProvider`, allowing
  consumers to render the confirmation screen with either the existing
  OpenStreetMap/`flutter_map` implementation or `google_maps_flutter`.
- Google Maps confirmation supports initial centering, tap-to-select markers,
  reverse geocoding, and recentering from the current-location action.
- Added `google_maps_flutter` as a package dependency and documented the host
  platform API-key setup required by the Google Maps renderer.

## 0.0.7

### Changed
- Upgraded `forui` from `^0.22.1` to `^0.26.0` and migrated to its new APIs:
  - `FThemes.zinc.{light,dark}.touch` → `FTheme.neutral.{light,dark}.touch`
    (`FThemes` was removed upstream; there is no `zinc` preset anymore).
  - `FTypography` split into `display` and `body` typefaces —
    `typography.xl2` → `typography.display.xl2`, `typography.sm` /
    `typography.xs` → `typography.body.sm` / `typography.body.xs`.
  - `FTextField` no longer wraps a Material `TextField`; widget tests now
    target `FTextField` directly.

### Breaking
- Minimum SDK constraints raised to `sdk: ^3.13.0` and `flutter: >=3.47.0`,
  required by `forui` 0.26. Consumers on older toolchains must stay on 0.0.6.

## 0.0.6

### Added
- `GeocodingService` — abstract interface for forward and reverse geocoding,
  enabling custom provider implementations. Extended with optional
  `supportsAutocomplete`, `autocomplete()`, and `placeDetails()` for
  search-as-you-type providers.
- `GooglePlacesService` — primary Google implementation using the **Places
  API (New)** for autocomplete and the **Geocoding API** for forward/reverse
  geocoding. Session-token aware for optimal Places billing.
- `GoogleGeocodingService` — lightweight Google Geocoding API implementation
  with `language` and `region` support (forward + reverse only, no
  autocomplete).
- `FallbackGeocodingService` — wraps a primary and fallback service; silently
  falls back on any primary failure (network, quota, bad key, etc.).
  Autocomplete is delegated exclusively to the primary (no Photon fallback).
- `PlacePrediction` — lightweight model for Places API autocomplete results
  (`placeId`, `mainText`, `secondaryText`, `fullText`).
- `AddressPickerConfig.googleMapsApiKey` (`String?`) — convenience parameter;
  when set, uses `GooglePlacesService` as the primary provider with automatic
  Photon fallback. No key → Photon-only (default, free).
- `AddressPickerConfig.geocodingService` (`GeocodingService?`) — inject a
  fully custom geocoding service. Takes precedence over `googleMapsApiKey`
  when both are provided.
- `AddressPickerConfig.createGeocodingService()` — resolves the effective
  service from the configuration (custom → Google Places+fallback → Photon).
- `GeocodingResult.fromGoogleResult()` factory constructor for parsing
  Google Geocoding API responses.
- Barrel exports for `GeocodingService`, `GooglePlacesService`,
  `GoogleGeocodingService`, `FallbackGeocodingService`, `PhotonService`,
  and `PlacePrediction`.

### Changed
- `PhotonService` now implements `GeocodingService`.
- Hooks (`useAddressSearch`, `useReverseGeocode`) accept a `GeocodingService`
  parameter — callers (screens) manage the service lifecycle.
- Comprehensive error handling across all service, hook, and screen layers
  with consistent `debugPrint('[AddressPicker] ...')` diagnostic logging and
  stack-trace capture.
- User-facing error messages now show friendly text instead of raw exception
  strings.
- `SearchScreen` body wrapped in `SafeArea(top: false)` to prevent content
  from scrolling behind system navigation bars.
- `MapConfirmScreen` now renders reverse-geocode errors inline beneath the
  address card.
- Example app now includes an interactive **Google Maps API Key** text field
  in the configuration knobs section, with a helper label showing the active
  geocoding strategy.

### Fixed
- Content scrolling behind system bottom navigation bar on `SearchScreen`.
- Dead try/catch in `GoogleGeocodingService.search()` where the HTTP call
  was outside the try body, leaving the catch block unreachable.
- Silent error swallowing in `PhotonService` (`catch (_)`) — errors are now
  logged before returning fallback values.

### Breaking
- `GeocodingResult.placeId` type changed from `int` to `String` to
  accommodate Google's opaque `place_id` values (safe pre-1.0).
- Removed `usePhotonSearch` hook — replaced by the provider-agnostic
  `useAddressSearch`.

## 0.0.5

### Added
- `AddressAttribute` enum covering every captured field on a confirmed
  `StructuredAddress` (`displayName`, `street`, `houseNumber`, `city`,
  `state`, `postalCode`, `country`, `countryCode`, `latitude`, `longitude`,
  `primaryLine`, `secondaryLine`), plus an `AddressAttributeReader` extension
  (`readAttribute(AddressAttribute)`) to extract values as strings.
- `AddressFieldSpec.prefillFrom` (`AddressAttribute?`) — when set, the detail
  sheet pre-populates that field from the matching attribute of the confirmed
  address before the user edits it.
- `AddressFieldSpec.postalCode` preset now pre-fills from
  `AddressAttribute.postalCode` by default.

### Changed
- Example app demonstrates `prefillFrom` on Street and City custom fields.

## 0.0.4

### Added
- "Locate Me" button on the map confirm screen — fetches the current location,
  drops the pin, and recenters the map (with loading + error states).
- `MapConfirmScreen.initialLatLng` — lets the picker open the map directly at a
  given coordinate (used by the new current-location flow).
- Demo section in the README with an embedded preview video.
- `AddressPickerConfig.mapDarkMode` (`MapDarkMode.auto` / `.light` / `.dark`) —
  applies a `ColorFilter` invert+hue-rotate on the tile layer for dark-map
  emulation; `auto` follows `Theme.of(context).brightness`.
- `AddressPickerConfig.pinBuilder` — `WidgetBuilder?` to swap in any custom
  widget as the map marker without subclassing the screen.
- `AddressPickerConfig.confirmButtonStyle` — `ButtonStyle?` for full control
  over the "Confirm Address" button style.
- `AddressPickerConfig.attributionStyle` — declarative `AddressPickerAttribution`
  configuration (text, URI, background color, text style, alignment). Renders
  `© OpenStreetMap contributors` by default to comply with OSM tile usage
  policy. Set to `null` to suppress attribution entirely.
- `MapAttributionAlignment` enum (`bottomLeft` / `bottomRight`) for positioning
  the attribution chip.
- `AddressPickerAttribution.osm` — static const for the canonical OSM
  attribution, ready to use or extend.

### Changed
- **Breaking:** `SearchScreen.onCurrentLocation` now receives a `LatLng` instead
  of a `StructuredAddress`. Tapping "Use current location" from search now opens
  the map confirm step at the resolved coordinates rather than returning a
  result immediately.
- Disabled flutter_map 8.x's default on-disk tile cache so the package works
  without consumers wiring up `path_provider` (avoids `MissingPluginException`
  for `getApplicationCacheDirectory`).
- Map confirm screen body is now wrapped in `SafeArea`.
- Confirm button default style now derives from `sheetAccentColor ??
  colorScheme.primary` (previously hardcoded black). Fully overridable via the
  new `confirmButtonStyle` field.
- `MapPin` default color now resolves from `colorScheme.primary` instead of
  hardcoded black; explicit `color` parameter still takes priority.
- Example app home page is now scrollable (`SingleChildScrollView`) and includes
  interactive knobs for all four new configuration fields.

### Fixed
- Removed stale `jni` entry from generated Linux/Windows plugin lists.

## 0.0.3

### Changed
- Updated `pubspec.yaml` metadata for the `0.0.3` release.
  - Package version bumped to `0.0.3`.
  - Updated `homepage` URL and added `documentation` metadata.

## 0.0.2

### Added
- Redesigned address detail step as a **frosted-glass bottom sheet** presented
  over the confirmed map (blur, drag handle, hero address chip, glowing save
  button, subtle entrance animation). Built with ForUI + Flutter built-ins —
  no new dependencies.
- `AddressFieldSpec` — compose arbitrary detail fields with per-field `icon`,
  `required`, `validator`, `keyboardType`, `maxLines`, `maxLength`, and
  `quickFills` chips. Built-in presets: `AddressFieldSpec.apt`, `.floor`,
  `.deliveryNotes`.
- New sheet config on `AddressPickerConfig`: `detailSheetTitle`,
  `detailSheetSubtitle`, `saveButtonLabel`, `sheetBlurSigma`,
  `sheetCornerRadius`, `sheetAccentColor`, `showDragHandle`,
  `sheetDismissible`, `sheetEnableDrag`.
- `AddressDetails.values` keyed map + `operator []` for reading custom fields.
- `AddressFieldSpec.postalCode` — opt-in built-in preset for capturing a postal /
  ZIP code (handy for international addresses; not in the default set).
- `localeAwareSearch` on `AddressPickerConfig` (default `true`) — auto-restricts
  search results to the device locale's country. `countryCodes` still takes
  priority when set; set to `false` for global, unfiltered search.

### Changed
- **Breaking:** `AddressPickerConfig.detailFields` is now
  `List<AddressFieldSpec>?` (was `List<AddressDetailField>?`).
- Dismissing the detail step now returns the user to the map (to re-confirm)
  instead of cancelling the whole picker.

### Deprecated
- `AddressDetailField` enum — use `AddressFieldSpec` instead. Call
  `field.toSpec()` to migrate. `AddressDetails.apt/.floor/.deliveryNotes` are
  now convenience getters over `values`.

### Fixed
- Black screen after saving an address (the detail step previously popped past
  the picker route, emptying the navigator).

## 0.0.1+1

- Initial release
- Search-first address picker with Nominatim geocoding
- Map confirmation with tap-to-drop pin
- Structured address output (street, city, state, postal, country, latLng)
- Address detail screen (apt, floor, delivery notes)
- Recent addresses with local persistence
- Current location support via geolocator
- ForUI component library integration
- Material theme auto-bridging
