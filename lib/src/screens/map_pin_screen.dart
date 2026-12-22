import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google_maps;
import 'package:latlong2/latlong.dart';

import '../hooks/use_current_location.dart';
import '../hooks/use_map_controller.dart';
import '../hooks/use_reverse_geocode.dart';
import '../models/structured_address.dart';
import '../theme/material_bridge.dart';
import '../theme/picker_material_theme.dart';
import '../theme/picker_theme.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/confirm_panel.dart';
import '../widgets/map_pin.dart';
import '../widgets/map_view.dart';
import '../widgets/picker_app_bar.dart';
import '../widgets/pin_tooltip.dart';
import '../widgets/search_field.dart';

/// Map-pin screen: a fixed centre pin over a draggable map, a search field that
/// routes back to the home screen (never out of the picker), a locate-me FAB and
/// a bottom confirm panel.
class MapPinScreen extends HookWidget {
  const MapPinScreen({
    super.key,
    required this.config,
    required this.initialAddress,
    required this.onConfirm,
    required this.onSearchTap,
    this.initialLatLng,
  });

  /// Picker configuration.
  final AddressPickerConfig config;

  /// Address to centre on initially. Null for add-new / current-location flows.
  final StructuredAddress? initialAddress;

  /// Explicit LatLng to place the pin at when [initialAddress] is null.
  final LatLng? initialLatLng;

  /// Called when the user confirms the pinned location.
  final ValueChanged<StructuredAddress> onConfirm;

  /// Called when the search field is tapped. The flow routes this back to Home
  /// (or pushes Home when the map is the root) — it never exits the picker.
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final strings = config.strings;
    final mapController = useMapController();
    final googleMapController = useRef<google_maps.GoogleMapController?>(null);

    final initialCenter =
        initialAddress?.latLng ??
        initialLatLng ??
        config.initialLocation ??
        const LatLng(37.7749, -122.4194); // Default: San Francisco.

    // Seed with the initial centre so the pin is pre-selected and the reverse
    // geocode fires immediately — no map interaction needed to confirm.
    final selectedLatLng = useState<LatLng?>(initialCenter);
    final debounce = useRef<Timer?>(null);
    final lastCenter = useRef<LatLng?>(null);
    useEffect(
      () =>
          () => debounce.value?.cancel(),
      const [],
    );

    final geocodingService = useMemoized(
      () => config.createGeocodingService(),
      [config],
    );
    useEffect(() {
      if (config.geocodingService != null) return null;
      return geocodingService.dispose;
    }, [geocodingService]);

    useEffect(() {
      return () => googleMapController.value?.dispose();
    }, const []);

    final reverseState = useReverseGeocode(
      selectedLatLng.value,
      service: geocodingService,
    );
    final locationState = useCurrentLocation();

    final displayAddress = reverseState.address ?? initialAddress;

    final theme = resolveTheme(
      context,
      forUiTheme: config.theme,
      materialTheme: config.materialTheme,
    );
    final colors = theme.colors;

    final useDarkTiles = switch (config.mapDarkMode) {
      MapDarkMode.auto => colors.brightness == Brightness.dark,
      MapDarkMode.light => false,
      MapDarkMode.dark => true,
    };

    final map = MapView(
      config: config,
      center: initialCenter,
      useDarkTiles: useDarkTiles,
      theme: theme,
      mapController: mapController,
      googleBottomPadding: 190,
      onOsmTap: (tapPosition, latLng) {
        debounce.value?.cancel();
        selectedLatLng.value = latLng;
        mapController.move(latLng, mapController.camera.zoom);
      },
      onPositionChanged: (camera, hasGesture) {
        if (!hasGesture) return;
        debounce.value?.cancel();
        debounce.value = Timer(const Duration(milliseconds: 350), () {
          selectedLatLng.value = camera.center;
        });
      },
      onMapCreated: (controller) => googleMapController.value = controller,
      onCameraMove: (pos) =>
          lastCenter.value = LatLng(pos.target.latitude, pos.target.longitude),
      onCameraIdle: () {
        final c = lastCenter.value;
        final ref = selectedLatLng.value ?? initialCenter;
        if (c != null &&
            ((c.latitude - ref.latitude).abs() > 1e-5 ||
                (c.longitude - ref.longitude).abs() > 1e-5)) {
          selectedLatLng.value = c;
        }
      },
    );

    Future<void> locateMe() async {
      if (locationState.isLoading) return;
      final result = await locationState.fetch();
      if (!context.mounted) return;
      if (result.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error!.message(config.strings))),
        );
        return;
      }
      final location = result.location;
      if (location == null) return;
      debounce.value?.cancel();
      selectedLatLng.value = location;
      switch (config.mapProvider) {
        case AddressPickerMapProvider.openStreetMap:
          mapController.move(location, config.mapZoom);
        case AddressPickerMapProvider.googleMaps:
          await googleMapController.value?.animateCamera(
            google_maps.CameraUpdate.newLatLngZoom(
              google_maps.LatLng(location.latitude, location.longitude),
              config.mapZoom,
            ),
          );
      }
    }

    final canConfirm = displayAddress != null && !reverseState.isLoading;

    return PickerThemeScope(
      theme: theme,
      hostMaterialTheme: config.theme == null ? config.materialTheme : null,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: PickerAppBar(
          title: strings.mapTitle,
          theme: theme,
          colors: colors,
          backSemanticLabel: strings.back,
          onBack: () => Navigator.of(context).pop(),
          backButtonStyle: config.backButtonStyle,
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: SearchField(
                  hint: strings.mapSearchHint,
                  colors: colors,
                  theme: theme,
                  clearSemanticLabel: strings.clearSearch,
                  readOnly: true,
                  onTap: onSearchTap,
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: map),
                    // Fixed centre pin + tooltip bubble.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (config.showPinTooltip)
                                PinTooltip(
                                  title: strings.pinTooltipTitle,
                                  subtitle: strings.pinTooltipSubtitle,
                                  theme: theme,
                                  colors: colors,
                                ),
                              const SizedBox(height: 6),
                              config.pinBuilder?.call(context) ??
                                  MapPin(
                                    color: colors.primary,
                                    semanticLabel: strings.pinSemanticLabel,
                                  ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: 16,
                      bottom: 16,
                      child: CircleIconButton(
                        colors: colors,
                        background: colors.background,
                        semanticLabel: strings.locateMe,
                        icon: FLucideIcons.locateFixed,
                        onPressed: locateMe,
                      ),
                    ),
                  ],
                ),
              ),
              ConfirmPanel(
                address: displayAddress,
                isLoading: reverseState.isLoading,
                strings: strings,
                theme: theme,
                colors: colors,
                confirmStyle: config.confirmButtonStyle,
                accent: config.sheetAccentColor ?? colors.primary,
                onConfirm: canConfirm ? () => onConfirm(displayAddress) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
