import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Origin of a location search suggestion.
enum PlaceSource {
  recent,
  photon,
  google,
}

/// Lightweight search suggestion shared across Recent Places ($0),
/// OpenStreetMap Photon ($0), and Google Places API (New).
///
/// For [PlaceSource.recent] and [PlaceSource.photon], [coordinates] is already
/// populated (zero extra detail requests needed).
/// For [PlaceSource.google], [coordinates] is `null` until the user taps the
/// suggestion, at which point a single Place Details (location-only) call runs.
class PlaceSuggestion {
  final String id;
  final String mainText;
  final String secondaryText;
  final String fullAddress;
  final LatLng? coordinates;
  final PlaceSource source;

  const PlaceSuggestion({
    required this.id,
    required this.mainText,
    required this.secondaryText,
    required this.fullAddress,
    this.coordinates,
    required this.source,
  });
}
