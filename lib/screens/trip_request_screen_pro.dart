import 'dart:async';
import 'dart:ui' show ImageFilter;
import 'dart:math' show min, max;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../models/location_model.dart';
import '../models/car_type.dart';
import '../providers/map_provider.dart';
import '../providers/firestore_provider.dart';
import '../services/recent_places_service.dart';
import '../widgets/location_search_sheet.dart';
import '../widgets/map_widget.dart';
import '../widgets/network_connectivity_widgets.dart';
import 'trip_tracking_screen.dart';

enum _BookingStep { pickup, dropoff, stop, confirm }

class _ProRideOption {
  final String id;
  final String name;
  final IconData? icon;
  final String? emoji;
  final String capacity;
  final double priceMultiplier;
  final String? badge;
  final Color? badgeColor;

  const _ProRideOption({
    required this.id,
    required this.name,
    this.icon,
    this.emoji,
    required this.capacity,
    required this.priceMultiplier,
    this.badge,
    this.badgeColor,
  });
}


class TripRequestScreenPro extends StatefulWidget {
  const TripRequestScreenPro({Key? key}) : super(key: key);

  @override
  State<TripRequestScreenPro> createState() => _TripRequestScreenProState();
}

class _TripRequestScreenProState extends State<TripRequestScreenPro>
    with TickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────
  _BookingStep _step = _BookingStep.pickup;
  bool _isDragging = false;
  String _dragAddress = '';
  LatLng? _dragLatLng;
  Timer? _geocodeDebounce;
  bool _skipNextReverseGeocode = false;
  final RecentPlacesService _recentPlacesService = RecentPlacesService();
  int _editingStopIndex = -1;
  String _selectedCarType = CarType.defaultId;

  static const List<_ProRideOption> _rideOptions = [
    _ProRideOption(
      id: 'bike',
      name: 'Bike',
      icon: Icons.two_wheeler,
      capacity: '1 seat',
      priceMultiplier: 0.65,
      badge: 'Fast',
    ),
    _ProRideOption(
      id: CarType.standard,
      name: 'Standard',
      icon: Icons.directions_car,
      capacity: '4 seats',
      priceMultiplier: 1.0,
    ),
    _ProRideOption(
      id: 'female',
      name: 'Female',
      emoji: '🧕',
      capacity: '4 seats',
      priceMultiplier: 1.0,
      badge: 'Women',
      badgeColor: Color(0xFFE91E63),
    ),
    _ProRideOption(
      id: CarType.xl,
      name: 'XL',
      icon: Icons.airport_shuttle,
      capacity: '6 seats',
      priceMultiplier: 1.5,
    ),
    _ProRideOption(
      id: CarType.vip,
      name: 'VIP',
      icon: Icons.electric_car,
      capacity: '4 seats',
      priceMultiplier: 2.0,
      badge: 'VIP',
    ),
  ];


  late AnimationController _sheetController;

  static const double _stopCharge = 2.0;
  static const double _waitingChargePerMinute = 0.5;

  // ── Lifecycle ──────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _sheetController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    )..forward();

    Future.delayed(Duration.zero, () async {
      if (!mounted) return;
      final mp = Provider.of<MapProvider>(context, listen: false);
      if (!mp.hasInitializedLocation) {
        await mp.initializeUserLocation();
      }
      if (!mounted) return;
      setState(() {
        _dragAddress = mp.pickupLocation?.address ?? '';
        _dragLatLng = mp.pickupLocation?.coordinates ?? mp.currentUserLocation;
      });
    });
  }

  @override
  void dispose() {
    _geocodeDebounce?.cancel();
    _sheetController.dispose();
    super.dispose();
  }

  // ── Computed helpers ───────────────────────────────────────────────
  Color get _pinColor {
    switch (_step) {
      case _BookingStep.pickup:
        return AppColors.success;
      case _BookingStep.dropoff:
        return AppColors.danger;
      case _BookingStep.stop:
        return const Color(0xFFFF9800);
      case _BookingStep.confirm:
        return Colors.transparent;
    }
  }

  String _localizedStepLabel(AppLocalizations l10n) {
    switch (_step) {
      case _BookingStep.pickup:
        return l10n.setPickup;
      case _BookingStep.dropoff:
        return l10n.setDestination;
      case _BookingStep.stop:
        return l10n.setStopNumber(_editingStopIndex + 1);
      case _BookingStep.confirm:
        return l10n.confirmRide;
    }
  }

  String _rideOptionName(_ProRideOption opt, AppLocalizations l10n) {
    switch (opt.id) {
      case 'bike':
        return l10n.carBike;
      case CarType.standard:
        return l10n.carStandard;
      case 'female':
        return l10n.carFemale;
      case CarType.xl:
        return l10n.carXl;
      case CarType.vip:
        return l10n.carVip;
      default:
        return opt.name;
    }
  }

  String _rideOptionCapacity(_ProRideOption opt, AppLocalizations l10n) {
    switch (opt.id) {
      case 'bike':
        return l10n.seatOne;
      case CarType.xl:
        return l10n.seatsSix;
      default:
        return l10n.seatsFour;
    }
  }

  String? _rideOptionBadge(_ProRideOption opt, AppLocalizations l10n) {
    if (opt.badge == null) return null;
    switch (opt.id) {
      case 'bike':
        return l10n.badgeFast;
      case 'female':
        return l10n.badgeWomen;
      case CarType.vip:
        return l10n.badgeVip;
      default:
        return opt.badge;
    }
  }

  // ── Camera callbacks ───────────────────────────────────────────────
  void _onCameraMove(LatLng center) {
    if (_skipNextReverseGeocode) return;
    _dragLatLng = center;
    if (!_isDragging || _dragAddress != 'Moving...') {
      setState(() {
        _isDragging = true;
        _dragAddress = 'Moving...';
      });
    }
    _geocodeDebounce?.cancel();
  }

  void _onCameraIdle(LatLng center) {
    if (_skipNextReverseGeocode) {
      _skipNextReverseGeocode = false;
      return;
    }
    setState(() {
      _isDragging = false;
      _dragLatLng = center;
    });
    _geocodeDebounce?.cancel();
    _geocodeDebounce = Timer(
      const Duration(milliseconds: 500),
      () => _resolveAddress(center),
    );
  }

  /// Opens the low-cost Pickup / Drop-off / Stop search sheet.
  Future<void> _openLocationSearch() async {
    if (_step == _BookingStep.confirm) return;
    final l10n = AppLocalizations.of(context);
    final mp = Provider.of<MapProvider>(context, listen: false);

    final String title;
    final String hint;
    switch (_step) {
      case _BookingStep.pickup:
        title = l10n.searchPickupTitle;
        hint = l10n.searchPickupHint;
        break;
      case _BookingStep.dropoff:
        title = l10n.searchDestinationTitle;
        hint = l10n.searchDestinationHint;
        break;
      case _BookingStep.stop:
        title = l10n.searchStopTitle(_editingStopIndex + 1);
        hint = l10n.searchStopHint;
        break;
      case _BookingStep.confirm:
        return;
    }

    final result = await LocationSearchSheet.show(
      context,
      title: title,
      hintText: hint,
      showCurrentLocationOption: _step == _BookingStep.pickup,
      biasCenter: mp.currentUserLocation,
      accentColor: _pinColor,
    );

    if (!mounted || result == null) return;

    if (result.useCurrentLocation) {
      _useMyLocation();
      return;
    }

    if (result.location != null) {
      final loc = result.location!;
      _geocodeDebounce?.cancel();
      setState(() {
        _skipNextReverseGeocode = true;
        _isDragging = false;
        _dragAddress = loc.address;
        _dragLatLng = loc.coordinates;
      });
      await mp.animateCameraTo(loc.coordinates);
    }
  }

  Future<void> _resolveAddress(LatLng latLng) async {
    if (!mounted) return;
    final mp = Provider.of<MapProvider>(context, listen: false);
    final loc = await mp.reverseGeocodeLatLng(latLng);
    if (!mounted) return;
    setState(() {
      _dragAddress =
          loc?.address ??
          '${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)}';
    });
  }

  // ── Step actions ───────────────────────────────────────────────────
  Future<void> _confirmPickup() async {
    if (_dragLatLng == null ||
        _dragAddress.isEmpty ||
        _dragAddress == 'Moving...')
      return;
    final mp = Provider.of<MapProvider>(context, listen: false);
    final loc = LocationModel(
      placeId: 'drag_pickup',
      address: _dragAddress,
      coordinates: _dragLatLng!,
      name: _dragAddress.split(',').first.trim(),
    );
    mp.setPickupLocationSilent(loc);
    unawaited(_recentPlacesService.saveRecentPlace(loc));
    final existingDropoff = mp.dropoffLocation;
    setState(() {
      _step = _BookingStep.dropoff;
      _dragAddress = existingDropoff?.address ?? '';
      _dragLatLng = existingDropoff?.coordinates;
    });
    if (existingDropoff != null) {
      await mp.animateCameraTo(existingDropoff.coordinates);
    }
  }

  Future<void> _confirmDropoff() async {
    if (_dragLatLng == null ||
        _dragAddress.isEmpty ||
        _dragAddress == 'Moving...')
      return;
    final mp = Provider.of<MapProvider>(context, listen: false);
    final loc = LocationModel(
      placeId: 'drag_dropoff',
      address: _dragAddress,
      coordinates: _dragLatLng!,
      name: _dragAddress.split(',').first.trim(),
    );
    await mp.setDropoffLocation(loc);
    unawaited(_recentPlacesService.saveRecentPlace(loc));
    if (!mounted) return;
    setState(() => _step = _BookingStep.confirm);
    // Delay slightly so the bottom-sheet slide animation completes before
    // the camera moves — gives a polished, non-jarring transition.
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _fitCameraToRoute(mp);
    });
  }

  void _addStop() {
    final mp = Provider.of<MapProvider>(context, listen: false);
    mp.addStop();
    setState(() {
      _editingStopIndex = mp.stops.length - 1;
      _step = _BookingStep.stop;
      _dragAddress = '';
      _dragLatLng = null;
    });
  }

  Future<void> _confirmStop() async {
    if (_dragLatLng == null ||
        _dragAddress.isEmpty ||
        _dragAddress == 'Moving...')
      return;
    final mp = Provider.of<MapProvider>(context, listen: false);
    await mp.setStopLocationFromMap(_dragLatLng!, _editingStopIndex);
    if (!mounted) return;
    setState(() {
      _step = _BookingStep.confirm;
      _editingStopIndex = -1;
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _fitCameraToRoute(mp);
    });
  }

  /// Animates the camera to fit all confirmed route points (pickup, stops,
  /// dropoff) with padding that accounts for the bottom sheet overlay.
  void _fitCameraToRoute(MapProvider mp) {
    final pickup = mp.pickupLocation;
    final dropoff = mp.dropoffLocation;
    if (pickup == null || dropoff == null) return;

    // Collect all route coordinates
    final List<LatLng> points = [
      pickup.coordinates,
      dropoff.coordinates,
      ...mp.stops
          .map((s) => (s['location'] as LocationModel?)?.coordinates)
          .whereType<LatLng>(),
    ];

    double minLat = points.map((p) => p.latitude).reduce(min);
    double maxLat = points.map((p) => p.latitude).reduce(max);
    double minLng = points.map((p) => p.longitude).reduce(min);
    double maxLng = points.map((p) => p.longitude).reduce(max);

    // Ensure a minimum span so very close points still zoom out a little
    const double minSpan = 0.004;
    if ((maxLat - minLat) < minSpan) {
      minLat -= minSpan / 2;
      maxLat += minSpan / 2;
    }
    if ((maxLng - minLng) < minSpan) {
      minLng -= minSpan / 2;
      maxLng += minSpan / 2;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    // Use generous padding; the confirm bottom sheet is ~300 px tall so
    // we push the viewport up with extra bottom padding.
    mp.animateToLatLngBounds(bounds, 100);
  }

  void _removeCurrentStop() {
    final mp = Provider.of<MapProvider>(context, listen: false);
    mp.removeStop(_editingStopIndex);
    setState(() {
      _step = _BookingStep.confirm;
      _editingStopIndex = -1;
    });
  }

  Future<void> _editLocation(_BookingStep toStep, {int stopIndex = -1}) async {
    final mp = Provider.of<MapProvider>(context, listen: false);
    LatLng? targetLatLng;
    String targetAddr = '';
    if (toStep == _BookingStep.pickup) {
      targetLatLng = mp.pickupLocation?.coordinates;
      targetAddr = mp.pickupLocation?.address ?? '';
    } else if (toStep == _BookingStep.dropoff) {
      targetLatLng = mp.dropoffLocation?.coordinates;
      targetAddr = mp.dropoffLocation?.address ?? '';
    } else if (toStep == _BookingStep.stop && stopIndex >= 0) {
      final stop = mp.stops[stopIndex];
      targetLatLng = (stop['location'] as LocationModel?)?.coordinates;
      targetAddr = stop['address'] as String? ?? '';
    }
    setState(() {
      _step = toStep;
      _editingStopIndex = stopIndex;
      _dragAddress = targetAddr;
      _dragLatLng = targetLatLng;
    });
    if (targetLatLng != null) await mp.animateCameraTo(targetLatLng);
  }

  void _useMyLocation() {
    final mp = Provider.of<MapProvider>(context, listen: false);
    mp.moveToCurrentLocation().then((_) {
      if (!mounted) return;
      setState(() => _dragLatLng = mp.currentUserLocation);
    });
  }

  void _goBack() {
    final mp = Provider.of<MapProvider>(context, listen: false);
    switch (_step) {
      case _BookingStep.pickup:
        // On pickup step, back = leaving the screen entirely
        _showExitDialog();
        break;
      case _BookingStep.dropoff:
        setState(() {
          _step = _BookingStep.pickup;
          _dragAddress = mp.pickupLocation?.address ?? '';
          _dragLatLng = mp.pickupLocation?.coordinates;
        });
        if (_dragLatLng != null) mp.animateCameraTo(_dragLatLng!);
        break;
      case _BookingStep.stop:
        _removeCurrentStop();
        break;
      case _BookingStep.confirm:
        setState(() {
          _step = _BookingStep.dropoff;
          _dragAddress = mp.dropoffLocation?.address ?? '';
          _dragLatLng = mp.dropoffLocation?.coordinates;
        });
        if (_dragLatLng != null) mp.animateCameraTo(_dragLatLng!);
        break;
    }
  }

  /// Shows the exit dialog when the user tries to leave the booking screen.
  /// Offers three choices:
  ///  • Clear Map  — wipes all pins/route, then goes home (fresh start)
  ///  • Keep       — keeps pins so they reappear next time, then goes home
  ///  • Stay       — dismisses the dialog, stays on the screen
  Future<void> _showExitDialog() async {
    final mp = Provider.of<MapProvider>(context, listen: false);
    final bool hasAnyData =
        mp.pickupLocation != null ||
        mp.dropoffLocation != null ||
        mp.stops.isNotEmpty;

    // If nothing has been set yet, just pop immediately — no need for dialog
    if (!hasAnyData) {
      Navigator.pop(context);
      return;
    }

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black26,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 28),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.border,
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Row(
                        children: [
                          const Icon(
                            Icons.map_outlined,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).leaveBookingTitle,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Subtitle
                      Text(
                        AppLocalizations.of(context).leaveBookingSubtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Clear & Exit
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(ctx).pop('clear'),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: Text(
                            AppLocalizations.of(context).clearMapAndExit,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Keep & Exit
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(ctx).pop('keep'),
                          icon: const Icon(
                            Icons.bookmark_outline,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          label: Text(
                            AppLocalizations.of(context).keepLocationsAndExit,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.border,
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Continue booking
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => Navigator.of(ctx).pop('stay'),
                          child: Text(
                            AppLocalizations.of(context).continueBooking,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );

    if (!mounted) return;
    if (result == 'clear') {
      mp.resetTripData();
      Navigator.pop(context);
    } else if (result == 'keep') {
      Navigator.pop(context);
    }
    // 'stay' or dismissed dialog → do nothing
  }

  // ── Build ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final bool showPin = _step != _BookingStep.confirm;

    return PopScope(
      // Prevent the system back gesture/button from popping immediately;
      // route it through _goBack() so we can show the exit dialog.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            // 1. Full-screen map
            Positioned.fill(
              child: MapWidget(
                allowMapTaps: false,
                isDragPinMode: showPin,
                onCameraMove: showPin ? _onCameraMove : null,
                onCameraIdle: showPin ? _onCameraIdle : null,
              ),
            ),

            // 2. Floating center pin (hidden on confirm step)
            if (showPin) _buildFloatingPin(),

            // 3. Top bar
            Positioned(
              top: mq.padding.top + 8,
              left: 12,
              right: 12,
              child: _buildTopBar(),
            ),

            // 4. My Location FAB
            if (showPin)
              Positioned(
                right: 14,
                bottom: 240,
                child: _MyLocationFab(onTap: _useMyLocation),
              ),

            // 5. Step-based bottom sheet
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomSheet(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Floating pin ───────────────────────────────────────────────────
  // The pin tip (bottom of Icons.location_pin) must point to the exact
  // camera center coordinate, not the icon's bounding-box center.
  // We use a Stack so:
  //  • The shadow stays AT the camera center (acts as the ground dot)
  //  • The pin icon is translated UP by iconSize/2, so its BOTTOM TIP
  //    lands exactly at the camera center
  Widget _buildFloatingPin() {
    const double baseSize = 52.0; // icon size when idle
    const double dragSize = 52.0; // keep same size; only glow grows
    const double dragLift =
        18.0; // how far the tip rises above center when dragging

    return Center(
      child: IgnorePointer(
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // ── Ground shadow (stays at camera center) ──
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _isDragging ? 20 : 8,
              height: _isDragging ? 7 : 3,
              decoration: BoxDecoration(
                color: AppColors.shadow.withOpacity(_isDragging ? 0.32 : 0.16),
                borderRadius: BorderRadius.circular(8),
              ),
            ),

            // ── Pin icon (tip anchored at camera center) ──
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              // Shift UP by iconSize/2 so the tip (bottom of icon) is at
              // camera center. Add dragLift when dragging so tip lifts above.
              transform: Matrix4.translationValues(
                0,
                _isDragging
                    ? -(baseSize / 2 +
                        dragLift) // tip lifts dragLift above center
                    : -(baseSize / 2), // tip exactly at center
                0,
              ),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: _pinColor.withOpacity(_isDragging ? 0.6 : 0.28),
                      blurRadius: _isDragging ? 24 : 8,
                      spreadRadius: _isDragging ? 6 : 0,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.location_pin,
                  color: _pinColor,
                  size: _isDragging ? dragSize : baseSize,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _goBack,
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.primary,
                size: 18,
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                _localizedStepLabel(AppLocalizations.of(context)),
                key: ValueKey(_step),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          // Step breadcrumb dots
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepDot(
                  active: _step == _BookingStep.pickup,
                  done: _step.index > 0,
                  color: AppColors.success,
                ),
                const SizedBox(width: 4),
                _StepDot(
                  active: _step == _BookingStep.dropoff,
                  done: _step.index > 1,
                  color: AppColors.danger,
                ),
                const SizedBox(width: 4),
                _StepDot(
                  active: _step == _BookingStep.confirm,
                  done: false,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom sheet dispatcher ────────────────────────────────────────
  Widget _buildBottomSheet() {
    late Widget content;
    switch (_step) {
      case _BookingStep.pickup:
        content = _buildPickupSheet();
        break;
      case _BookingStep.dropoff:
        content = _buildDropoffSheet();
        break;
      case _BookingStep.stop:
        content = _buildStopSheet();
        break;
      case _BookingStep.confirm:
        content = _buildConfirmSheet();
        break;
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder:
          (child, anim) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.12),
              end: Offset.zero,
            ).animate(anim),
            child: FadeTransition(opacity: anim, child: child),
          ),
      child: content,
    );
  }

  // ── Pickup sheet ───────────────────────────────────────────────────
  Widget _buildPickupSheet() {
    final l10n = AppLocalizations.of(context);
    return _SheetWrapper(
      key: const ValueKey('pickup'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SheetHandle(),
          _AddressRow(
            dot: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
            address:
                _isDragging
                    ? l10n.moving
                    : (_dragAddress.isEmpty
                        ? l10n.searchOrDragPickup
                        : _dragAddress),
            isLoading: _isDragging,
            onTap: _openLocationSearch,
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _useMyLocation,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.near_me, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.useCurrentLocation,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _PrimaryButton(
            label: l10n.confirmPickupUpper,
            enabled:
                _dragAddress.isNotEmpty &&
                _dragAddress != 'Moving...' &&
                _dragLatLng != null,
            onPressed: _confirmPickup,
          ),
        ],
      ),
    );
  }

  // ── Dropoff sheet ──────────────────────────────────────────────────
  Widget _buildDropoffSheet() {
    final l10n = AppLocalizations.of(context);
    return Consumer<MapProvider>(
      builder:
          (context, mp, _) => _SheetWrapper(
            key: const ValueKey('dropoff'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SheetHandle(),
                _ConfirmedChip(
                  icon: Icons.circle,
                  color: AppColors.success,
                  address: mp.pickupLocation?.address ?? l10n.pickup,
                  onEdit: () => _editLocation(_BookingStep.pickup),
                ),
                Container(
                  margin: const EdgeInsets.only(left: 6, top: 5, bottom: 5),
                  width: 2,
                  height: 18,
                  color: AppColors.border,
                ),
                _AddressRow(
                  dot: const Icon(
                    Icons.location_on,
                    color: AppColors.danger,
                    size: 20,
                  ),
                  address:
                      _isDragging
                          ? l10n.moving
                          : (_dragAddress.isEmpty
                              ? l10n.searchOrDragDestination
                              : _dragAddress),
                  isLoading: _isDragging,
                  onTap: _openLocationSearch,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _addStop,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    l10n.addAStop,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(height: 10),
                _PrimaryButton(
                  label: l10n.confirmDestinationUpper,
                  enabled:
                      _dragAddress.isNotEmpty &&
                      _dragAddress != 'Moving...' &&
                      _dragLatLng != null,
                  onPressed: _confirmDropoff,
                ),
              ],
            ),
          ),
    );
  }

  // ── Stop sheet ─────────────────────────────────────────────────────
  Widget _buildStopSheet() {
    final l10n = AppLocalizations.of(context);
    return _SheetWrapper(
      key: ValueKey('stop_$_editingStopIndex'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SheetHandle(),
          _AddressRow(
            dot: CircleAvatar(
              radius: 10,
              backgroundColor: const Color(0xFFFF9800),
              child: Text(
                '${_editingStopIndex + 1}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            address:
                _isDragging
                    ? l10n.moving
                    : (_dragAddress.isEmpty
                        ? l10n.searchOrDragStop
                        : _dragAddress),
            isLoading: _isDragging,
            onTap: _openLocationSearch,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _PrimaryButton(
                  label: l10n.confirmStopUpper,
                  enabled:
                      _dragAddress.isNotEmpty &&
                      _dragAddress != 'Moving...' &&
                      _dragLatLng != null,
                  onPressed: _confirmStop,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: _removeCurrentStop,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l10n.removeUpper,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Confirm sheet ──────────────────────────────────────────────────
  Widget _buildConfirmSheet() {
    final l10n = AppLocalizations.of(context);
    return Consumer<MapProvider>(
      builder: (context, mp, _) {
        final hasLocs = mp.pickupLocation != null && mp.dropoffLocation != null;
        final base = mp.estimatedFare;
        final extra = mp.calculateAdditionalCharges(
          _stopCharge,
          _waitingChargePerMinute,
        );
        final selOption = _rideOptions.firstWhere(
          (o) => o.id == _selectedCarType,
          orElse: () => _rideOptions[1],
        );
        final total = (base + extra) * selOption.priceMultiplier;

        return _SheetWrapper(
          key: const ValueKey('confirm'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SheetHandle(),

              // Route summary card
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _ConfirmedChip(
                      icon: Icons.circle,
                      color: AppColors.success,
                      address: mp.pickupLocation?.address ?? l10n.pickup,
                      onEdit: () => _editLocation(_BookingStep.pickup),
                    ),
                    if (mp.stops.isNotEmpty)
                      ...List.generate(mp.stops.length, (i) {
                        final stop = mp.stops[i];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(
                                left: 6,
                                top: 6,
                                bottom: 4,
                              ),
                              width: 2,
                              height: 12,
                              color: AppColors.border,
                            ),
                            _ConfirmedChip(
                              icon: Icons.circle,
                              color: const Color(0xFFFF9800),
                              address:
                                  stop['address'] as String? ??
                                  l10n.stopNumber(i + 1),
                              label: l10n.stopNumber(i + 1),
                              onEdit:
                                  () => _editLocation(
                                    _BookingStep.stop,
                                    stopIndex: i,
                                  ),
                            ),
                          ],
                        );
                      }),
                    Container(
                      margin: const EdgeInsets.only(left: 6, top: 8, bottom: 4),
                      width: 2,
                      height: 14,
                      color: AppColors.border,
                    ),
                    _ConfirmedChip(
                      icon: Icons.location_on,
                      color: AppColors.danger,
                      address: mp.dropoffLocation?.address ?? l10n.destination,
                      onEdit: () => _editLocation(_BookingStep.dropoff),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _addStop,
                        icon: const Icon(
                          Icons.add_circle_outline,
                          size: 13,
                          color: AppColors.primary,
                        ),
                        label: Text(
                          l10n.addStop,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Vehicle class (Car Types + Bike) - All options displayed simultaneously
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.selectRideClass,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (selOption.emoji != null)
                          Text(
                            selOption.emoji!,
                            style: const TextStyle(fontSize: 13),
                          )
                        else if (selOption.icon != null)
                          Icon(
                            selOption.icon,
                            size: 13,
                            color: AppColors.primary,
                          ),
                        const SizedBox(width: 4),
                        Text(
                          '${_rideOptionName(selOption, l10n)} • ${_rideOptionCapacity(selOption, l10n)}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Responsive row displaying all ride classes (including Female with hijab icon)
              Row(
                children: [
                  for (int i = 0; i < _rideOptions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Builder(
                        builder: (ctx) {
                          final ride = _rideOptions[i];
                          final isSelected = ride.id == _selectedCarType;
                          final farePreview =
                              (base + extra) * ride.priceMultiplier;
                          final badgeText = _rideOptionBadge(ride, l10n);
                          return GestureDetector(
                            onTap:
                                () => setState(
                                  () => _selectedCarType = ride.id,
                                ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                vertical: 9,
                                horizontal: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? AppColors.primary.withValues(alpha: 0.14)
                                        : AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? AppColors.primary
                                          : AppColors.border,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow:
                                    isSelected
                                        ? [
                                          BoxShadow(
                                            color: AppColors.primary.withValues(alpha: 0.2),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                        : null,
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (ride.emoji != null)
                                          Text(
                                            ride.emoji!,
                                            style: const TextStyle(
                                              fontSize: 22,
                                              height: 1.1,
                                            ),
                                          )
                                        else if (ride.icon != null)
                                          Icon(
                                            ride.icon,
                                            size: 24,
                                            color:
                                                isSelected
                                                    ? AppColors.primary
                                                    : AppColors.textMuted,
                                          ),
                                        const SizedBox(height: 5),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            _rideOptionName(ride, l10n),
                                            style: TextStyle(
                                              color:
                                                  isSelected
                                                      ? AppColors.textPrimary
                                                      : AppColors.textSecondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            hasLocs
                                                ? '\$${farePreview.toStringAsFixed(farePreview >= 100 ? 0 : 2)}'
                                                : 'x${ride.priceMultiplier}',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color:
                                                  isSelected
                                                      ? AppColors.primary
                                                      : AppColors.textMuted,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (badgeText != null)
                                    Positioned(
                                      top: -3,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              ride.badgeColor ??
                                              (isSelected
                                                  ? AppColors.primary
                                                  : AppColors.border),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          badgeText,
                                          style: TextStyle(
                                            color:
                                                ride.badgeColor != null
                                                    ? Colors.white
                                                    : (isSelected
                                                        ? Colors.white
                                                        : AppColors.textSecondary),
                                            fontSize: 8,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 12),

              // Fare summary
              if (hasLocs)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${mp.estimatedDistance.toStringAsFixed(1)} km  •  ${mp.estimatedDuration} min',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            l10n.cashOnArrival,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '\$${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

              // CTA button
              _PrimaryButton(
                label:
                    hasLocs
                        ? l10n.requestRideUpper
                        : l10n.setPickupAndDestinationUpper,
                enabled: hasLocs,
                onPressed: () => _requestRide(context),
              ),
            ],
          ),
        );
      },
    );
  }


  // ── Request ride ───────────────────────────────────────────────────
  Future<void> _requestRide(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final networkProvider = Provider.of<NetworkConnectivityProvider>(
      context,
      listen: false,
    );
    if (!networkProvider.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.wifi_off, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.noInternetRequestRide)),
            ],
          ),
          backgroundColor: Colors.red.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black26,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.border,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: AppColors.primary),
                      const SizedBox(height: 18),
                      Text(
                        l10n.creatingTrip,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
    try {
      final mp = Provider.of<MapProvider>(context, listen: false);
      final fp = Provider.of<FirestoreProvider>(context, listen: false);
      final selOption = _rideOptions.firstWhere(
        (o) => o.id == _selectedCarType,
        orElse: () => _rideOptions[1],
      );
      final base = mp.estimatedFare;
      final extra = mp.calculateAdditionalCharges(
        _stopCharge,
        _waitingChargePerMinute,
      );
      final fare = (base + extra) * selOption.priceMultiplier;

      // Safe fallback for backend while 'bike' and 'female' are mapped to standard for backend dispatch
      final backendCarType = CarType.ids.contains(_selectedCarType)
          ? _selectedCarType
          : CarType.standard;

      final tripData = {
        'carType': backendCarType,
        'requestedCarType': _selectedCarType,
        'driverGenderPreference':
            _selectedCarType == 'female' ? 'female' : 'any',
        'fare': fare,
        'distance': mp.estimatedDistance,
        'duration': mp.estimatedDuration,
        'paymentMethod': 'cash',
        'pickup': {
          'address': mp.pickupLocation?.address,
          'placeId': mp.pickupLocation?.placeId,
          'name': mp.pickupLocation?.name,
          'latitude': mp.pickupLocation?.coordinates.latitude,
          'longitude': mp.pickupLocation?.coordinates.longitude,
        },
        'dropoff': {
          'address': mp.dropoffLocation?.address,
          'placeId': mp.dropoffLocation?.placeId,
          'name': mp.dropoffLocation?.name,
          'latitude': mp.dropoffLocation?.coordinates.latitude,
          'longitude': mp.dropoffLocation?.coordinates.longitude,
        },
        'stops':
            mp.stops
                .map(
                  (s) => {
                    'address': s['address'],
                    'placeId': (s['location'] as LocationModel?)?.placeId,
                    'name': (s['location'] as LocationModel?)?.name,
                    'latitude':
                        (s['location'] as LocationModel?)?.coordinates.latitude,
                    'longitude':
                        (s['location'] as LocationModel?)
                            ?.coordinates
                            .longitude,
                    'waitingTime': s['waitingTime'] ?? 0,
                  },
                )
                .toList(),
        'searchStartedAt': DateTime.now().millisecondsSinceEpoch,
      };

      assert(CarType.ids.contains(backendCarType),
          'Invalid carType: $backendCarType');

      final tripRef = await fp.createTrip(tripData);
      mp.resetTripData();

      if (!context.mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TripTrackingScreen(tripId: tripRef.id),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      showDialog(
        context: context,
        barrierColor: Colors.black26,
        builder:
            (_) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 28),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.danger,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.tripError,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.failedToCreateTrip('$e'),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              l10n.ok,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      );
    }
  }
}

// ══════════════════════════════════════════════════════════════════════
// Reusable sub-widgets
// ══════════════════════════════════════════════════════════════════════

class _SheetWrapper extends StatelessWidget {
  final Widget child;
  const _SheetWrapper({required super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

class _AddressRow extends StatelessWidget {
  final Widget dot;
  final String address;
  final bool isLoading;
  final VoidCallback? onTap;

  const _AddressRow({
    required this.dot,
    required this.address,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        dot,
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            address,
            style: TextStyle(
              color: isLoading ? AppColors.textMuted : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (isLoading)
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          )
        else if (onTap != null)
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: Icon(
              Icons.search,
              color: AppColors.primary,
              size: 20,
            ),
          ),
      ],
    );

    if (onTap == null) return row;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: row,
      ),
    );
  }
}

class _ConfirmedChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String address;
  final VoidCallback onEdit;
  final String? label;

  const _ConfirmedChip({
    required this.icon,
    required this.color,
    required this.address,
    required this.onEdit,
    this.label,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: color, size: 14),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null)
              Text(
                label!,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            Text(
              address,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      GestureDetector(
        onTap: onEdit,
        child: const Padding(
          padding: EdgeInsets.all(6),
          child: Icon(
            Icons.edit_location_alt_outlined,
            size: 16,
            color: AppColors.textMuted,
          ),
        ),
      ),
    ],
  );
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  const _PrimaryButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        disabledBackgroundColor: AppColors.border,
        disabledForegroundColor: AppColors.textMuted,
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    ),
  );
}

class _StepDot extends StatelessWidget {
  final bool active;
  final bool done;
  final Color color;

  const _StepDot({
    required this.active,
    required this.done,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    width: active ? 18 : 8,
    height: 8,
    decoration: BoxDecoration(
      color:
          done
              ? AppColors.success
              : active
              ? color
              : AppColors.border,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class _MyLocationFab extends StatelessWidget {
  final VoidCallback onTap;
  const _MyLocationFab({required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(14),
    elevation: 4,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.all(10),
        child: Icon(Icons.my_location, color: AppColors.textPrimary, size: 20),
      ),
    ),
  );
}
