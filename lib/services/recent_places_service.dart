import 'dart:convert';
import 'dart:math' show cos, sqrt, asin;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/location_model.dart';
import '../utils/app_config.dart';

/// Persists the rider's recent locations ($0 repeat lookups) and tracks the
/// per-user daily Google Places search cap via [SharedPreferences].
class RecentPlacesService {
  static const String _recentPlacesKey = 'rider_recent_places_v1';
  static const String _googleSearchCountPrefix = 'rider_google_search_count_';
  static const int _maxRecentPlaces = 10;

  /// Returns up to [_maxRecentPlaces] recently used locations, newest first.
  Future<List<LocationModel>> getRecentPlaces() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentPlacesKey);
      if (raw == null || raw.isEmpty) return [];

      final decoded = json.decode(raw) as List<dynamic>;
      final results = <LocationModel>[];

      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final lat = (item['lat'] as num?)?.toDouble();
        final lng = (item['lng'] as num?)?.toDouble();
        final address = item['address'] as String?;
        if (lat == null || lng == null || address == null || address.isEmpty) {
          continue;
        }
        results.add(
          LocationModel(
            coordinates: LatLng(lat, lng),
            address: address,
            name: (item['name'] as String?) ?? address.split(',').first.trim(),
            placeId: (item['placeId'] as String?) ?? 'recent_${lat}_$lng',
          ),
        );
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  /// Saves [place] to the top of Recent Places, deduplicating by placeId or
  /// within ~50 meters so the list stays clean and compact.
  Future<void> saveRecentPlace(LocationModel place) async {
    try {
      if (place.address.trim().isEmpty || place.address == 'Moving...') return;

      final existing = await getRecentPlaces();
      final filtered = existing.where((item) {
        final sameId =
            place.placeId.isNotEmpty &&
            !place.placeId.startsWith('drag_') &&
            item.placeId == place.placeId;
        final sameSpot = _distanceKm(item.coordinates, place.coordinates) < 0.05;
        return !sameId && !sameSpot;
      }).toList();

      final updated = [place, ...filtered].take(_maxRecentPlaces).toList();
      final encoded = json.encode(
        updated
            .map(
              (p) => {
                'placeId': p.placeId,
                'name': p.name,
                'address': p.address,
                'lat': p.coordinates.latitude,
                'lng': p.coordinates.longitude,
              },
            )
            .toList(),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_recentPlacesKey, encoded);
    } catch (_) {
      // Non-fatal local persistence failure
    }
  }

  /// Returns how many Google Places fallback searches this user has left today.
  Future<int> getRemainingGoogleSearchesToday() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final used = prefs.getInt(_todayCounterKey()) ?? 0;
      final remaining = AppConfig.dailyGoogleSearchLimit - used;
      return remaining > 0 ? remaining : 0;
    } catch (_) {
      return 0;
    }
  }

  /// Increments today's Google Places search count by 1 and returns remaining.
  Future<int> recordGoogleSearchUsed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _todayCounterKey();
      final used = (prefs.getInt(key) ?? 0) + 1;
      await prefs.setInt(key, used);

      // Clean up stale day keys so SharedPreferences stays tidy
      for (final k in prefs.getKeys()) {
        if (k.startsWith(_googleSearchCountPrefix) && k != key) {
          await prefs.remove(k);
        }
      }

      final remaining = AppConfig.dailyGoogleSearchLimit - used;
      return remaining > 0 ? remaining : 0;
    } catch (_) {
      return 0;
    }
  }

  String _todayCounterKey() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$_googleSearchCountPrefix$y-$m-$d';
  }

  double _distanceKm(LatLng a, LatLng b) {
    const p = 0.017453292519943295; // pi / 180
    final d =
        0.5 -
        cos((b.latitude - a.latitude) * p) / 2 +
        cos(a.latitude * p) *
            cos(b.latitude * p) *
            (1 - cos((b.longitude - a.longitude) * p)) /
            2;
    return 12742 * asin(sqrt(d));
  }
}
