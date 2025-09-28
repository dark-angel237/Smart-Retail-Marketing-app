import 'dart:async';

import 'package:geolocator/geolocator.dart';
import '../models/store.dart';
import 'notification_service.dart';

class GeofenceService {
  static Position? _currentPosition;
  static List<Store> _monitoredStores = [];
  static bool _isMonitoring = false;
  static StreamSubscription<Position>? _positionStream;

  // Check and request location permissions
  static Future<bool> _checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Get current position
  static Future<Position?> getCurrentPosition() async {
    bool hasPermission = await _checkLocationPermission();
    if (!hasPermission) return null;

    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return _currentPosition;
    } catch (e) {
      print('Error getting position: $e');
      return null;
    }
  }

  // Calculate distance between two coordinates
  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  // Check if user is within a store's geofence
  static bool isWithinGeofence(Position position, Store store) {
    double distance = calculateDistance(
      position.latitude,
      position.longitude,
      store.latitude,
      store.longitude,
    );
    return distance <= store.geoFenceRadius;
  }

  // Start continuous geofence monitoring using stream
  static void startGeofenceMonitoring(List<Store> stores) {
    if (_isMonitoring) return;

    _isMonitoring = true;
    _monitoredStores = stores;

    // Start listening to location updates
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    ).listen((Position position) {
      _currentPosition = position;
      _checkAllGeofences(position);
    });
  }

  // Check all stores for geofence entry/exit
  static void _checkAllGeofences(Position position) {
    for (Store store in _monitoredStores) {
      bool isInside = isWithinGeofence(position, store);
      bool wasInside = _monitoredStores.any((s) =>
      s.id == store.id && s.isCurrentlyInside == true);

      // Update store's current state
      store.isCurrentlyInside = isInside;

      if (isInside && !wasInside) {
        _onGeofenceEnter(store);
      } else if (!isInside && wasInside) {
        _onGeofenceExit(store);
      }
    }
  }

  // Handle geofence enter event
  static void _onGeofenceEnter(Store store) {
    print('🎯 Entered geofence: ${store.name}');

    // Show notification with safe promotion text
    NotificationService.showGeofenceNotification(
      store.name,
      store.firstPromotion, // Use the safe getter method
    );
  }

  // Handle geofence exit event
  static void _onGeofenceExit(Store store) {
    print('🚪 Exited geofence: ${store.name}');
    // Optional: Add exit notification
  }

  // Stop geofence monitoring
  static void stopGeofenceMonitoring() {
    _isMonitoring = false;
    _positionStream?.cancel();
    _positionStream = null;

    // Reset all store states
    for (Store store in _monitoredStores) {
      store.isCurrentlyInside = false;
    }
  }

  // Get nearby stores within a radius
  static Future<List<Store>> getNearbyStores(List<Store> allStores, double radiusMeters) async {
    Position? position = await getCurrentPosition();
    if (position == null) return [];

    List<Store> nearbyStores = allStores.where((store) {
      double distance = calculateDistance(
        position.latitude,
        position.longitude,
        store.latitude,
        store.longitude,
      );
      return distance <= radiusMeters;
    }).toList();

    // Sort by distance
    nearbyStores.sort((a, b) {
      double distanceA = calculateDistance(
        position.latitude,
        position.longitude,
        a.latitude,
        a.longitude,
      );
      double distanceB = calculateDistance(
        position.latitude,
        position.longitude,
        b.latitude,
        b.longitude,
      );
      return distanceA.compareTo(distanceB);
    });

    return nearbyStores;
  }

  // Check if monitoring is active
  static bool get isMonitoring => _isMonitoring;
}