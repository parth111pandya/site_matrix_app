import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:logger/logger.dart';
import '../../services/location_service.dart';
import 'company_controller.dart';

/// Manages the Google Map state for the company route view.
/// Depends on CompanyController for coordinates; CompanyController
/// does NOT know about the map widget — separation is clean.
class MapController extends GetxController {
  final LocationService _location;
  final CompanyController _companyCtrl;
  final String _mapsApiKey;
  final _log = Logger();

  MapController({
    required LocationService location,
    required CompanyController companyCtrl,
    required String mapsApiKey,
  })  : _location = location,
        _companyCtrl = companyCtrl,
        _mapsApiKey = mapsApiKey;

  // ── State ─────────────────────────────────────────────────────────────────

  final RxSet<Polyline> polylines = <Polyline>{}.obs;
  final RxBool isPolylineLoading = false.obs;

  GoogleMapController? _googleMapController;
  final Rx<LatLng?> userPosition = Rx<LatLng?>(null);

  // ── Init ──────────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    userPosition.value = _location.currentPosition.value;
    ever(_companyCtrl.routeCoordinates, (_) => _buildPolylines());
  }

  void onMapCreated(GoogleMapController controller) {
    _googleMapController = controller;
    _animateToCompanyBounds();
  }

  // ── Polyline building ─────────────────────────────────────────────────────

  Future<void> _buildPolylines() async {
    final coords = _companyCtrl.routeCoordinates;
    if (coords.length < 2) {
      polylines.clear();
      return;
    }

    isPolylineLoading.value = true;
    try {
      final points = await _fetchRoutePoints(coords);
      polylines.assignAll({
        Polyline(
          polylineId: const PolylineId('company_route'),
          color: const Color(0xFF1A73E8),
          width: 4,
          points: points,
        ),
      });
      _animateToCompanyBounds();
    } catch (e) {
      _log.e('Polyline build error: $e');
      // Fall back to straight lines between project points
      polylines.assignAll({
        Polyline(
          polylineId: const PolylineId('company_route_fallback'),
          color: const Color(0xFF1A73E8),
          width: 3,
          points: coords,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      });
    } finally {
      isPolylineLoading.value = false;
    }
  }

  /// Calls Directions API waypoint-by-waypoint for up to 25 stops.
  Future<List<LatLng>> _fetchRoutePoints(List<LatLng> coords) async {
    final polylinePoints = PolylinePoints();
    final allPoints = <LatLng>[];

    for (int i = 0; i < coords.length - 1; i++) {
      final result = await polylinePoints.getRouteBetweenCoordinates(
        googleApiKey: _mapsApiKey,
        request: PolylineRequest(
          origin: PointLatLng(coords[i].latitude, coords[i].longitude),
          destination:
              PointLatLng(coords[i + 1].latitude, coords[i + 1].longitude),
          mode: TravelMode.driving,
        ),
      );
      if (result.points.isNotEmpty) {
        allPoints.addAll(
          result.points.map((p) => LatLng(p.latitude, p.longitude)),
        );
      }
    }
    return allPoints;
  }

  // ── Camera ────────────────────────────────────────────────────────────────

  void _animateToCompanyBounds() {
    final coords = _companyCtrl.routeCoordinates;
    if (coords.isEmpty || _googleMapController == null) return;

    double minLat = coords.first.latitude;
    double maxLat = coords.first.latitude;
    double minLng = coords.first.longitude;
    double maxLng = coords.first.longitude;

    for (final c in coords) {
      if (c.latitude < minLat) minLat = c.latitude;
      if (c.latitude > maxLat) maxLat = c.latitude;
      if (c.longitude < minLng) minLng = c.longitude;
      if (c.longitude > maxLng) maxLng = c.longitude;
    }

    _googleMapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.01, minLng - 0.01),
          northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
        ),
        60.0, // padding
      ),
    );
  }
}
