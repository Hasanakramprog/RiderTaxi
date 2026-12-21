import 'dart:async';
import 'dart:math' show Random;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../l10n/app_localizations.dart';
import '../models/location_model.dart';
import '../models/place_suggestion.dart';
import '../services/location_service.dart';
import '../services/recent_places_service.dart';
import '../theme/app_colors.dart';
import '../utils/app_config.dart';

/// Result returned when [LocationSearchSheet] closes.
class LocationSearchResult {
  final LocationModel? location;
  final bool useCurrentLocation;
  final bool chooseOnMap;

  const LocationSearchResult({
    this.location,
    this.useCurrentLocation = false,
    this.chooseOnMap = false,
  });
}

/// Low-cost Pickup / Drop-off / Stop search sheet.
///
/// Strategy is controlled by [AppConfig.searchProviderMode]:
/// - Option C ([SearchProviderMode.freeFirstWithGoogleFallback]):
///   Recent Places ($0) -> Free OpenStreetMap Photon ($0) -> Explicit
///   "Search with Google" fallback button capped at [AppConfig.dailyGoogleSearchLimit]/day.
/// - Option A ([SearchProviderMode.googlePlacesDirect]):
///   Recent Places ($0) -> Google Places API (New) with Session Token & daily cap.
class LocationSearchSheet extends StatefulWidget {
  final String title;
  final String hintText;
  final bool showCurrentLocationOption;
  final LatLng? biasCenter;
  final Color accentColor;

  const LocationSearchSheet({
    super.key,
    required this.title,
    required this.hintText,
    this.showCurrentLocationOption = false,
    this.biasCenter,
    this.accentColor = AppColors.primary,
  });

  static Future<LocationSearchResult?> show(
    BuildContext context, {
    required String title,
    required String hintText,
    bool showCurrentLocationOption = false,
    LatLng? biasCenter,
    Color accentColor = AppColors.primary,
  }) {
    return showModalBottomSheet<LocationSearchResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationSearchSheet(
        title: title,
        hintText: hintText,
        showCurrentLocationOption: showCurrentLocationOption,
        biasCenter: biasCenter,
        accentColor: accentColor,
      ),
    );
  }

  @override
  State<LocationSearchSheet> createState() => _LocationSearchSheetState();
}

