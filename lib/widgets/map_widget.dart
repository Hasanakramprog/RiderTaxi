import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:math';
import '../providers/map_provider.dart';

/// Live driver tracking metrics computed 100% locally from Firestore GPS
/// coordinates ($0.00 Google Maps API cost).
class DriverLiveMetrics {
  final LatLng position;
  final double distanceKm;
  final int etaMinutes; // 0 means "< 1 min"
  final double bearingDegrees;

  const DriverLiveMetrics({
    required this.position,
    required this.distanceKm,
    required this.etaMinutes,
    required this.bearingDegrees,
  });

  String formattedDistance() {
    if (distanceKm < 1.0) {
      final meters = max(10, (distanceKm * 1000).round());
      return '$meters m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }
}

class MapWidget extends StatefulWidget {
  final bool allowMapTaps;
  final bool isPickupSelection;
  final int stopIndex; // -1 for pickup/dropoff, 0+ for stops
  final bool showDriverLocation;
  final String? tripId;
  final bool showCompletedTrip;
  final Map<String, dynamic>? tripData;

  // Live driver tracking controls (zero external API calls)
  final bool followDriver;
  final int fitTrigger;
  final void Function(DriverLiveMetrics)? onDriverMetricsUpdated;
  final VoidCallback? onUserMapPan;

  // Drag-to-pin UX: disable tap-to-set and use camera move/idle instead
  final bool isDragPinMode;
  final void Function(LatLng)? onCameraMove;
  final void Function(LatLng)? onCameraIdle;

  const MapWidget({
    Key? key,
    this.allowMapTaps = false,
    this.isPickupSelection = true,
    this.stopIndex = -1,
    this.showDriverLocation = true,
    this.tripId,
    this.showCompletedTrip = false,
    this.tripData,
    this.followDriver = false,
    this.fitTrigger = 0,
    this.onDriverMetricsUpdated,
    this.onUserMapPan,
    this.isDragPinMode = false,
    this.onCameraMove,
    this.onCameraIdle,
  }) : super(key: key);

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  StreamSubscription<DocumentSnapshot>? _tripSubscription;
  StreamSubscription<DocumentSnapshot>? _driverSubscription;
  Marker? _driverMarker;
  BitmapDescriptor? _driverCarIcon;
  String? _trackedDriverId;
  String _currentTripStatus = '';
  LatLng? _tripPickupLatLng;
  LatLng? _tripDropoffLatLng;
  LatLng? _lastDriverPosition;
  double _driverBearing = 0.0;
  bool _hasInitialDriverCameraFit = false;
  bool _isProgrammaticCameraMove = false;
  late MapProvider _mapProvider;
  Set<Polyline> _polylines = {};

  // Tracks the last camera center for onCameraIdle callback
  LatLng? _lastCameraTarget;

  // Guard flag: prevents camera callbacks from firing after dispose.
  // Switching onCameraMove/onCameraIdle between null and non-null across
  // rebuilds causes GoogleMapController._connectStreams to crash with a
  // null check error. We always pass a non-null closure and check this flag.
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _loadDriverCarIcon();
    // Initialize user location when widget is created
    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      _mapProvider = Provider.of<MapProvider>(context, listen: false);

      // Guard: only initialize location if it hasn't been done yet.
      // Prevents re-triggering GPS + new surface buffer allocation every
      // time AnimatedContainer rebuilds this widget (e.g. fullscreen toggle).
      if (!_mapProvider.hasInitializedLocation) {
        _mapProvider.initializeUserLocation();
      }

      // Set up driver tracking if needed
      if (widget.showDriverLocation && widget.tripId != null) {
        _setupDriverTracking();
      }

      // Show completed trip route if needed
      if (widget.showCompletedTrip && widget.tripData != null) {
        _showCompletedTripRoute();
      }
    });
  }

  Future<void> _loadDriverCarIcon() async {
    try {
      final icon = await BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(44, 44)),
        'assets/driver_car_pin.png',
      );
      if (!mounted || _isDisposed) return;
      setState(() {
        _driverCarIcon = icon;
      });
      // Refresh existing driver marker immediately if already tracking
      if (_lastDriverPosition != null) {
        _refreshDriverMarkerOnMap(_lastDriverPosition!);
      }
    } catch (e) {
      debugPrint('Could not load custom driver_car_pin.png: $e');
    }
  }

  @override
  void didUpdateWidget(MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle changes to showDriverLocation or tripId
    if (widget.showDriverLocation != oldWidget.showDriverLocation ||
        widget.tripId != oldWidget.tripId) {
      if (widget.showDriverLocation && widget.tripId != null) {
        _setupDriverTracking();
      } else {
        _cancelDriverTracking();
      }
    }

    // Center immediately when user toggles Follow Driver ON
    if (widget.followDriver &&
        !oldWidget.followDriver &&
        _lastDriverPosition != null) {
      _animateFollowDriver(_lastDriverPosition!);
    }

    // Re-frame driver + target when user taps Fit button
    if (widget.fitTrigger != oldWidget.fitTrigger &&
        _lastDriverPosition != null) {
      final target = _activeTargetLatLng();
      if (target != null) {
        _updateCameraForDriverAndTarget(_lastDriverPosition!, target);
      } else {
        _animateFollowDriver(_lastDriverPosition!);
      }
    }

    // Handle changes to showCompletedTrip or tripData
    if ((widget.showCompletedTrip != oldWidget.showCompletedTrip) ||
        (widget.tripData != oldWidget.tripData)) {
      if (widget.showCompletedTrip && widget.tripData != null) {
        _showCompletedTripRoute();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;

    // Cancel any tracking subscriptions
    _cancelDriverTracking();

    // Dispose the GoogleMapController FIRST to release the GL surface buffer.
    // Without this, the old controller holds onto its ImageReader buffer slot
    // while the next MapWidget tries to allocate a new one, causing:
    // W/ImageReader_JNI: Unable to acquire a buffer item
    _mapProvider.disposeMapController();

    // Then clear markers/polylines
    _clearMapResources(_mapProvider);

    super.dispose();
  }

  // Add this new method to clear map resources
  void _clearMapResources(MapProvider? mapProvider) {
    try {
      // Clear provider resources if available
      if (mapProvider != null) {
        mapProvider.clearAllMapResources();
      }

      // Clear local polylines
      _polylines.clear();
    } catch (e) {
      print('Error clearing map resources: $e');
    }
  }

  void _setupDriverTracking() {
    _cancelDriverTracking(); // Cancel any existing subscriptions

    if (widget.tripId == null) return;

    // Listen to the trip to get pickup/dropoff pins, status, and driver ID
    _tripSubscription = FirebaseFirestore.instance
        .collection('trips')
        .doc(widget.tripId)
        .snapshots()
        .listen((tripSnapshot) {
          if (!tripSnapshot.exists || _isDisposed || !mounted) return;

          final tripData = tripSnapshot.data() as Map<String, dynamic>?;
          if (tripData == null) return;

          _currentTripStatus = (tripData['status'] as String?) ?? '';

          // Extract pickup & dropoff pins directly from trip doc
          final pickupLatLng = _extractLatLng(tripData['pickup']);
          final dropoffLatLng = _extractLatLng(tripData['dropoff']);
          final mapProvider = Provider.of<MapProvider>(context, listen: false);

          if (pickupLatLng != null) {
            _tripPickupLatLng = pickupLatLng;
            _syncPickupPinVisibility(mapProvider);
          }
          if (dropoffLatLng != null && _tripDropoffLatLng == null) {
            _tripDropoffLatLng = dropoffLatLng;
            mapProvider.addTripMarker(
              Marker(
                markerId: const MarkerId('trip_dropoff'),
                position: dropoffLatLng,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed,
                ),
              ),
            );
          }

          // Also support driverLocation written directly on the trip doc
          final tripDriverLoc = _extractLatLng(tripData['driverLocation']);
          if (tripDriverLoc != null) {
            final heading =
                (tripData['driverLocation'] is Map)
                    ? (tripData['driverLocation']['heading'] as num?)?.toDouble()
                    : null;
            _handleDriverPositionUpdate(tripDriverLoc, explicitHeading: heading);
          }

          final driverId =
              (tripData['driverId'] ?? tripData['notifiedDriverId']) as String?;

          if (driverId != null && driverId != _trackedDriverId) {
            _trackedDriverId = driverId;
            _trackDriverLocation(driverId);
          }
        });
  }

  LatLng? _extractLatLng(dynamic raw) {
    if (raw == null) return null;
    if (raw is GeoPoint) {
      return LatLng(raw.latitude, raw.longitude);
    }
    if (raw is Map) {
      final lat = (raw['latitude'] ?? raw['lat']) as num?;
      final lng = (raw['longitude'] ?? raw['lng']) as num?;
      if (lat != null && lng != null) {
        return LatLng(lat.toDouble(), lng.toDouble());
      }
    }
    return null;
  }

  LatLng? _activeTargetLatLng() {
    if (_currentTripStatus == 'in_progress' && _tripDropoffLatLng != null) {
      return _tripDropoffLatLng;
    }
    if (_tripPickupLatLng != null) return _tripPickupLatLng;
    final mapProvider = Provider.of<MapProvider>(context, listen: false);
    return mapProvider.pickupLocation?.coordinates;
  }

  void _trackDriverLocation(String driverId) {
    _driverSubscription?.cancel();

    _driverSubscription = FirebaseFirestore.instance
        .collection('drivers')
        .doc(driverId)
        .snapshots()
        .listen((driverSnapshot) {
          if (!driverSnapshot.exists || _isDisposed || !mounted) return;

          final driverData = driverSnapshot.data() as Map<String, dynamic>?;
          if (driverData == null) return;

          final driverPosition =
              _extractLatLng(driverData['location']) ??
              _extractLatLng(driverData['currentLocation']);

          if (driverPosition != null) {
            final heading =
                (driverData['heading'] ?? driverData['bearing']) as num?;
            _handleDriverPositionUpdate(
              driverPosition,
              driverName: driverData['displayName'] as String?,
              explicitHeading: heading?.toDouble(),
            );
          }
        });
  }

  void _handleDriverPositionUpdate(
    LatLng driverPosition, {
    String? driverName,
    double? explicitHeading,
  }) {
    if (_isDisposed || !mounted) return;

    // Calculate bearing locally ($0.00) when driver moved > 5 meters
    if (explicitHeading != null && explicitHeading >= 0) {
      _driverBearing = explicitHeading;
    } else if (_lastDriverPosition != null) {
      final movedKm = _haversineKm(_lastDriverPosition!, driverPosition);
      if (movedKm > 0.005) {
        _driverBearing = _computeBearing(_lastDriverPosition!, driverPosition);
      }
    }

    _lastDriverPosition = driverPosition;
    _refreshDriverMarkerOnMap(driverPosition, driverName: driverName);
    _syncPickupPinVisibility(Provider.of<MapProvider>(context, listen: false));

    // Zero-cost live distance & ETA ($0.00 Google APIs; no straight line drawn)
    final target = _activeTargetLatLng();
    if (target != null) {
      final straightKm = _haversineKm(driverPosition, target);
      final roadKm = straightKm * 1.30; // urban road factor
      final int etaMin =
          straightKm < 0.12 ? 0 : max(1, (roadKm / 28.0 * 60.0).round());

      widget.onDriverMetricsUpdated?.call(
        DriverLiveMetrics(
          position: driverPosition,
          distanceKm: roadKm,
          etaMinutes: etaMin,
          bearingDegrees: _driverBearing,
        ),
      );

      if (widget.followDriver) {
        _animateFollowDriver(driverPosition);
      } else if (!_hasInitialDriverCameraFit) {
        _hasInitialDriverCameraFit = true;
        _updateCameraForDriverAndTarget(driverPosition, target);
      }
    } else if (widget.followDriver) {
      _animateFollowDriver(driverPosition);
    }
  }

  /// Hides the green pickup pin once the trip is in progress or when the
  /// driver's car overlaps pickup (< 50 m) so no green pin sits under the car.
  void _syncPickupPinVisibility(MapProvider mapProvider) {
    final pickup = _tripPickupLatLng;
    if (pickup == null) return;

    final bool driverOverlapsPickup =
        _lastDriverPosition != null &&
        _haversineKm(_lastDriverPosition!, pickup) < 0.05;
    final bool hidePickup =
        _currentTripStatus == 'in_progress' || driverOverlapsPickup;

    if (hidePickup) {
      mapProvider.removeTripMarker('trip_pickup');
    } else {
      mapProvider.addTripMarker(
        Marker(
          markerId: const MarkerId('trip_pickup'),
          position: pickup,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      );
    }
  }

  void _refreshDriverMarkerOnMap(LatLng driverPosition, {String? driverName}) {
    final marker = Marker(
      markerId: const MarkerId('driver'),
      position: driverPosition,
      icon:
          _driverCarIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      flat: true,
      anchor: const Offset(0.5, 0.5),
      rotation: _driverBearing,
      zIndex: 10.0,
      infoWindow: InfoWindow(
        title: driverName ?? 'Driver',
      ),
    );

    setState(() {
      _driverMarker = marker;
    });

    final mapProvider = Provider.of<MapProvider>(context, listen: false);
    mapProvider.updateDriverLocation(marker);
  }

  void _animateFollowDriver(LatLng driverPosition) {
    final mapProvider = Provider.of<MapProvider>(context, listen: false);
    _isProgrammaticCameraMove = true;
    mapProvider.animateCameraTo(driverPosition, zoom: 16.5).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), () {
        _isProgrammaticCameraMove = false;
      });
    });
  }

  void _updateCameraForDriverAndTarget(
    LatLng driverPosition,
    LatLng targetPosition,
  ) {
    final mapProvider = Provider.of<MapProvider>(context, listen: false);
    const padSpan = 0.004;
    final southwest = LatLng(
      min(driverPosition.latitude, targetPosition.latitude) - padSpan,
      min(driverPosition.longitude, targetPosition.longitude) - padSpan,
    );
    final northeast = LatLng(
      max(driverPosition.latitude, targetPosition.latitude) + padSpan,
      max(driverPosition.longitude, targetPosition.longitude) + padSpan,
    );

    _isProgrammaticCameraMove = true;
    mapProvider.animateToLatLngBounds(
      LatLngBounds(southwest: southwest, northeast: northeast),
      85,
    );
    Future.delayed(const Duration(milliseconds: 600), () {
      _isProgrammaticCameraMove = false;
    });
  }

  double _haversineKm(LatLng a, LatLng b) {
    const p = 0.017453292519943295; // pi / 180
    final d =
        0.5 -
        cos((b.latitude - a.latitude) * p) / 2 +
        cos(a.latitude * p) *
            cos(b.latitude * p) *
            (1 - cos((b.longitude - a.longitude) * p)) /
            2;
    return 12742.0 * asin(sqrt(d));
  }

  double _computeBearing(LatLng from, LatLng to) {
    const toRad = pi / 180.0;
    const toDeg = 180.0 / pi;
    final lat1 = from.latitude * toRad;
    final lat2 = to.latitude * toRad;
    final dLon = (to.longitude - from.longitude) * toRad;
    final y = sin(dLon) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
    return (atan2(y, x) * toDeg + 360.0) % 360.0;
  }

  void _cancelDriverTracking() {
    _tripSubscription?.cancel();
    _tripSubscription = null;

    _driverSubscription?.cancel();
    _driverSubscription = null;

    _trackedDriverId = null;
    _lastDriverPosition = null;
    _tripPickupLatLng = null;
    _tripDropoffLatLng = null;
    _hasInitialDriverCameraFit = false;
    _polylines.clear();

    // Remove driver marker
    if (_driverMarker != null) {
      if (mounted) {
        try {
          final mapProvider = Provider.of<MapProvider>(context, listen: false);
          mapProvider.removeDriverLocation();
        } catch (_) {}
      }
      _driverMarker = null;
    }
  }

  // Add this method to show completed trip route
  void _showCompletedTripRoute() async {
    try {
      final pickup = widget.tripData?['pickup'];
      final dropoff = widget.tripData?['dropoff'];

      if (pickup == null || dropoff == null) return;

      final pickupLatLng = LatLng(
        pickup['latitude'] ?? 0.0,
        pickup['longitude'] ?? 0.0,
      );

      final dropoffLatLng = LatLng(
        dropoff['latitude'] ?? 0.0,
        dropoff['longitude'] ?? 0.0,
      );

      // Create markers for pickup and dropoff
      final pickupMarker = Marker(
        markerId: const MarkerId('trip_pickup'),
        position: pickupLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Pickup',
          snippet: pickup['address'] ?? 'Pickup location',
        ),
      );

      final dropoffMarker = Marker(
        markerId: const MarkerId('trip_dropoff'),
        position: dropoffLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: 'Dropoff',
          snippet: dropoff['address'] ?? 'Dropoff location',
        ),
      );

      // Add markers to map provider
      final mapProvider = Provider.of<MapProvider>(context, listen: false);
      mapProvider.addTripMarker(pickupMarker);
      mapProvider.addTripMarker(dropoffMarker);

      // Get route polyline points
      final routePoints = widget.tripData?['routePoints'];

      if (routePoints != null && routePoints is List) {
        final List<LatLng> polylinePoints = [];

        for (var point in routePoints) {
          if (point is Map &&
              point['latitude'] != null &&
              point['longitude'] != null) {
            polylinePoints.add(LatLng(point['latitude'], point['longitude']));
          }
        }

        if (polylinePoints.isNotEmpty) {
          // Create a polyline
          final polyline = Polyline(
            polylineId: const PolylineId('trip_route'),
            points: polylinePoints,
            color: Colors.blue,
            width: 5,
          );

          // Add polyline to map
          setState(() {
            _polylines = {polyline};
          });

          // Also add to map provider
          mapProvider.setPolyline(polyline);
        } else {
          // Fallback - if no polyline points, just draw a straight line
          final polyline = Polyline(
            polylineId: const PolylineId('trip_route'),
            points: [pickupLatLng, dropoffLatLng],
            color: Colors.blue,
            width: 5,
          );

          setState(() {
            _polylines = {polyline};
          });

          mapProvider.setPolyline(polyline);
        }
      }

      // Animate camera to show the entire route
      final bounds = LatLngBounds(
        southwest: LatLng(
          min(pickupLatLng.latitude, dropoffLatLng.latitude) - 0.01,
          min(pickupLatLng.longitude, dropoffLatLng.longitude) - 0.01,
        ),
        northeast: LatLng(
          max(pickupLatLng.latitude, dropoffLatLng.latitude) + 0.01,
          max(pickupLatLng.longitude, dropoffLatLng.longitude) + 0.01,
        ),
      );

      // Animate to bounds with padding
      mapProvider.animateToLatLngBounds(bounds, 50);
    } catch (e) {
      print('Error showing completed trip route: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MapProvider>(
      builder: (context, mapProvider, _) {
        // Map renders immediately — no more full-screen blocking spinner.
        // A small non-intrusive chip is shown while GPS refines the position
        // in the background. The user can already see and interact with the map.
        return Stack(
          children: [
            // The map
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target:
                    mapProvider.pickupLocation?.coordinates ??
                    mapProvider.currentUserLocation,
                zoom: 14.0,
              ),
              onMapCreated: (GoogleMapController controller) {
                mapProvider.setMapController(controller);
              },
              markers: mapProvider.markers,
              polylines: mapProvider.polylines.union(_polylines),
              myLocationEnabled: true,
              myLocationButtonEnabled:
                  false, // Set to false to use custom button
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: true,
              // Always register non-null callbacks to keep GoogleMapController's
              // internal stream connections stable. Toggling null/non-null across
              // rebuilds causes _connectStreams to crash with a null check error.
              // Instead, we guard the logic inside using _isDisposed + isDragPinMode.
              onCameraMoveStarted: () {
                if (_isDisposed) return;
                if (!_isProgrammaticCameraMove && widget.followDriver) {
                  widget.onUserMapPan?.call();
                }
              },
              onCameraMove: (CameraPosition pos) {
                if (_isDisposed) return;
                _lastCameraTarget = pos.target;
                if (widget.isDragPinMode) {
                  widget.onCameraMove?.call(pos.target);
                }
              },
              onCameraIdle: () {
                if (_isDisposed) return;
                if (widget.isDragPinMode && _lastCameraTarget != null) {
                  widget.onCameraIdle?.call(_lastCameraTarget!);
                }
              },
              onTap:
                  (!widget.isDragPinMode && widget.allowMapTaps)
                      ? (LatLng position) {
                        // Handle map taps differently based on selection mode
                        if (widget.isPickupSelection) {
                          mapProvider.setPickupLocationFromMap(position);
                        } else if (widget.stopIndex >= 0) {
                          mapProvider.setStopLocationFromMap(
                            position,
                            widget.stopIndex,
                          );
                        } else {
                          mapProvider.setDropoffLocationFromMap(position);
                        }
                      }
                      : null,
            ),

            // Custom current location button with loading indicator
            // Positioned(
            //   right: 10,
            //   bottom: 10, // Position above the zoom controls
            //   child: FloatingActionButton(
            //     mini: true,
            //     backgroundColor: const Color.fromARGB(255, 255, 193, 0),
            //     onPressed: mapProvider.isLoading
            //         ? null // Disable when loading
            //         : () => mapProvider.moveToCurrentLocation(),
            //     child: mapProvider.isLoading
            //         ? const SizedBox(
            //             height: 5,
            //             width: 5,
            //             child: CircularProgressIndicator(
            //               color: AppColors.primary,
            //               strokeWidth: 2,
            //             ),
            //           )
            //         : const Icon(
            //             Icons.my_location,
            //             color: Colors.blue,
            //           ),
            //   ),
            // ),

            // Small non-blocking GPS chip — shown while background GPS resolves
            if (mapProvider.isLoading)
              Positioned(
                top: 12,
                left: 12,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 12,
                          width: 12,
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Locating you...',
                          style: TextStyle(fontSize: 11, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
