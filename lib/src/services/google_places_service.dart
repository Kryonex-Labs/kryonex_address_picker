import 'dart:convert';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;

import '../models/geocoding_result.dart';
import '../models/place_prediction.dart';
import '../models/structured_address.dart';
import 'geocoding_service.dart';

/// Geocoding via the **Places API (New)** for autocomplete and the
/// **Google Geocoding API** for forward and reverse geocoding.
///
/// Requires a valid Google Maps API key with both APIs enabled:
/// - **Places API (New)**: `places-backend.googleapis.com`
/// - **Geocoding API**: `geocoding-backend.googleapis.com`
///
/// See:
/// - https://developers.google.com/maps/documentation/places/web-service/autocomplete
/// - https://developers.google.com/maps/documentation/geocoding/overview
class GooglePlacesService implements GeocodingService {
  GooglePlacesService({required this.apiKey, http.Client? client})
    : _client = client ?? http.Client(),
      _sessionToken = _generateSessionToken();

  /// Google Maps API key.
  final String apiKey;

  final http.Client _client;

  /// Current session token. Auto-reset after [placeDetails] is called.
  String _sessionToken;

  static const _geocodingBaseUrl =
      'https://maps.googleapis.com/maps/api/geocode/json';
  static const _autocompleteUrl =
      'https://places.googleapis.com/v1/places:autocomplete';
  static const _placesBaseUrl = 'https://places.googleapis.com/v1/places';

  /// Per-request network timeout. A [TimeoutException] propagates like any
  /// other failure so the Photon fallback (when configured) runs.
  static const _timeout = Duration(seconds: 10);

  // ─── Autocomplete ──────────────────────────────────────────────────────────

  @override
  bool get supportsAutocomplete => true;

  @override
  Future<List<PlacePrediction>> autocomplete(
    String input, {
    String? lang,
    int limit = 5,
  }) async {
    if (input.trim().isEmpty) return [];

    try {
      final body = <String, dynamic>{
        'input': input,
        'sessionToken': _sessionToken,
      };
      if (lang != null && lang.isNotEmpty) {
        body['languageCode'] = lang;
      }

      final uri = Uri.parse(_autocompleteUrl);
      final response = await _post(
        uri,
        headers: {'X-Goog-Api-Key': apiKey, 'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode != 200) {
        throw http.ClientException(
          'Places API autocomplete returned ${response.statusCode}',
          _sanitize(uri),
        );
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final suggestions =
          (data['suggestions'] as List<dynamic>?) ?? <dynamic>[];

      // Parse defensively: a single malformed suggestion is skipped rather than
      // failing (and dropping) the whole list.
      final out = <PlacePrediction>[];
      for (final s in suggestions) {
        if (out.length >= limit) break;
        try {
          if (s is! Map<String, dynamic>) continue;
          final pred = s['placePrediction'];
          if (pred is! Map<String, dynamic>) continue;
          final placeId = pred['placeId'];
          if (placeId is! String) continue;
          final mainText =
              (pred['structuredFormat'] as Map<String, dynamic>?)?['mainText']
                  as Map<String, dynamic>?;
          final secondaryText =
              (pred['structuredFormat']
                      as Map<String, dynamic>?)?['secondaryText']
                  as Map<String, dynamic>?;
          final fullText =
              (pred['text'] as Map<String, dynamic>?)?['text'] as String? ?? '';
          out.add(
            PlacePrediction(
              placeId: placeId,
              mainText: mainText?['text'] as String? ?? fullText,
              secondaryText: secondaryText?['text'] as String? ?? '',
              fullText: fullText,
            ),
          );
        } catch (e) {
          if (kDebugMode) {
            debugPrint('[AddressPicker] skipped malformed suggestion: ${e.runtimeType}');
          }
        }
      }
      return out;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[AddressPicker] GooglePlaces.autocomplete error: ${e.runtimeType}',
        );
      }
      rethrow;
    }
  }

