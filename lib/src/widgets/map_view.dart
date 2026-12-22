import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:forui/forui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as google_maps;
import 'package:latlong2/latlong.dart';

import '../theme/picker_theme.dart';

/// Inverts + lightens OSM tiles to emulate a dark basemap.
const ColorFilter kDarkTileFilter = ColorFilter.matrix(<double>[
  -1, 0, 0, 0, 255, //
  0, -1, 0, 0, 255, //
  0, 0, -1, 0, 255, //
  0, 0, 0, 1, 0,
]);

/// Renders the base map (OpenStreetMap via `flutter_map` or Google Maps),
/// shared by the map-pin screen (interactive) and the detail screen's preview
/// (non-interactive). The centre pin, tooltip and FAB are layered by callers.
///
/// When [interactive] is `false` all gestures are disabled so the widget reads
/// as a static preview.
class MapView extends StatelessWidget {
  const MapView({
    super.key,
    required this.config,
    required this.center,
    required this.useDarkTiles,
    required this.theme,
    this.interactive = true,
    this.mapController,
    this.onOsmTap,
    this.onPositionChanged,
    this.onMapCreated,
    this.onCameraMove,
    this.onCameraIdle,
    this.googleBottomPadding = 0,
  });

  final AddressPickerConfig config;
  final LatLng center;
  final bool useDarkTiles;

  /// Resolved ForUI theme for the picker. Passed explicitly rather than read via
  /// the ambient `context.theme` so the attribution chip always draws from the
  /// resolved theme, independent of any ambient [FTheme] lookup.
  final FThemeData theme;

  final bool interactive;

  /// External controller for the OSM map (needed when the caller drives camera
  /// moves). Optional for a static preview.
  final MapController? mapController;

  final void Function(TapPosition, LatLng)? onOsmTap;
  final void Function(MapCamera, bool)? onPositionChanged;
  final void Function(google_maps.GoogleMapController)? onMapCreated;
  final void Function(google_maps.CameraPosition)? onCameraMove;
  final VoidCallback? onCameraIdle;
  final double googleBottomPadding;

  @override
  Widget build(BuildContext context) {
    switch (config.mapProvider) {
      case AddressPickerMapProvider.openStreetMap:
        return FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: config.mapZoom,
            interactionOptions: interactive
                ? const InteractionOptions()
                : const InteractionOptions(flags: InteractiveFlag.none),
            onTap: interactive ? onOsmTap : null,
            onPositionChanged: interactive ? onPositionChanged : null,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: config.osmUserAgentPackageName,
              tileProvider: NetworkTileProvider(
                cachingProvider: const DisabledMapCachingProvider(),
              ),
              tileBuilder: useDarkTiles
                  ? (context, tile, _) =>
                        ColorFiltered(colorFilter: kDarkTileFilter, child: tile)
                  : null,
            ),
            if (config.attributionStyle != null)
              _attribution(context, config.attributionStyle!),
          ],
        );
      case AddressPickerMapProvider.googleMaps:
        final map = google_maps.GoogleMap(
          initialCameraPosition: google_maps.CameraPosition(
            target: google_maps.LatLng(center.latitude, center.longitude),
            zoom: config.mapZoom,
          ),
          onMapCreated: onMapCreated,
          onTap: interactive && onOsmTap != null
              ? (latLng) => onOsmTap!(
                  const TapPosition(Offset.zero, Offset.zero),
                  LatLng(latLng.latitude, latLng.longitude),
                )
              : null,
          onCameraMove: interactive ? onCameraMove : null,
          onCameraIdle: interactive ? onCameraIdle : null,
          mapToolbarEnabled: false,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: interactive,
          zoomGesturesEnabled: interactive,
          scrollGesturesEnabled: interactive,
          rotateGesturesEnabled: interactive,
          tiltGesturesEnabled: interactive,
          padding: EdgeInsets.only(bottom: googleBottomPadding),
        );
        return interactive ? map : IgnorePointer(child: map);
    }
  }

  // Renders [attribution.text] verbatim. We deliberately avoid flutter_map's
  // SimpleAttributionWidget here: it prepends 'flutter_map | © ', which with the
  // OSM text's own leading '©' produced a doubled '© ©'. This keeps exactly the
  // one '©' already in the attribution text.
  Widget _attribution(
    BuildContext context,
    AddressPickerAttribution attribution,
  ) {
    final colors = theme.colors;
    final alignment =
        attribution.alignment == MapAttributionAlignment.bottomRight
        ? AlignmentDirectional.bottomEnd
        : AlignmentDirectional.bottomStart;
    return Align(
      alignment: alignment,
      child: Container(
        // Cap the width so the chip can't sprawl across the map at large text
        // scales; the label then wraps to 2 lines and ellipsizes.
        constraints: const BoxConstraints(maxWidth: 240),
        color:
            attribution.backgroundColor ??
            colors.background.withValues(alpha: 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Semantics(
          label: attribution.text,
          child: ExcludeSemantics(
            child: Text(
              attribution.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  attribution.textStyle ??
                  theme.typography.body.xs.copyWith(
                    color: colors.mutedForeground,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
