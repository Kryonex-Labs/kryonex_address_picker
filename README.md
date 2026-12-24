<div align="center">

# ◆ kryonex_address_picker

**A search-first address picker for Flutter.**
Geocoding · map confirmation · delivery details — in one call.

`showAddressPicker(context)` → a fully-typed `SelectedAddress`.

<!-- pub.dev badges resolve once the package is published to pub.dev -->

[![Pub Version](https://img.shields.io/pub/v/kryonex_address_picker.svg)](https://pub.dev/packages/kryonex_address_picker)
[![Pub Likes](https://img.shields.io/pub/likes/kryonex_address_picker)](https://pub.dev/packages/kryonex_address_picker)
[![Pub Points](https://img.shields.io/pub/points/kryonex_address_picker)](https://pub.dev/packages/kryonex_address_picker)

[![GitHub Stars](https://img.shields.io/github/stars/Kryonex-Labs/kryonex_address_picker?style=social)](https://github.com/Kryonex-Labs/kryonex_address_picker)
[![GitHub Issues](https://img.shields.io/github/issues/Kryonex-Labs/kryonex_address_picker)](https://github.com/Kryonex-Labs/kryonex_address_picker/issues)

[![License](https://img.shields.io/github/license/Kryonex-Labs/kryonex_address_picker)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS-blue)](https://github.com/Kryonex-Labs/kryonex_address_picker)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13-0175C2?logo=dart)](https://dart.dev)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.47-02569B?logo=flutter)](https://flutter.dev)

[![Style](https://img.shields.io/badge/style-flutter__lints-40c4ff.svg)](https://pub.dev/packages/flutter_lints)
[![Kryonex Labs](https://img.shields.io/badge/Kryonex%20Labs-FF6F00)](https://github.com/Kryonex-Labs)

— built by **[Kryonex Labs](https://github.com/kryonex)** —

</div>

---

## ⟶ Overview

Address entry is usually a mess of free-text fields and bad data. This is the
opposite: open on a **home screen** with search + the host's saved addresses,
**confirm on a map** by panning a fixed centre pin, then **capture delivery
details** (house/floor, label, receiver). You get back a clean, structured,
geocoded `SelectedAddress`.

Powered by [Komoot Photon](https://photon.komoot.io) (OpenStreetMap data, no
API key) with optional Google Places/Geocoding, [`flutter_map`](https://pub.dev/packages/flutter_map)
or [`google_maps_flutter`](https://pub.dev/packages/google_maps_flutter), and
[ForUI](https://pub.dev/packages/forui) components.

> **Upgrading from 0.1.x?** The 0.2.0 flow is a breaking redesign. See
> [Migrating from 0.1.x](#-migrating-from-01x).

### Screens & flow

| 1. Home | 2. Map pin | 3. Details |
| :-----: | :--------: | :--------: |
| ![Home](assets/screen-shots/1.jpeg) | ![Map pin](assets/screen-shots/2.jpeg) | ![Details](assets/screen-shots/3.jpeg) |
| Search field, `Use my current location`, `Add new address`, `Request address from friend`, and the host's **saved addresses** (each with share / edit / delete). | Pan the map under a fixed centre pin; reverse-geocoding runs on idle. A `Locate me` FAB and `Confirm location` button finish the step. | House/floor, building/block, landmark, delivery notes (composable `AddressFieldSpec`), a label chip row (Home/Work/Other), and an optional receiver section. |

```
 Home ──select saved──────────────────────────────▶ SelectedAddress (isSaved: true)
   │
   ├─ search result ─┐
   ├─ current loc. ──┤
   └─ add new ───────┴▶ Map pin ──confirm──▶ Details ──save──▶ SelectedAddress

 showAddressPicker(context, initialLatLng: ...) opens directly on Map pin
 (edit-address flow); its search field pushes Home instead of exiting.
```

---

## ⟶ Install

```yaml
dependencies:
  kryonex_address_picker: ^0.2.0
```

`LatLng` (latlong2), `FThemeData`/`FTheme`/`FColors` (forui) used by the public
API are re-exported — you do **not** need a direct dependency on either.

## ⟶ Quick Start

```dart
import 'package:kryonex_address_picker/kryonex_address_picker.dart';

final result = await showAddressPicker(context);
if (result != null) {
  result.address.displayName;    // "12 Juhu Tara Road, Mumbai, 400049, India"
  result.address.city;           // "Mumbai"
  result.address.latLng;         // LatLng(19.0896, 72.8262)
  result.details?['houseFloor']; // "Flat 4B, 4th Floor"
  result.label;                  // "Home"  (when a label chip was chosen)
  result.receiver?.name;         // "Aarav Shah"
  result.isSaved;                // true if the user picked a saved address
}
```

Open directly on the map (edit-address flow):

```dart
final result = await showAddressPicker(
  context,
  initialLatLng: const LatLng(19.0896, 72.8262),
  // Preselect the saved label (custom text only applies to `other`).
  initialLabelType: AddressLabelType.other,
  initialLabel: "Mom's place",
);
```

See [`example/lib/main.dart`](example/lib/main.dart) for a full demo of saved
addresses, callbacks, custom theming, and custom strings.

## ⟶ Configuration

Pass an `AddressPickerConfig` to `showAddressPicker`. All fields are optional.

| Parameter               | Type                                     | Default                        | Description                                                                 |
| ----------------------- | ---------------------------------------- | ------------------------------ | --------------------------------------------------------------------------- |
| `theme`                 | `FThemeData?`                            | `null`                         | Explicit ForUI theme (highest priority)                                     |
| `materialTheme`         | `ThemeData?`                            | `null`                         | Material theme to bridge to ForUI (used only when `theme` is null)          |
| `initialLocation`       | `LatLng?`                               | `null`                         | Fallback map camera centre (defaults to San Francisco)                      |
| `countryCodes`          | `List<String>?`                         | `null`                         | ISO 3166-1 alpha-2 filter for search (wins over `localeAwareSearch`)        |
| `localeAwareSearch`     | `bool`                                  | `true`                         | Auto-restrict results to the device locale's country                        |
| `searchLanguage`        | `String?`                               | `null`                         | Explicit geocoder language (else derived from `Localizations` locale)       |
| `showDetailScreen`      | `bool`                                  | `true`                         | Show the details screen after map confirm                                   |
| `detailFields`          | `List<AddressFieldSpec>?`               | house/building/landmark        | Which detail fields to show, and in what order                              |
| `mapProvider`           | `AddressPickerMapProvider`              | `openStreetMap`                | Confirmation map renderer: `openStreetMap` or `googleMaps`                  |
| `mapZoom`               | `double`                                | `16.0`                         | Default map zoom level                                                      |
| `mapDarkMode`           | `MapDarkMode`                           | `auto`                         | Tile dark-mode emulation: `auto`, `light`, or `dark` (invert + lighten)    |
| `pinBuilder`            | `WidgetBuilder?`                        | `null`                         | Custom OSM pin widget (replaces the default `MapPin`)                       |
| `confirmButtonStyle`    | `ButtonStyle?`                          | `null`                         | Override the Confirm Location button style                                  |
| `attributionStyle`      | `AddressPickerAttribution?`             | `AddressPickerAttribution.osm` | OSM attribution config; `null` to hide (not policy-compliant)              |
| `sheetBlurSigma`        | `double`                                | `18.0`                         | Backdrop blur strength                                                      |
| `sheetCornerRadius`     | `double`                                | `28.0`                         | Sheet top corner radius                                                     |
| `sheetAccentColor`      | `Color?`                                | theme primary                  | Save-button glow colour                                                     |
| `showDragHandle`        | `bool`                                  | `true`                         | Show the drag handle                                                        |
| `sheetDismissible`      | `bool`                                  | `true`                         | Tap-scrim to dismiss                                                        |
| `sheetEnableDrag`       | `bool`                                  | `true`                         | Drag-down to dismiss                                                        |
| `googleMapsApiKey`      | `String?`                               | `null`                         | Enables Google Places + Geocoding (Photon fallback on failure)             |
| `geocodingService`      | `GeocodingService?`                     | `null`                         | Fully custom geocoder (wins over `googleMapsApiKey`; caller-owned lifecycle)|
| `osmUserAgentPackageName` | `String`                              | `com.kryonex.address_picker`   | **Override with your app id** (OSM tile policy)                             |
| `savedAddresses`        | `List<SavedAddress>`                    | `const []`                     | Host-owned saved addresses rendered on Home                                 |
| `onShareAddress`        | `void Function(SavedAddress)?`          | `null`                         | User tapped "share" on a saved address                                      |
| `onEditAddress`         | `void Function(SavedAddress)?`          | `null`                         | User tapped "edit" on a saved address                                       |
| `onDeleteAddress`       | `Future<bool> Function(SavedAddress)?`  | `null`                         | User tapped "delete"; return `true` to drop the row (host deletes)          |
| `onRequestFromFriend`   | `VoidCallback?`                         | `null`                         | User tapped "Request address from friend"                                  |
| `onPickContact`         | `Future<({String name, String phone})?> Function()?` | `null`            | Pick a contact for the receiver step                                       |
| `strings`               | `AddressPickerStrings`                  | English defaults               | All user-visible copy (see [Localization](#-localization))                  |
| `requestFromFriendIcon` | `IconData?`                             | `FLucideIcons.messageCircle`   | Icon for the request-from-friend action                                     |
| `showPinTooltip`        | `bool`                                  | `true`                         | Show the tooltip bubble above the map pin                                   |
| `labelOptions`          | `List<AddressLabelType>`                | home, work, other              | Label chips offered when saving                                             |
| `showAddressLabel`      | `bool`                                  | `true`                         | Show the address-label section (hidden → `label`/`labelType` null)          |
| `requireAddressLabel`   | `bool`                                  | `false`                        | Disable Save until a label chip is selected (needs `showAddressLabel`)      |
| `showReceiverDetails`   | `bool`                                  | `true`                         | Show the receiver (name/phone) section                                      |
| `dialCode`              | `String`                                | `'+91'`                        | Default dial code for the receiver phone field                              |
| `backButtonStyle`       | `PickerBackButtonStyle`                 | `plain`                        | App-bar back button look: `plain`, `outlined` (bordered circle), `filled`   |

### Configurable detail fields

Compose `AddressFieldSpec`s — built-in presets plus your own custom fields, in
any order. Each spec's `key` is the key under which its value lands in
`AddressDetails.values`.

```dart
config: AddressPickerConfig(
  detailFields: [
    AddressFieldSpec.houseAndFloor,  // built-in, required by default
    AddressFieldSpec.buildingAndBlock,
    AddressFieldSpec(
      key: 'gate',
      label: 'Gate code',            // null label resolves from `strings`
      icon: Icons.pin_outlined,
      keyboardType: TextInputType.number,
      required: true,
      quickFills: ['1234', '0000'],
    ),
    AddressFieldSpec.deliveryNotes,
  ],
),

// Read values back by key:
result.details?['gate'];   // "1234"
result.details?.apt;       // convenience getter over values['apt']
```

Built-in presets: `houseAndFloor`, `buildingAndBlock`, `landmarkAndArea` (the
default set), plus `apt`, `floor`, `deliveryNotes`, and `postalCode`.
`prefillFrom` seeds a field from an `AddressAttribute` of the confirmed address.

## ⟶ Theming

The picker resolves its ForUI theme in this priority order:

1. **`config.theme`** — explicit `FThemeData` (highest priority).
2. **`config.materialTheme`** — bridged to ForUI via `bridgeFromMaterial`
   (14 `ColorScheme` → `FColors` mappings). Used only when `theme` is null.
   The host's body **font family** (`textTheme.bodyMedium?.fontFamily`) is
   bridged too, so the picker renders in your app's font instead of ForUI's
   bundled Inter. The neutral fallback (below) keeps ForUI's own font.
3. **forui neutral** light/dark, chosen by `MediaQuery.platformBrightnessOf`.

```dart
// Explicit ForUI theme:
AddressPickerConfig(theme: FTheme.neutral.dark.touch);

// Bridge your Material theme:
AddressPickerConfig(materialTheme: ThemeData(colorSchemeSeed: Colors.blue));
```

> **Ambient themes are not auto-detected.** An ambient `FTheme` is **not**
> picked up: forui 0.27 exposes no nullable ambient lookup (`FTheme.of` always
> returns a non-null neutral fallback), so "ambient theme" can't be told apart
> from "no theme". An ambient Material `Theme.of(context)` is **not** bridged
> either, so a `MaterialApp`'s default theme can't silently win. Pass
> `materialTheme: Theme.of(context)` explicitly if you want the bridge.

## ⟶ Saved addresses & callbacks

Saved addresses are **host-owned**. The picker renders `config.savedAddresses`
and reports intent via callbacks — it never persists anything itself.

```dart
AddressPickerConfig(
  savedAddresses: mySavedAddresses,                 // your store
  onShareAddress: (a) => shareSheet(a),
  onEditAddress: (a) => openEditor(a),
  onDeleteAddress: (a) async {
    final ok = await confirmDialog(a);
    if (ok) myStore.remove(a.id);                   // you delete
    return ok;                                      // picker drops the row
  },
  onRequestFromFriend: () => openWhatsApp(),
  onPickContact: () async => (name: 'Riya', phone: '9123456789'),
);
```

Picking a saved address returns immediately with `isSaved == true` and
`savedAddressId` set. Receiver contacts and "request from friend" are
host-driven via `onPickContact` / `onRequestFromFriend`.

## ⟶ Result model

```dart
class SelectedAddress {
  final StructuredAddress address;  // displayName, latLng, street, city, …
  final AddressDetails? details;    // keyed values (null if showDetailScreen: false)
  final String? label;              // "Home"  (resolved chip name)
  final AddressLabelType? labelType;// home | work | other | custom
  final Receiver? receiver;         // name, phone, dialCode
  final String? savedAddressId;     // non-null when picked from saved
  bool get isSaved;                 // savedAddressId != null
}
```

`SelectedAddress`, `SavedAddress`, `AddressDetails`, `Receiver`, and
`StructuredAddress` all provide `toJson` / `fromJson` for local persistence.

## ⟶ Geocoding providers

- **Photon (default)** — free [Komoot Photon](https://photon.komoot.io)
  (OpenStreetMap data, no API key). Used for forward search and reverse
  geocoding when no key/service is configured.
- **Google** — set `googleMapsApiKey` to use the **Places API (New)** for
  autocomplete and the **Geocoding API** for forward/reverse, with automatic
  silent fallback to Photon on any failure.
- **Custom** — pass a `geocodingService` implementing `GeocodingService`
  (wins over the key; you own its lifecycle).

> `GooglePlacesService.reverse` returns `null` for `ZERO_RESULTS` (a valid
> "no address here") but **throws** on any other non-OK status
> (`REQUEST_DENIED`, `OVER_QUERY_LIMIT`, …) so the Photon fallback runs. The
> API key **and** the query text (`address` / `latlng` / `input`) are stripped
> from the URI of every thrown exception — including transport-level
> `ClientException`s raised by `package:http` itself — so neither the key nor
> user input can leak via a logged `toString()`.

### API key security & privacy

- **Restrict your key.** Keys shipped inside an app binary are extractable, so
  a leaked `toString()` is not the only exposure — treat the key as public and
  restrict it at the Google Cloud console:
  - **Android** — restrict by app (package name + SHA-1 signing certificate).
  - **iOS** — restrict by bundle id.
  - **API restriction** — allow only **Places API (New)** and **Geocoding API**.
  - For stronger control, proxy Google requests through your own backend and
    pass a custom `geocodingService` instead of `googleMapsApiKey`.
- **Privacy.** Whatever the user types and the coordinates they pan to are sent
  to the configured geocoder — **Komoot Photon** (komoot/OpenStreetMap) by
  default, or **Google** when `googleMapsApiKey` is set. Disclose this in your
  app's privacy policy.

### OSM tile usage policy

The OpenStreetMap renderer uses the public tile servers, which are **not free
for unlimited use**. You **must** set `osmUserAgentPackageName` to your own app
identifier, and keep the OSM attribution visible:

```dart
AddressPickerConfig(osmUserAgentPackageName: 'com.yourcompany.yourapp');
```

See the [OSM Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles).

## ⟶ Localization

There is no `intl` / ARB dependency. Every user-visible string is a field on
`AddressPickerStrings`; localize by passing a translated instance. Interpolated
copy (distance, label names, required-field messages) is exposed as functions.

Fill it from your host app's generated localizations:

```dart
// AppLocalizations from your own flutter_gen / gen_l10n setup.
final l10n = AppLocalizations.of(context)!;

showAddressPicker(
  context,
  config: AddressPickerConfig(
    strings: AddressPickerStrings(
      homeTitle: l10n.pickerHomeTitle,
      searchHint: l10n.pickerSearchHint,
      confirmLocation: l10n.pickerConfirm,
      saveAddress: l10n.pickerSave,
      distance: (km) => km < 1
          ? l10n.distanceMeters((km * 1000).round())
          : l10n.distanceKm(km.toStringAsFixed(1)),
    ),
    // Match the geocoder language to the UI language:
    searchLanguage: Localizations.localeOf(context).languageCode,
  ),
);
```

**RTL** is handled automatically: the picker uses direction-aware widgets
(`PositionedDirectional`, logical padding), so an Arabic/Hebrew `Directionality`
(from your `MaterialApp` locale) lays the UI out right-to-left with no extra
config.

## ⟶ Platform Setup

### Google Maps renderer

When using `AddressPickerMapProvider.googleMaps`, follow the official
[`google_maps_flutter` setup](https://pub.dev/packages/google_maps_flutter#platform-setup)
for every target platform and add a restricted API key to the host app.
`googleMapsApiKey` is the optional REST key for Places/Geocoding — it does not
replace the platform SDK configuration.

### Location permissions (geolocator)

**Android** — `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

**iOS** — `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to find nearby addresses.</string>
```

**macOS** — `*.entitlements`:

```xml
<key>com.apple.security.personal-information.location</key>
<true/>
```

**Web** — no setup needed; uses the browser Geolocation API.

---

## ⟶ Migrating from 0.1.x

0.2.0 is a **breaking redesign** (new home → map-pin → details flow).

**Removed**

- **Recent addresses** — the entire feature is gone: `maxRecentAddresses`,
  `RecentAddressesService`, the recents hook/widgets, and locally persisted
  picks. Saved addresses (host-owned) replace them.
- The standalone **search screen** and the **modal detail sheet** — the flow is
  now three full-screen pages: `HomeScreen`, `MapPinScreen`, `DetailsScreen`
  (`MapConfirmScreen` / `SearchScreen` are removed).

**Renamed / moved** (loose config strings now live on `AddressPickerStrings`)

| 0.1.x (`AddressPickerConfig`) | 0.2.0                                     |
| ----------------------------- | ----------------------------------------- |
| `searchHint`                  | `strings.searchHint`                      |
| `detailSheetTitle`            | `strings.detailsTitle`                    |
| `detailSheetSubtitle`         | `strings.detailSheetSubtitle`             |
| `saveButtonLabel`             | `strings.saveAddress`                     |

**Changed**

- **`AddressFieldSpec`** — `label` is now **nullable**; a null label resolves
  at render time from `AddressPickerStrings` by `key`. The **default field set**
  changed from `apt, floor, deliveryNotes` to
  `houseAndFloor, buildingAndBlock, landmarkAndArea`.
- **`labelOptions`** is a `List<AddressLabelType>` (enum), not strings.
- **`GooglePlacesService.reverse`** now **throws** on non-OK statuses (except
  `ZERO_RESULTS` → `null`) instead of returning `null`, so the fallback runs.
- **`resolveTheme`** no longer bridges the ambient Material `Theme.of(context)`
  — pass `materialTheme:` explicitly (see [Theming](#-theming)).

**Added**

- Host-owned **saved addresses** + callbacks (`onShareAddress`,
  `onEditAddress`, `onDeleteAddress`, `onRequestFromFriend`, `onPickContact`).
- **Receiver** details, label chips, `AddressPickerStrings`, `showPinTooltip`,
  `showReceiverDetails`, `dialCode`, `requestFromFriendIcon`.
- `SelectedAddress` now carries `label`, `labelType`, `receiver`, and
  `savedAddressId` / `isSaved`.

---

<div align="center">

**Kryonex Labs** · MIT License

_Geocoding by [Komoot Photon](https://photon.komoot.io) · OpenStreetMap data_

</div>
