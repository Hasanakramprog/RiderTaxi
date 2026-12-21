import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/location_model.dart';
import '../models/place_suggestion.dart';
import '../utils/app_config.dart';

class LocationService {
  final String _googleApiKey = AppConfig.googleMapsApiKey;

  // Session-level caches to eliminate duplicate network requests ($0 repeat hits)
  static final Map<String, List<PlaceSuggestion>> _photonCache = {};
  static final Map<String, List<PlaceSuggestion>> _googleAutocompleteCache = {};
  static final Map<String, LatLng> _placeCoordinatesCache = {};
  static DateTime? _lastNominatimCallAt;

  // Get the current user location with timeout and fallback
  Future<Position?> getCurrentLocation() async {
    try {
      print('🗺️ Getting current location with geolocator...');

      // STEP 1: Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('🗺️ Location services are disabled');
        return Future.error('Location services are disabled.');
      }

      // STEP 2: Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('🗺️ Location permissions are denied');
          return Future.error('Location permissions are denied');
        }
      }

      // STEP 3: Check for permanent denial
      if (permission == LocationPermission.deniedForever) {
        print('🗺️ Location permissions are permanently denied');
        return Future.error('Location permissions are permanently denied.');
      }

      // STEP 4: Get current position with TIMEOUT (10 seconds)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10), // ⏱️ KEY: 10 second timeout
      );

      print(
        '🗺️ Current location obtained: ${position.latitude}, ${position.longitude}',
      );
      return position;
    } on TimeoutException catch (e) {
      // ⚡ CRITICAL: Timeout fallback
      print('🗺️ Location timeout: $e - trying last known position...');
      return await _tryLastKnownPosition();
    } on LocationServiceDisabledException {
      print('🗺️ Location services are disabled');
      return Future.error('Location services are disabled.');
    } on PermissionDeniedException {
      print('🗺️ Location permissions denied');
      return Future.error('Location permissions are denied');
    } catch (e) {
      // ⚡ CRITICAL: Generic error fallback
      print('🗺️ Error getting location: $e');
      return await _tryLastKnownPosition();
    }
  }

  // Fallback to last known position
  Future<Position?> _tryLastKnownPosition() async {
    try {
      Position? lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        print(
          '🗺️ Using last known position: ${lastKnown.latitude}, ${lastKnown.longitude}',
        );
        return lastKnown;
      } else {
        print('🗺️ No last known position available');
        return Future.error('Unable to get location');
      }
    } catch (e) {
      print('🗺️ Could not get last known position: $e');
      return Future.error('Unable to get location');
    }
  }

  // Get address from latitude and longitude
  Future<String> getAddressFromLatLng(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await Geocoding().placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return '${place.street}, ${place.locality}, ${place.administrativeArea}';
      }
      return 'Unknown location';
    } catch (e) {
      print('Error getting address: $e');
      return 'Error getting address';
    }
  }

  /// Free-first location search ($0.00) powered by OpenStreetMap Nominatim
  /// (primary — fast & reliable) with Komoot Photon as secondary fallback.
  ///
  /// Returns [PlaceSuggestion] entries with [PlaceSuggestion.coordinates]
  /// already populated so tapping a result requires ZERO follow-up API calls.
  Future<List<PlaceSuggestion>> searchPhoton(
    String query, {
    LatLng? biasCenter,
    int limit = 6,
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.length < 3) return [];

    final cacheKey =
        '$normalized|${biasCenter?.latitude.toStringAsFixed(2) ?? ''},${biasCenter?.longitude.toStringAsFixed(2) ?? ''}';
    if (_photonCache.containsKey(cacheKey)) {
      return _photonCache[cacheKey]!;
    }

    // 1. Primary free provider: OpenStreetMap Nominatim ($0.00)
    final nominatimResults = await _searchNominatim(
      query,
      biasCenter: biasCenter,
      limit: limit,
    );
    if (nominatimResults.isNotEmpty) {
      _photonCache[cacheKey] = nominatimResults;
      return nominatimResults;
    }

    // 2. Secondary free fallback: Komoot Photon ($0.00)
    try {
      final params = <String, String>{
        'q': query.trim(),
        'limit': '$limit',
      };
      if (biasCenter != null) {
        params['lat'] = biasCenter.latitude.toStringAsFixed(5);
        params['lon'] = biasCenter.longitude.toStringAsFixed(5);
      }

      final url = Uri.https('photon.komoot.io', '/api', params);
      final response = await http
          .get(
            url,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'TarikNaRider/1.0 (contact@tarikna.app)',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) {
        debugPrint('🗺️ Photon HTTP ${response.statusCode}');
        return [];
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final features = data['features'] as List? ?? [];
      final results = <PlaceSuggestion>[];
      final seenKeys = <String>{};

      for (final rawFeature in features) {
        if (rawFeature is! Map<String, dynamic>) continue;
        final geometry = rawFeature['geometry'] as Map<String, dynamic>?;
        final coords = geometry?['coordinates'] as List?;
        if (coords == null || coords.length < 2) continue;

        final lng = (coords[0] as num?)?.toDouble();
        final lat = (coords[1] as num?)?.toDouble();
        if (lat == null || lng == null) continue;

        final props = rawFeature['properties'] as Map<String, dynamic>? ?? {};
        final name = (props['name'] as String?)?.trim();
        final street = (props['street'] as String?)?.trim();
        final houseNumber = (props['housenumber'] as String?)?.trim();
        final district = (props['district'] as String?)?.trim();
        final city =
            (props['city'] as String?)?.trim() ??
            (props['town'] as String?)?.trim() ??
            (props['village'] as String?)?.trim();
        final state = (props['state'] as String?)?.trim();
        final country = (props['country'] as String?)?.trim();

        final streetLine = [
          if (street != null && street.isNotEmpty) street,
          if (houseNumber != null && houseNumber.isNotEmpty) houseNumber,
        ].join(' ');

        final mainText = (name != null && name.isNotEmpty)
            ? name
            : (streetLine.isNotEmpty
                ? streetLine
                : (city ?? state ?? country ?? 'Pinned location'));

        final secondaryParts = <String>[];
        for (final part in [streetLine, district, city, state, country]) {
          if (part != null &&
              part.isNotEmpty &&
              part != mainText &&
              !secondaryParts.contains(part)) {
            secondaryParts.add(part);
          }
        }
        final secondaryText = secondaryParts.join(', ');
        final fullAddress =
            secondaryText.isNotEmpty ? '$mainText, $secondaryText' : mainText;

        final dedupKey =
            '${fullAddress.toLowerCase()}|${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';
        if (!seenKeys.add(dedupKey)) continue;

        final osmId = props['osm_id']?.toString() ?? '${lat}_$lng';
        results.add(
          PlaceSuggestion(
            id: 'photon_$osmId',
            mainText: mainText,
            secondaryText: secondaryText,
            fullAddress: fullAddress,
            coordinates: LatLng(lat, lng),
            source: PlaceSource.photon,
          ),
        );
      }

      _photonCache[cacheKey] = results;
      return results;
    } catch (e) {
      debugPrint('🗺️ Photon search error: $e');
      return [];
    }
  }

  /// Free primary location search powered by OpenStreetMap Nominatim ($0.00),
  /// restricted to [AppConfig.searchCountryCode] (Morocco) and respecting
  /// Nominatim's 1 request/second fair-use policy.
  Future<List<PlaceSuggestion>> _searchNominatim(
    String query, {
    LatLng? biasCenter,
    int limit = 6,
  }) async {
    try {
      // Respect Nominatim's 1 req/sec rate limit so requests are never dropped
      if (_lastNominatimCallAt != null) {
        final elapsed = DateTime.now().difference(_lastNominatimCallAt!);
        if (elapsed.inMilliseconds < 1100) {
          await Future.delayed(
            Duration(milliseconds: 1100 - elapsed.inMilliseconds),
          );
        }
      }
      _lastNominatimCallAt = DateTime.now();

      final params = <String, String>{
        'q': query.trim(),
        'format': 'json',
        'addressdetails': '1',
        'countrycodes': AppConfig.searchCountryCode,
        'limit': '$limit',
      };
      if (biasCenter != null) {
        // Soft viewbox (~50 km around user) without bounded=1 so broader matches still return
        const delta = 0.45;
        final left = (biasCenter.longitude - delta).toStringAsFixed(5);
        final right = (biasCenter.longitude + delta).toStringAsFixed(5);
        final top = (biasCenter.latitude + delta).toStringAsFixed(5);
        final bottom = (biasCenter.latitude - delta).toStringAsFixed(5);
        params['viewbox'] = '$left,$top,$right,$bottom';
      }

      final url = Uri.https('nominatim.openstreetmap.org', '/search', params);
      final response = await http
          .get(
            url,
            headers: const {
              'Accept': 'application/json',
              'Accept-Language': 'fr,ar,en',
              'User-Agent': 'TarikNaRider/1.0 (contact@tarikna.app)',
            },
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        debugPrint('🗺️ Nominatim HTTP ${response.statusCode}');
        return [];
      }

      final items = json.decode(response.body) as List? ?? [];
      final results = <PlaceSuggestion>[];

      for (final raw in items) {
        if (raw is! Map<String, dynamic>) continue;
        final lat = double.tryParse(raw['lat']?.toString() ?? '');
        final lng = double.tryParse(raw['lon']?.toString() ?? '');
        if (lat == null || lng == null) continue;

        final displayName = (raw['display_name'] as String?)?.trim() ?? '';
        if (displayName.isEmpty) continue;

        final parts = displayName.split(',').map((s) => s.trim()).toList();
        final rawName = (raw['name'] as String?)?.trim();
        final mainText =
            (rawName != null && rawName.isNotEmpty) ? rawName : parts.first;
        final secondaryText = parts.length > 1
            ? parts.skip(1).take(3).join(', ')
            : '';

        final placeId = raw['place_id']?.toString() ?? '${lat}_$lng';
        results.add(
          PlaceSuggestion(
            id: 'osm_$placeId',
            mainText: mainText,
            secondaryText: secondaryText,
            fullAddress: displayName,
            coordinates: LatLng(lat, lng),
            source: PlaceSource.photon,
          ),
        );
      }

      return results;
    } catch (e) {
      debugPrint('🗺️ Nominatim search error: $e');
      return [];
    }
  }

  /// Google Places API (New) Autocomplete using a [sessionToken] and optional
  /// 40 km location bias.
  ///
  /// IMPORTANT: Never fetches Place Details inside autocomplete — coordinates
  /// are fetched lazily via [getGooglePlaceCoordinates] only when the user taps
  /// a suggestion (bundled into the same billing session).
  Future<List<PlaceSuggestion>> searchGoogleAutocomplete(
    String query, {
    required String sessionToken,
    LatLng? biasCenter,
    String languageCode = 'fr',
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.length < 3 || _googleApiKey.isEmpty) return [];

    final cacheKey =
        '$normalized|$languageCode|${biasCenter?.latitude.toStringAsFixed(2) ?? ''},${biasCenter?.longitude.toStringAsFixed(2) ?? ''}';
    if (_googleAutocompleteCache.containsKey(cacheKey)) {
      return _googleAutocompleteCache[cacheKey]!;
    }

    try {
      final url = Uri.parse(
        'https://places.googleapis.com/v1/places:autocomplete',
      );

      final body = <String, dynamic>{
        'input': query.trim(),
        'sessionToken': sessionToken,
        'languageCode': languageCode,
        'includedRegionCodes': [AppConfig.searchCountryCode.toUpperCase()],
      };
      if (biasCenter != null) {
        body['locationBias'] = {
          'circle': {
            'center': {
              'latitude': biasCenter.latitude,
              'longitude': biasCenter.longitude,
            },
            'radius': 40000.0,
          },
        };
      }

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'X-Goog-Api-Key': _googleApiKey,
            },
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        debugPrint(
          '🗺️ Google Autocomplete HTTP ${response.statusCode}: ${response.body}',
        );
        return [];
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final suggestions = data['suggestions'] as List? ?? [];
      final results = <PlaceSuggestion>[];

      for (var i = 0; i < suggestions.length && results.length < 5; i++) {
        final prediction =
            suggestions[i]['placePrediction'] as Map<String, dynamic>?;
        if (prediction == null) continue;

        final placeId = prediction['placeId'] as String?;
        if (placeId == null || placeId.isEmpty) continue;

        final fullAddress = (prediction['text']?['text'] as String?) ?? '';
        final mainText =
            (prediction['structuredFormat']?['mainText']?['text'] as String?) ??
            fullAddress;
        final secondaryText =
            (prediction['structuredFormat']?['secondaryText']?['text']
                as String?) ??
            '';

        results.add(
          PlaceSuggestion(
            id: placeId,
            mainText: mainText,
            secondaryText: secondaryText,
            fullAddress: fullAddress.isNotEmpty ? fullAddress : mainText,
            coordinates: _placeCoordinatesCache[placeId],
            source: PlaceSource.google,
          ),
        );
      }

      _googleAutocompleteCache[cacheKey] = results;
      return results;
    } catch (e) {
      debugPrint('🗺️ Google Autocomplete error: $e');
      return [];
    }
  }

  /// Lazily fetches coordinates for a single tapped Google [placeId], passing
  /// [sessionToken] and `X-Goog-FieldMask: location` (cheapest Essentials SKU).
  Future<LatLng?> getGooglePlaceCoordinates(
    String placeId, {
    required String sessionToken,
  }) async {
    if (_placeCoordinatesCache.containsKey(placeId)) {
      return _placeCoordinatesCache[placeId];
    }
    if (_googleApiKey.isEmpty) return null;

    try {
      final url = Uri.parse(
        'https://places.googleapis.com/v1/places/$placeId'
        '?sessionToken=${Uri.encodeQueryComponent(sessionToken)}',
      );

      final response = await http
          .get(
            url,
            headers: {
              'X-Goog-Api-Key': _googleApiKey,
              'X-Goog-FieldMask': 'location',
            },
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final location = data['location'] as Map<String, dynamic>?;

        if (location != null &&
            location['latitude'] != null &&
            location['longitude'] != null) {
          final latLng = LatLng(
            (location['latitude'] as num).toDouble(),
            (location['longitude'] as num).toDouble(),
          );
          _placeCoordinatesCache[placeId] = latLng;
          return latLng;
        }
      } else {
        debugPrint(
          '🗺️ Google Place Details HTTP ${response.statusCode}: ${response.body}',
        );
      }

      return null;
    } catch (e) {
      debugPrint('🗺️ Error getting place coordinates: $e');
      return null;
    }
  }

  /// Legacy compatibility wrapper — now backed by free Photon search so no
  /// caller can accidentally trigger 6 Google Places calls per keystroke.
  Future<List<LocationModel>> searchPlaces(String query) async {
    final suggestions = await searchPhoton(query);
    return suggestions
        .where((s) => s.coordinates != null)
        .map(
          (s) => LocationModel(
            coordinates: s.coordinates!,
            address: s.fullAddress,
            name: s.mainText,
            placeId: s.id,
          ),
        )
        .toList();
  }
}
