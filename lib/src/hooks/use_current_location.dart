import 'package:flutter/foundation.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/address_picker_strings.dart';

/// Why a current-location fetch failed. The screen maps this to a localized
/// message from [AddressPickerStrings] — the hook stays copy-free.
enum LocationError {
  /// Device location services are turned off.
  serviceDisabled,

  /// The user denied the permission prompt this time.
  permissionDenied,

  /// The user denied permanently; only Settings can re-grant.
  permissionDeniedForever,

  /// Any other failure (no fix, hardware error, timeout, …).
  failed,
}

/// Maps a [LocationError] to its localized message from [AddressPickerStrings].
extension LocationErrorMessage on LocationError {
  String message(AddressPickerStrings strings) => switch (this) {
    LocationError.serviceDisabled => strings.locationServiceDisabled,
    LocationError.permissionDenied => strings.locationPermissionDenied,
    LocationError.permissionDeniedForever =>
      strings.locationPermissionDeniedForever,
    LocationError.failed => strings.locationUnavailable,
  };
}

/// State returned by [useCurrentLocation].
class CurrentLocationState {
  const CurrentLocationState({
    this.location,
    required this.isLoading,
    this.error,
    required this.fetch,
  });

  /// The device's current location, or null if not yet resolved.
  final LatLng? location;

  /// Whether a location request is in progress.
  final bool isLoading;

  /// Error code if the last location fetch failed.
  final LocationError? error;

  /// Trigger a one-shot location fetch. Returns the resolved location and
  /// error directly so callers can react without waiting for a rebuild
  /// (the snapshot they captured at build time is stale by the time the
  /// future completes).
  final Future<({LatLng? location, LocationError? error})> Function() fetch;
}

/// A hook that provides one-shot current location via [Geolocator].
///
/// Does **not** auto-fetch on mount — call [CurrentLocationState.fetch]
/// explicitly when the user taps "Use current location".
///
/// Handles permission checks and provides clear error messages for
/// each failure mode (service disabled, permission denied, etc.).
CurrentLocationState useCurrentLocation() {
  final location = useState<LatLng?>(null);
  final isLoading = useState(false);
  final error = useState<LocationError?>(null);
  // A hook has no BuildContext, so track liveness with a ref flipped on dispose.
  final mounted = useRef(true);
  useEffect(
    () =>
        () => mounted.value = false,
    const [],
  );

  Future<({LatLng? location, LocationError? error})> fetch() async {
    if (mounted.value) {
      isLoading.value = true;
      error.value = null;
    }

    if (kDebugMode) debugPrint('[AddressPicker] Fetching current location…');

    // Records the failure in hook state (guarded) and returns the code so the
    // caller can react immediately without waiting for a rebuild.
    LocationError fail(LocationError code) {
      if (mounted.value) {
        error.value = code;
        isLoading.value = false;
      }
      return code;
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (kDebugMode) {
          debugPrint('[AddressPicker] Location services disabled.');
        }
        return (location: null, error: fail(LocationError.serviceDisabled));
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (kDebugMode) {
          debugPrint(
            '[AddressPicker] Location permission requested: $permission',
          );
        }
        if (permission == LocationPermission.denied) {
          if (kDebugMode) {
            debugPrint('[AddressPicker] Location permission denied.');
          }
          return (location: null, error: fail(LocationError.permissionDenied));
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (kDebugMode) {
          debugPrint('[AddressPicker] Location permission permanently denied.');
        }
        return (
          location: null,
          error: fail(LocationError.permissionDeniedForever),
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final resolved = LatLng(position.latitude, position.longitude);
      if (mounted.value) {
        location.value = resolved;
        isLoading.value = false;
      }
      return (location: resolved, error: null);
    } catch (e) {
      if (kDebugMode) debugPrint('[AddressPicker] Error fetching location: $e');
      return (location: null, error: fail(LocationError.failed));
    }
  }

  return CurrentLocationState(
    location: location.value,
    isLoading: isLoading.value,
    error: error.value,
    fetch: fetch,
  );
}

/// Resolves the device location **only if permission is already granted**, never
/// prompting the user. Returns `null` until (and unless) a location is known.
///
/// Used to show distances on the home screen without triggering an unsolicited
/// permission dialog the moment the picker opens.
LatLng? useKnownLocation() {
  final location = useState<LatLng?>(null);

  useEffect(() {
    var cancelled = false;
    () async {
      try {
        if (!await Geolocator.isLocationServiceEnabled()) return;
        final permission = await Geolocator.checkPermission();
        if (permission != LocationPermission.always &&
            permission != LocationPermission.whileInUse) {
          return;
        }
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
        if (cancelled) return;
        location.value = LatLng(position.latitude, position.longitude);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[AddressPicker] useKnownLocation error: $e');
        }
      }
    }();
    return () => cancelled = true;
  }, const []);

  return location.value;
}
