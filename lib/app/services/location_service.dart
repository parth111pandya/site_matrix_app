import 'dart:async';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import '../data/models/project_model.dart';
import 'notification_service.dart';

/// GPS tracking + geofencing service.
///
/// Geofence data is PUSHED in by higher-level controllers (e.g.
/// CompanyController calls [updateGeofenceProjects] after loading projects),
/// so this service has zero Isar / DB dependency at runtime.
class LocationService extends GetxService {
  final _log = Logger();

  final Rx<LatLng?> currentPosition = Rx<LatLng?>(null);
  final RxBool hasPermission = false.obs;

  StreamSubscription<Position>? _positionSub;

  // In-memory geofence list — updated by controllers via [updateGeofenceProjects]
  final List<ProjectModel> _geofenceProjects = [];

  Future<LocationService> init() async {
    hasPermission.value = await _requestPermission();
    if (hasPermission.value) await _startTracking();
    return this;
  }

  // ---------------------------------------------------------------------------
  // Geofence data management (called from CompanyController / CaptureController)
  // ---------------------------------------------------------------------------

  /// Replace the entire list of projects to watch for geofencing.
  /// Call this whenever the project list for the active company changes.
  void updateGeofenceProjects(List<ProjectModel> projects) {
    _geofenceProjects
      ..clear()
      ..addAll(projects.where((p) => p.isHighValue && !p.isDeleted));
    _log.d('Geofence watching ${_geofenceProjects.length} high-value project(s)');
  }

  // ---------------------------------------------------------------------------
  // Permission
  // ---------------------------------------------------------------------------

  Future<bool> _requestPermission() async {
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return perm == LocationPermission.whileInUse ||
        perm == LocationPermission.always;
  }

  // ---------------------------------------------------------------------------
  // One-shot capture (for camera screen)
  // ---------------------------------------------------------------------------

  Future<LatLng?> getCurrentLatLng() async {
    if (!hasPermission.value) return null;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (e) {
      _log.e('Could not get position: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Continuous tracking + geofence checks
  // ---------------------------------------------------------------------------

  Future<void> _startTracking() async {
    const settings = LocationSettings(
      accuracy: LocationAccuracy.medium,
      distanceFilter: 50, // only update after moving 50 m
    );
    _positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen((pos) {
      currentPosition.value = LatLng(pos.latitude, pos.longitude);
      _checkGeofences(pos.latitude, pos.longitude);
    });
  }

  void _checkGeofences(double lat, double lng) {
    if (_geofenceProjects.isEmpty) return;
    final notifications = Get.find<NotificationService>();

    for (final project in _geofenceProjects) {
      final distanceMeters = Geolocator.distanceBetween(
        lat, lng,
        project.latitude, project.longitude,
      );
      if (distanceMeters <= 500) {
        notifications.showGeofenceAlert(
          projectId: project.id,
          projectName: project.name,
          distanceMeters: distanceMeters.round(),
        );
      }
    }
  }

  @override
  void onClose() {
    _positionSub?.cancel();
    super.onClose();
  }
}
