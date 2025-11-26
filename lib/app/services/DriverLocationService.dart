// lib/app/services/driver_location_service.dart

import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DriverLocationService {
  // Singleton instance
  static final DriverLocationService _instance = DriverLocationService._internal();
  factory DriverLocationService() => _instance;
  DriverLocationService._internal();

  // Firebase instances
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collections
  static const String _locationsCollection = 'driver_locations';
  static const String _activeTripsCollection = 'active_trips';
  static const String _geofencesCollection = 'geofences';

  // Stream subscriptions
  StreamSubscription<Position>? _positionStreamSubscription;
  Timer? _locationUpdateTimer;
  Timer? _batteryCheckTimer;

  // Current state
  Position? _currentPosition;
  String? _currentAddress;
  bool _isTracking = false;
  String? _currentLoadId;
  String? _currentShipmentId;

  // Location settings
  static const LocationSettings locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10, // Update every 10 meters
    timeLimit: Duration(seconds: 5),
  );

  // Background location settings
  static const LocationSettings backgroundLocationSettings = LocationSettings(
    accuracy: LocationAccuracy.best,
    distanceFilter: 50, // Update every 50 meters in background
    timeLimit: Duration(seconds: 15),
  );

  /// Get current driver ID
  static String? get currentDriverId => _auth.currentUser?.uid;

  /// Check if service is tracking
  bool get isTracking => _isTracking;

  /// Get current position
  Position? get currentPosition => _currentPosition;

  /// Get current address
  String? get currentAddress => _currentAddress;

  // ===== INITIALIZATION & PERMISSIONS =====

  /// Initialize location service
  Future<bool> initialize() async {
    try {
      print('🚀 DriverLocationService: Initializing...');

      // Check and request permissions
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) {
        print('❌ DriverLocationService: Location permission denied');
        return false;
      }

      // Get initial position
      await getCurrentLocation();

      // Start battery monitoring
      _startBatteryMonitoring();

      print('✅ DriverLocationService: Initialized successfully');
      return true;
    } catch (e) {
      print('❌ DriverLocationService: Initialization error: $e');
      return false;
    }
  }

  /// Check location permission
  Future<bool> checkLocationPermission() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          'خدمة الموقع',
          'يرجى تفعيل خدمة الموقع في الإعدادات',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        return false;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            'صلاحية الموقع',
            'صلاحية الموقع مطلوبة لتتبع الشحنات',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'صلاحية الموقع',
          'صلاحية الموقع محظورة. يرجى تفعيلها من الإعدادات',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        return false;
      }

      return true;
    } catch (e) {
      print('Error checking location permission: $e');
      return false;
    }
  }

  /// Request background location permission (for iOS)
  Future<bool> requestBackgroundPermission() async {
    try {
      // This is mainly for iOS
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.whileInUse) {
        // Request always permission for background tracking
        permission = await Geolocator.requestPermission();
      }

      return permission == LocationPermission.always;
    } catch (e) {
      print('Error requesting background permission: $e');
      return false;
    }
  }

  // ===== LOCATION TRACKING =====

  /// Start location tracking for a shipment
  Future<void> startTracking({
    required String shipmentId,
    required String loadId,
    bool enableBackground = false,
  }) async {
    try {
      print('📍 Starting location tracking for shipment: $shipmentId');

      if (_isTracking) {
        await stopTracking();
      }

      _currentShipmentId = shipmentId;
      _currentLoadId = loadId;
      _isTracking = true;

      // Update driver status
      await updateDriverStatus(DriverStatus.onTrip);

      // Start location stream
      if (enableBackground) {
        await requestBackgroundPermission();
        _startBackgroundTracking();
      } else {
        _startForegroundTracking();
      }

      // Start periodic updates to Firestore
      _startPeriodicUpdates();

      // Log tracking start
      await _logTrackingEvent('tracking_started', {
        'shipment_id': shipmentId,
        'load_id': loadId,
        'timestamp': DateTime.now().toIso8601String(),
      });

    } catch (e) {
      print('❌ Error starting tracking: $e');
      _isTracking = false;
    }
  }

  /// Stop location tracking
  Future<void> stopTracking() async {
    try {
      print('🛑 Stopping location tracking');

      _isTracking = false;

      // Cancel streams and timers
      await _positionStreamSubscription?.cancel();
      _locationUpdateTimer?.cancel();

      // Update driver status
      await updateDriverStatus(DriverStatus.available);

      // Clear tracking data in Firestore
      if (currentDriverId != null) {
        await _firestore
            .collection(_locationsCollection)
            .doc(currentDriverId)
            .update({
          'isTracking': false,
          'currentLoadId': null,
          'currentShipmentId': null,
          'trackingStopped': FieldValue.serverTimestamp(),
        });
      }

      // Log tracking stop
      await _logTrackingEvent('tracking_stopped', {
        'shipment_id': _currentShipmentId,
        'load_id': _currentLoadId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      _currentShipmentId = null;
      _currentLoadId = null;

    } catch (e) {
      print('❌ Error stopping tracking: $e');
    }
  }

  /// Start foreground tracking
  void _startForegroundTracking() {
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
          (Position position) async {
        await _handleLocationUpdate(position);
      },
      onError: (error) {
        print('❌ Location stream error: $error');
        Get.snackbar(
          'خطأ في التتبع',
          'حدث خطأ في تتبع الموقع',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      },
    );
  }

  /// Start background tracking
  void _startBackgroundTracking() {
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: backgroundLocationSettings,
    ).listen(
          (Position position) async {
        await _handleLocationUpdate(position);
      },
      onError: (error) {
        print('❌ Background location stream error: $error');
      },
    );
  }

  /// Start periodic updates to Firestore
  void _startPeriodicUpdates() {
    _locationUpdateTimer?.cancel();
    _locationUpdateTimer = Timer.periodic(
      const Duration(seconds: 30),
          (_) async {
        if (_isTracking && _currentPosition != null) {
          await updateDriverLocation(
            position: _currentPosition!,
            address: _currentAddress,
          );
        }
      },
    );
  }

  /// Handle location update
  Future<void> _handleLocationUpdate(Position position) async {
    _currentPosition = position;

    // Get address from coordinates
    await _updateAddress(position);

    // Update location in Firestore if tracking
    if (_isTracking) {
      await updateDriverLocation(
        position: position,
        address: _currentAddress,
      );

      // Save to history
      if (_currentLoadId != null) {
        await saveLocationToHistory(
          position: position,
          loadId: _currentLoadId!,
        );
      }

      // Check geofences
      await _checkGeofences(position);
    }
  }

  /// Update address from coordinates
  Future<void> _updateAddress(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        _currentAddress = '${placemark.street ?? ''}, '
            '${placemark.locality ?? ''}, '
            '${placemark.country ?? ''}';
      }
    } catch (e) {
      print('Error getting address: $e');
      _currentAddress = 'Lat: ${position.latitude.toStringAsFixed(4)}, '
          'Lng: ${position.longitude.toStringAsFixed(4)}';
    }
  }

  // ===== LOCATION OPERATIONS =====

  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) return null;

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      await _updateAddress(_currentPosition!);

      return _currentPosition;
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  /// Update driver location in Firestore
  Future<void> updateDriverLocation({
    required Position position,
    String? address,
    String? driverId,
  }) async {
    try {
      final String? targetDriverId = driverId ?? currentDriverId;
      if (targetDriverId == null) return;

      final locationData = {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'speed': position.speed,
        'speedKmh': position.speed * 3.6,
        'heading': position.heading,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'timestamp': FieldValue.serverTimestamp(),
        'address': address ?? '',
        'isMoving': position.speed > 1, // Consider moving if speed > 1 m/s
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      await _firestore
          .collection(_locationsCollection)
          .doc(targetDriverId)
          .set(locationData, SetOptions(merge: true));

    } catch (e) {
      print('Error updating driver location: $e');
    }
  }

  /// Save location to history
  Future<void> saveLocationToHistory({
    required Position position,
    required String loadId,
    String? driverId,
  }) async {
    try {
      final String? targetDriverId = driverId ?? currentDriverId;
      if (targetDriverId == null) return;

      await _firestore
          .collection(_locationsCollection)
          .doc(targetDriverId)
          .collection('history')
          .add({
        'loadId': loadId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'speed': position.speed,
        'speedKmh': position.speed * 3.6,
        'heading': position.heading,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving location to history: $e');
    }
  }

  /// Get driver's real-time location stream
  static Stream<Map<String, dynamic>> getDriverLocationStream(String driverId) {
    return _firestore
        .collection(_locationsCollection)
        .doc(driverId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        return {};
      }

      final data = snapshot.data() as Map<String, dynamic>;
      return {
        'latitude': data['latitude'] ?? 0.0,
        'longitude': data['longitude'] ?? 0.0,
        'speed': data['speed'] ?? 0.0,
        'speedKmh': data['speedKmh'] ?? 0.0,
        'heading': data['heading'] ?? 0.0,
        'accuracy': data['accuracy'] ?? 0.0,
        'timestamp': (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        'address': data['address'] ?? '',
        'isMoving': data['isMoving'] ?? false,
      };
    });
  }

  /// Get driver's location history
  static Future<List<LatLng>> getDriverLocationHistory(
      String driverId,
      DateTime startTime,
      DateTime endTime,
      ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_locationsCollection)
          .doc(driverId)
          .collection('history')
          .where('timestamp', isGreaterThanOrEqualTo: startTime)
          .where('timestamp', isLessThanOrEqualTo: endTime)
          .orderBy('timestamp')
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return LatLng(
          data['latitude'] as double,
          data['longitude'] as double,
        );
      }).toList();
    } catch (e) {
      print('Error fetching location history: $e');
      return [];
    }
  }

  // ===== DRIVER STATUS =====

  /// Update driver status
  Future<void> updateDriverStatus(DriverStatus status) async {
    try {
      if (currentDriverId == null) return;

      await _firestore
          .collection(_locationsCollection)
          .doc(currentDriverId)
          .set({
        'status': status.name,
        'statusUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

    } catch (e) {
      print('Error updating driver status: $e');
    }
  }

  /// Get driver status
  static Future<DriverStatus> getDriverStatus(String driverId) async {
    try {
      final doc = await _firestore
          .collection(_locationsCollection)
          .doc(driverId)
          .get();

      if (!doc.exists) {
        return DriverStatus.offline;
      }

      final data = doc.data()!;
      final statusStr = data['status'] as String?;

      if (statusStr == null) {
        return DriverStatus.offline;
      }

      return DriverStatus.values.firstWhere(
            (s) => s.name == statusStr,
        orElse: () => DriverStatus.offline,
      );
    } catch (e) {
      print('Error getting driver status: $e');
      return DriverStatus.offline;
    }
  }

  // ===== TRIP MANAGEMENT =====

  /// Start a new trip
  static Future<void> startTrip({
    required String driverId,
    required String loadId,
    required String shipmentId,
    required LatLng pickupLocation,
    required LatLng deliveryLocation,
  }) async {
    try {
      // Create active trip document
      await _firestore
          .collection(_activeTripsCollection)
          .doc(shipmentId)
          .set({
        'driverId': driverId,
        'loadId': loadId,
        'shipmentId': shipmentId,
        'pickupLocation': {
          'lat': pickupLocation.latitude,
          'lng': pickupLocation.longitude,
        },
        'deliveryLocation': {
          'lat': deliveryLocation.latitude,
          'lng': deliveryLocation.longitude,
        },
        'status': 'active',
        'startedAt': FieldValue.serverTimestamp(),
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      // Update driver location document
      await _firestore
          .collection(_locationsCollection)
          .doc(driverId)
          .update({
        'isTracking': true,
        'currentLoadId': loadId,
        'currentShipmentId': shipmentId,
        'trackingStarted': FieldValue.serverTimestamp(),
      });

    } catch (e) {
      print('Error starting trip: $e');
    }
  }

  /// End current trip
  static Future<void> endTrip(String shipmentId) async {
    try {
      // Update active trip status
      await _firestore
          .collection(_activeTripsCollection)
          .doc(shipmentId)
          .update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
      });

      // Clear tracking info from driver location
      if (currentDriverId != null) {
        await _firestore
            .collection(_locationsCollection)
            .doc(currentDriverId)
            .update({
          'isTracking': false,
          'currentLoadId': null,
          'currentShipmentId': null,
          'trackingStopped': FieldValue.serverTimestamp(),
        });
      }

    } catch (e) {
      print('Error ending trip: $e');
    }
  }

  // ===== GEOFENCING =====

  /// Create a geofence
  static Future<void> createGeofence({
    required String id,
    required LatLng center,
    required double radiusMeters,
    required String type, // 'pickup', 'delivery', 'checkpoint'
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _firestore.collection(_geofencesCollection).doc(id).set({
        'center': {
          'lat': center.latitude,
          'lng': center.longitude,
        },
        'radius': radiusMeters,
        'type': type,
        'metadata': metadata ?? {},
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
    } catch (e) {
      print('Error creating geofence: $e');
    }
  }

  /// Check geofences
  Future<void> _checkGeofences(Position position) async {
    try {
      if (_currentShipmentId == null) return;

      final geofencesSnapshot = await _firestore
          .collection(_geofencesCollection)
          .where('isActive', isEqualTo: true)
          .get();

      for (final doc in geofencesSnapshot.docs) {
        final data = doc.data();
        final center = data['center'] as Map<String, dynamic>;
        final radius = data['radius'] as double;
        final type = data['type'] as String;

        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          center['lat'] as double,
          center['lng'] as double,
        );

        if (distance <= radius) {
          await _handleGeofenceEntry(doc.id, type, data['metadata']);
        }
      }
    } catch (e) {
      print('Error checking geofences: $e');
    }
  }

  /// Handle geofence entry
  Future<void> _handleGeofenceEntry(
      String geofenceId,
      String type,
      Map<String, dynamic>? metadata,
      ) async {
    try {
      // Log geofence entry
      await _logTrackingEvent('geofence_entered', {
        'geofence_id': geofenceId,
        'type': type,
        'metadata': metadata,
        'timestamp': DateTime.now().toIso8601String(),
      });

      // Send notification based on type
      switch (type) {
        case 'pickup':
          Get.snackbar(
            'وصلت إلى نقطة التحميل',
            'لقد وصلت إلى موقع التحميل',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          break;
        case 'delivery':
          Get.snackbar(
            'وصلت إلى نقطة التسليم',
            'لقد وصلت إلى موقع التسليم',
            backgroundColor: Colors.blue,
            colorText: Colors.white,
          );
          break;
        case 'checkpoint':
          Get.snackbar(
            'نقطة تفتيش',
            'لقد مررت بنقطة تفتيش',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          break;
      }
    } catch (e) {
      print('Error handling geofence entry: $e');
    }
  }

  /// Monitor geofence
  static Stream<bool> monitorGeofence({
    required String driverId,
    required LatLng center,
    required double radiusMeters,
  }) {
    return getDriverLocationStream(driverId).map((locationData) {
      if (locationData.isEmpty) return false;

      final distance = Geolocator.distanceBetween(
        center.latitude,
        center.longitude,
        locationData['latitude'] as double,
        locationData['longitude'] as double,
      );

      return distance <= radiusMeters;
    });
  }

  // ===== CALCULATIONS =====

  /// Calculate distance between two points
  static double calculateDistance(
      double lat1,
      double lon1,
      double lat2,
      double lon2,
      ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  /// Calculate ETA
  static Map<String, dynamic> calculateETA({
    required LatLng currentLocation,
    required LatLng destination,
    double currentSpeed = 0,
  }) {
    final distance = Geolocator.distanceBetween(
      currentLocation.latitude,
      currentLocation.longitude,
      destination.latitude,
      destination.longitude,
    );

    // Convert distance to kilometers
    final distanceKm = distance / 1000;

    // Calculate ETA based on current speed or average speed
    final avgSpeed = currentSpeed > 0 ? currentSpeed * 3.6 : 40; // Convert m/s to km/h
    final timeHours = distanceKm / avgSpeed;
    final timeMinutes = (timeHours * 60).round();

    return {
      'distance': distanceKm,
      'duration': timeMinutes,
      'eta': DateTime.now().add(Duration(minutes: timeMinutes)),
    };
  }

  /// Calculate bearing between two points
  static double calculateBearing(
      double lat1,
      double lon1,
      double lat2,
      double lon2,
      ) {
    final dLon = (lon2 - lon1) * math.pi / 180;
    final lat1Rad = lat1 * math.pi / 180;
    final lat2Rad = lat2 * math.pi / 180;

    final y = math.sin(dLon) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(dLon);

    final bearing = math.atan2(y, x);
    return (bearing * 180 / math.pi + 360) % 360;
  }

  // ===== NEARBY OPERATIONS =====

  /// Get nearby drivers
  static Future<List<Map<String, dynamic>>> getNearbyDrivers({
    required LatLng location,
    required double radiusKm,
  }) async {
    final drivers = <Map<String, dynamic>>[];

    try {
      final querySnapshot = await _firestore
          .collection(_locationsCollection)
          .where('status', isEqualTo: DriverStatus.available.name)
          .get();

      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        final driverLocation = LatLng(
          data['latitude'] as double,
          data['longitude'] as double,
        );

        final distance = Geolocator.distanceBetween(
          location.latitude,
          location.longitude,
          driverLocation.latitude,
          driverLocation.longitude,
        ) / 1000; // Convert to km

        if (distance <= radiusKm) {
          drivers.add({
            'driverId': doc.id,
            'location': driverLocation,
            'distance': distance,
            ...data,
          });
        }
      }

      // Sort by distance
      drivers.sort((a, b) => a['distance'].compareTo(b['distance']));
    } catch (e) {
      print('Error fetching nearby drivers: $e');
    }

    return drivers;
  }

  // ===== BATTERY MONITORING =====

  /// Start battery monitoring
  void _startBatteryMonitoring() {
    _batteryCheckTimer?.cancel();
    _batteryCheckTimer = Timer.periodic(
      const Duration(minutes: 5),
          (_) async {
        // Implement battery check logic here
        // You can use battery_plus package to get battery level
        await _updateBatteryLevel(100); // Placeholder
      },
    );
  }

  /// Update battery level
  Future<void> _updateBatteryLevel(int batteryLevel) async {
    try {
      if (currentDriverId == null) return;

      await _firestore
          .collection(_locationsCollection)
          .doc(currentDriverId)
          .update({
        'battery': batteryLevel,
        'batteryUpdatedAt': FieldValue.serverTimestamp(),
      });

      // Send warning if battery is low
      if (batteryLevel < 20) {
        Get.snackbar(
          'البطارية منخفضة',
          'مستوى البطارية $batteryLevel%',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error updating battery level: $e');
    }
  }

  // ===== LOGGING =====

  /// Log tracking event
  Future<void> _logTrackingEvent(String event, Map<String, dynamic> data) async {
    try {
      if (currentDriverId == null) return;

      await _firestore
          .collection(_locationsCollection)
          .doc(currentDriverId)
          .collection('events')
          .add({
        'event': event,
        'data': data,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error logging tracking event: $e');
    }
  }

  // ===== CLEANUP =====

  /// Dispose service resources
  void dispose() {
    _positionStreamSubscription?.cancel();
    _locationUpdateTimer?.cancel();
    _batteryCheckTimer?.cancel();
    _isTracking = false;
  }
}

// ===== ENUMS =====

enum DriverStatus {
  available,
  busy,
  onTrip,
  offline,
  onBreak,
}

enum GeofenceType {
  pickup,
  delivery,
  checkpoint,
  restricted,
}