class _LocationSearchSheetState extends State<LocationSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LocationService _locationService = LocationService();
  final RecentPlacesService _recentService = RecentPlacesService();
  final Random _random = Random.secure();

  /// Generates an RFC-4122 v4 UUID for Google Places billing session tokens.
  String _generateSessionToken() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int start, int end) => bytes
        .sublist(start, end)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }

  Timer? _debounce;
  String? _googleSessionToken;

  List<LocationModel> _recentPlaces = [];
  List<PlaceSuggestion> _remoteResults = [];

  bool _isSearching = false;
  bool _isResolvingSelection = false;
  bool _hasSearchedRemote = false;
  bool _showingGoogleResults = false;
  int _remainingGoogleToday = AppConfig.dailyGoogleSearchLimit;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  Future<void> _loadInitialData() async {
    final results = await Future.wait([
      _recentService.getRecentPlaces(),
      _recentService.getRemainingGoogleSearchesToday(),
    ]);
    if (!mounted) return;
    setState(() {
      _recentPlaces = results[0] as List<LocationModel>;
      _remainingGoogleToday = results[1] as int;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<LocationModel> get _filteredRecents {
    final q = _controller.text.trim().toLowerCase();
    if (q.isEmpty) return _recentPlaces;
    return _recentPlaces.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.address.toLowerCase().contains(q);
    }).toList();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();

    setState(() {
      _statusMessage = null;
      _showingGoogleResults = false;
      if (trimmed.length < 3) {
        _remoteResults = [];
        _hasSearchedRemote = false;
        _isSearching = false;
      }
    });

    if (trimmed.length < 3) return;

    final isGoogleDirect =
        AppConfig.searchProviderMode == SearchProviderMode.googlePlacesDirect;
    final delay = Duration(milliseconds: isGoogleDirect ? 650 : 900);

    _debounce = Timer(delay, () {
      if (!mounted) return;
      if (isGoogleDirect) {
        _runGoogleSearch(trimmed);
      } else {
        _runPhotonSearch(trimmed);
      }
    });
  }

  Future<void> _runPhotonSearch(String query) async {
    setState(() {
      _isSearching = true;
      _showingGoogleResults = false;
      _statusMessage = null;
    });

    final results = await _locationService.searchPhoton(
      query,
      biasCenter: widget.biasCenter,
    );

    if (!mounted || _controller.text.trim() != query) return;
    setState(() {
      _remoteResults = results;
      _isSearching = false;
      _hasSearchedRemote = true;
    });
  }

  Future<void> _runGoogleSearch(String query) async {
    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final isNewSession = _googleSessionToken == null;
    if (isNewSession && _remainingGoogleToday <= 0) {
      setState(() {
        _statusMessage = l10n.dailySearchLimitReached;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _statusMessage = null;
    });

    if (isNewSession) {
      _googleSessionToken = _generateSessionToken();
    }

    final results = await _locationService.searchGoogleAutocomplete(
      query,
      sessionToken: _googleSessionToken!,
      biasCenter: widget.biasCenter,
      languageCode: langCode,
    );

    // Count once per billing session (all keystrokes sharing the same
    // sessionToken are bundled by Google into 1 session).
    final remaining = isNewSession
        ? await _recentService.recordGoogleSearchUsed()
        : _remainingGoogleToday;

    if (!mounted || _controller.text.trim() != query) return;
    setState(() {
      _remoteResults = results;
      _isSearching = false;
      _hasSearchedRemote = true;
      _showingGoogleResults = true;
      _remainingGoogleToday = remaining;
      if (results.isEmpty) {
        _statusMessage = l10n.noMatchingPlaces;
      }
    });
  }

  Future<void> _selectSuggestion(PlaceSuggestion suggestion) async {
    if (_isResolvingSelection) return;
    final l10n = AppLocalizations.of(context);

    LatLng? coords = suggestion.coordinates;

    if (coords == null && suggestion.source == PlaceSource.google) {
      setState(() => _isResolvingSelection = true);
      final token = _googleSessionToken ?? _generateSessionToken();
      coords = await _locationService.getGooglePlaceCoordinates(
        suggestion.id,
        sessionToken: token,
      );
      _googleSessionToken = null; // End billing session after details fetch
      if (!mounted) return;
      setState(() => _isResolvingSelection = false);
    }

    if (coords == null) {
      setState(() {
        _statusMessage = l10n.couldNotLoadCoords;
      });
      return;
    }

    final location = LocationModel(
      coordinates: coords,
      address: suggestion.fullAddress,
      name: suggestion.mainText,
      placeId: suggestion.id,
    );

    await _recentService.saveRecentPlace(location);
    if (!mounted) return;
    Navigator.of(context).pop(LocationSearchResult(location: location));
  }

  Future<void> _selectRecent(LocationModel recent) async {
    await _recentService.saveRecentPlace(recent);
    if (!mounted) return;
    Navigator.of(context).pop(LocationSearchResult(location: recent));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _controller.text.trim();
    final filteredRecents = _filteredRecents;
    final sheetHeight = MediaQuery.of(context).size.height * 0.88;
    final showGoogleFallbackButton =
        AppConfig.searchProviderMode ==
            SearchProviderMode.freeFirstWithGoogleFallback &&
        query.length >= 3 &&
        !_isSearching &&
        !_showingGoogleResults &&
        _hasSearchedRemote;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Search input field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (val) {
                  final trimmed = val.trim();
                  if (trimmed.length >= 3) {
                    _debounce?.cancel();
                    if (AppConfig.searchProviderMode ==
                        SearchProviderMode.googlePlacesDirect) {
                      _runGoogleSearch(trimmed);
                    } else {
                      _runPhotonSearch(trimmed);
                    }
                  }
                },
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                          onPressed: () {
                            _controller.clear();
                            _onQueryChanged('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surfaceAlt,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            if (_isSearching || _isResolvingSelection)
              const LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primary,
                backgroundColor: Colors.transparent,
              ),

            if (_statusMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  _statusMessage!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ),

            // Quick actions + results list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                children: [
                  // Quick zero-cost actions
                  if (widget.showCurrentLocationOption)
                    _QuickActionTile(
                      icon: Icons.my_location,
                      iconColor: AppColors.primary,
                      title: l10n.useCurrentLocation,
                      subtitle: l10n.gpsLocation,
                      onTap: () => Navigator.of(context).pop(
                        const LocationSearchResult(useCurrentLocation: true),
                      ),
                    ),
                  _QuickActionTile(
                    icon: Icons.map_outlined,
                    iconColor: widget.accentColor,
                    title: l10n.chooseOnMap,
                    subtitle: l10n.dragPinExactSpot,
                    onTap: () => Navigator.of(context).pop(
                      const LocationSearchResult(chooseOnMap: true),
                    ),
                  ),

                  // Recent places (filtered locally, $0)
                  if (filteredRecents.isNotEmpty) ...[
                    _SectionHeader(title: l10n.recentPlacesHeader),
                    for (final recent in filteredRecents)
                      _SuggestionTile(
                        icon: Icons.history,
                        iconColor: AppColors.textSecondary,
                        title: recent.name,
                        subtitle: recent.address,
                        onTap: () => _selectRecent(recent),
                      ),
                  ],

                  // Remote results (Free Photon or Google Fallback)
                  if (_remoteResults.isNotEmpty) ...[
                    _SectionHeader(
                      title: _showingGoogleResults
                          ? l10n.googleResultsHeader
                          : l10n.searchResultsHeader,
                    ),
                    for (final s in _remoteResults)
                      _SuggestionTile(
                        icon: s.source == PlaceSource.google
                            ? Icons.location_on
                            : Icons.place_outlined,
                        iconColor: widget.accentColor,
                        title: s.mainText,
                        subtitle: s.secondaryText.isNotEmpty
                            ? s.secondaryText
                            : s.fullAddress,
                        onTap: () => _selectSuggestion(s),
                      ),
                  ] else if (_hasSearchedRemote && !_isSearching) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                      child: Text(
                        l10n.noMatchingDirectory,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],

                  // Option C explicit Google fallback button (hard daily cap)
                  if (showGoogleFallbackButton)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      child: _remainingGoogleToday > 0
                          ? OutlinedButton.icon(
                              onPressed: () => _runGoogleSearch(query),
                              icon: const Icon(
                                Icons.travel_explore,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              label: Text(
                                l10n.searchWithGoogleFallback(
                                  _remainingGoogleToday,
                                ),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    size: 18,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      l10n.dailyGoogleLimitHint,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SuggestionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
    );
  }
}