  @override
  Future<GeocodingResult?> placeDetails(String placeId) async {
    try {
      final uri = Uri.parse('$_placesBaseUrl/${Uri.encodeComponent(placeId)}')
          .replace(queryParameters: {'sessionToken': _sessionToken});

      final response = await _get(
        uri,
        headers: {
          'X-Goog-Api-Key': apiKey,
          'X-Goog-FieldMask':
              'id,displayName,formattedAddress,location,addressComponents',
        },
      );

      // Always reset session token after a placeDetails call (success or error).
      _sessionToken = _generateSessionToken();

      if (response.statusCode != 200) {
        throw http.ClientException(
          'Places API placeDetails returned ${response.statusCode}',
          _sanitize(uri),
        );
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      return GeocodingResult.fromGooglePlaceDetails(data);
    } catch (e) {
      // HTTP-level errors (non-200) are intentional — let them propagate so
      // callers can distinguish "request failed" from "parse error returned null".
      if (e is http.ClientException) rethrow;
      if (kDebugMode) {
        debugPrint(
          '[AddressPicker] GooglePlaces.placeDetails error: ${e.runtimeType}',
        );
      }
      return null;
    }
  }

  // ─── Forward geocoding (Google Geocoding API) ───────────────────────────────

  @override
  Future<List<GeocodingResult>> search(
    String query, {
    List<String>? countryCodes,
    String? lang,
    int limit = 5,
  }) async {
    if (query.trim().isEmpty) return [];

    try {
      final params = <String, String>{'address': query, 'key': apiKey};

      if (lang != null && lang.isNotEmpty) {
        params['language'] = lang;
      }

      if (countryCodes != null && countryCodes.isNotEmpty) {
        params['components'] = countryCodes
            .map((c) => 'country:${c.toUpperCase()}')
            .join('|');
      }

      final uri = Uri.parse(_geocodingBaseUrl).replace(queryParameters: params);

      final response = await _get(uri);

      if (response.statusCode != 200) {
        throw http.ClientException(
          'Google Geocoding API returned ${response.statusCode}',
          _sanitize(uri),
        );
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final status = data['status'] as String?;

      if (status != 'OK' && status != 'ZERO_RESULTS') {
        throw http.ClientException(
          'Google Geocoding API error: $status',
          _sanitize(uri),
        );
      }

      final results = (data['results'] as List<dynamic>?) ?? <dynamic>[];

      return results
          .take(limit)
          .map(
            (e) => GeocodingResult.fromGoogleResult(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AddressPicker] GooglePlaces.search error: ${e.runtimeType}');
      }
      rethrow;
    }
  }

  // ─── Reverse geocoding (Google Geocoding API) ───────────────────────────────

  @override
  Future<StructuredAddress?> reverse(double lat, double lon) async {
    try {
      final params = <String, String>{'latlng': '$lat,$lon', 'key': apiKey};

      final uri = Uri.parse(_geocodingBaseUrl).replace(queryParameters: params);

      final response = await _get(uri);
      if (response.statusCode != 200) {
        throw http.ClientException(
          'Google Geocoding API returned ${response.statusCode}',
          _sanitize(uri),
        );
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final status = data['status'] as String?;

      // ZERO_RESULTS is a valid "no address here" answer — return null so the
      // fallback is NOT triggered. Any other non-OK status is a real failure
      // (e.g. REQUEST_DENIED, OVER_QUERY_LIMIT) → throw so the fallback runs.
      if (status == 'ZERO_RESULTS') return null;
      if (status != 'OK') {
        throw http.ClientException(
          'Google Geocoding API error: $status',
          _sanitize(uri),
        );
      }

      final results = (data['results'] as List<dynamic>?) ?? <dynamic>[];
      if (results.isEmpty) return null;

      return GeocodingResult.fromGoogleResult(
        results.first as Map<String, dynamic>,
      ).toStructuredAddress();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AddressPicker] GooglePlaces.reverse error: ${e.runtimeType}');
      }
      rethrow;
    }
  }

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _client.close();
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  /// Performs a GET, applying the request [_timeout] and sanitising the URI of
  /// any transport-level [http.ClientException] (whose `toString` would
  /// otherwise embed the full URI, leaking the API key and the query text).
  Future<http.Response> _get(Uri uri, {Map<String, String>? headers}) =>
      _guard(uri, () => _client.get(uri, headers: headers));

  /// POST counterpart of [_get].
  Future<http.Response> _post(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) => _guard(uri, () => _client.post(uri, headers: headers, body: body));

  Future<http.Response> _guard(
    Uri uri,
    Future<http.Response> Function() send,
  ) async {
    try {
      return await send().timeout(_timeout);
    } on http.ClientException catch (e) {
      // Rebuild with a sanitised URI; the message itself is transport-level
      // ("Connection refused", …) and carries no secrets.
      throw http.ClientException(e.message, _sanitize(e.uri ?? uri));
    }
  }

  /// Returns [uri] with the sensitive query parameters (`key`, `address`,
  /// `latlng`, `input`) stripped, so neither the API key nor user-entered PII
  /// leaks into a thrown [http.ClientException]'s `toString`.
  static Uri _sanitize(Uri uri) {
    const sensitive = {'key', 'address', 'latlng', 'input'};
    if (!uri.queryParameters.keys.any(sensitive.contains)) return uri;
    final params = Map<String, String>.from(uri.queryParameters)
      ..removeWhere((k, _) => sensitive.contains(k));
    // Note: `replace(queryParameters: null)` keeps the existing query, so clear
    // it explicitly when nothing survives the strip.
    return params.isEmpty
        ? uri.replace(query: '')
        : uri.replace(queryParameters: params);
  }

  /// Generates a random UUID v4 string for use as a Places API session token.
  static String _generateSessionToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    // Set version 4 bits: version = 4 (0100xxxx), variant = 10xxxxxx.
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final b = bytes.map(hex).toList();
    return '${b[0]}${b[1]}${b[2]}${b[3]}-'
        '${b[4]}${b[5]}-'
        '${b[6]}${b[7]}-'
        '${b[8]}${b[9]}-'
        '${b[10]}${b[11]}${b[12]}${b[13]}${b[14]}${b[15]}';
  }
}
