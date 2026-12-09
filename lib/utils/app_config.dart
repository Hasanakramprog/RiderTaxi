import 'package:flutter/foundation.dart';

/// Controls how Pickup / Drop-off / Stop search queries external providers.
///
/// Switch between Option C (`freeFirstWithGoogleFallback`) and Option A
/// (`googlePlacesDirect`) with a single line change here.
enum SearchProviderMode {
  /// Option C: Local Recent Places ($0) -> Free OpenStreetMap Photon ($0)
  /// -> explicit "Search with Google" fallback button (daily capped).
  freeFirstWithGoogleFallback,

  /// Option A: Local Recent Places ($0) -> Google Places API (New) directly
  /// with Session Token, debounce, and daily cap.
  googlePlacesDirect,
}

/// Centralized application configuration loaded from environment variables (.env).
class AppConfig {
  /// Active location search strategy (Option A: fast Morocco Google Places
  /// with Session Token, lazy details, Recent Places $0, and daily cap).
  static const SearchProviderMode searchProviderMode =
      SearchProviderMode.googlePlacesDirect;

  /// Hard per-user daily cap on Google Places search sessions (protects billing).
  static const int dailyGoogleSearchLimit = 10;

  /// ISO-3166-1 alpha-2 country code used to restrict location search results
  /// strictly to Morocco (applies to both OpenStreetMap Nominatim & Google Places).
  static const String searchCountryCode = 'ma';

  /// Google Maps API Key loaded via `--dart-define` or `--dart-define-from-file=.env`
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  /// Helper to verify if the Google Maps API key has been injected.
  static bool get hasGoogleMapsApiKey => googleMapsApiKey.isNotEmpty;

  /// Log configuration status for debugging
  static void logConfigStatus() {
    if (kDebugMode) {
      if (googleMapsApiKey.isEmpty) {
        debugPrint(
          '⚠️ [AppConfig] GOOGLE_MAPS_API_KEY is not set.\n'
          '   To provide it, pass --dart-define-from-file=.env when running the app.',
        );
      } else {
        debugPrint('✅ [AppConfig] GOOGLE_MAPS_API_KEY loaded successfully.');
      }
    }
  }
}
