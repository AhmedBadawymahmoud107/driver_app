import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:io';
import '../models/LoadModel.dart';

class DriverShipmentDetailsController extends GetxController {
  final String loadId;

  final Rx<LoadModel?> load = Rx<LoadModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isTracking = false.obs;

  final RxString currentLocation = ''.obs;
  final RxDouble currentLatitude = 0.0.obs;
  final RxDouble currentLongitude = 0.0.obs;
  final RxDouble currentSpeed = 0.0.obs;
  final RxDouble currentHeading = 0.0.obs;
  final RxDouble distanceToDestination = 0.0.obs;
  final RxInt estimatedMinutes = 0.obs;

  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxSet<Polyline> polylines = <Polyline>{}.obs;

  final ImagePicker _imagePicker = ImagePicker();
  StreamSubscription<Position>? _positionStreamSubscription;
  StreamSubscription<DocumentSnapshot>? _loadStreamSubscription;
  Timer? _locationUpdateTimer;
  GoogleMapController? mapController;

  DriverShipmentDetailsController({required this.loadId});

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  @override
  void onClose() {
    _stopLocationTracking();
    _positionStreamSubscription?.cancel();
    _loadStreamSubscription?.cancel();
    _locationUpdateTimer?.cancel();
    mapController?.dispose();
    super.onClose();
  }

  Future<void> _initializeController() async {
    await _checkLocationPermission();
    await loadLoadDetails();
    _startRealTimeLocationTracking();
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _updateMapMarkers();
  }

  Future<bool> _checkLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showErrorSnackbar('صلاحية الموقع مطلوبة');
          return false;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _showErrorSnackbar('صلاحية الموقع محظورة');
        return false;
      }
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      print('Error checking permission: $e');
      return false;
    }
  }

  Future<void> loadLoadDetails() async {
    try {
      isLoading.value = true;
      print('🔄 Loading load details for: $loadId');

      _loadStreamSubscription?.cancel();
      _loadStreamSubscription = FirebaseFirestore.instance
          .collection('loads')
          .doc(loadId)
          .snapshots()
          .listen(
            (snapshot) {
              if (snapshot.exists) {
                final data = snapshot.data()!;
                data['id'] = snapshot.id;
                load.value = LoadModel.fromMap(data);
                print(
                  '✅ Load updated: ${load.value?.title} - Status: ${load.value?.status.name}',
                );
                _updateMapMarkers();
              }
            },
            onError: (error) {
              print('❌ Error streaming load: $error');
              _showErrorSnackbar('فشل في تحميل البيانات');
            },
          );
    } catch (e) {
      print('❌ Error loading load: $e');
      _showErrorSnackbar('فشل في تحميل البيانات');
    } finally {
      isLoading.value = false;
    }
  }

  void _startRealTimeLocationTracking() async {
    if (!await _checkLocationPermission()) return;

    const LocationSettings settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStreamSubscription =
        Geolocator.getPositionStream(locationSettings: settings).listen(
          (Position position) async {
            await _handleLocationUpdate(position);
          },
          onError: (error) {
            print('Location error: $error');
          },
        );

    _locationUpdateTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _updateDriverLocationInFirestore(),
    );
  }

  Future<void> _handleLocationUpdate(Position position) async {
    currentLatitude.value = position.latitude;
    currentLongitude.value = position.longitude;
    currentSpeed.value = position.speed * 3.6;
    currentHeading.value = position.heading;

    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        currentLocation.value = '${p.street ?? ''}, ${p.locality ?? ''}';
      }
    } catch (e) {
      currentLocation.value =
          'Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}';
    }

    if (load.value?.status == LoadStatus.inProgress) {
      _calculateDistanceToDestination();
    }

    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 15,
            bearing: position.heading,
          ),
        ),
      );
    }

    _updateMapMarkers();
  }

  Future<void> _updateDriverLocationInFirestore() async {
    if (!isTracking.value) return;

    try {
      final position = await Geolocator.getCurrentPosition();
      // هنا يمكنك حفظ الموقع في Firestore
    } catch (e) {
      print('Error updating location: $e');
    }
  }

  void _calculateDistanceToDestination() {
    if (load.value?.deliveryCoordinates == null) return;

    final destLat = load.value!.deliveryCoordinates!['lat'] ?? 0.0;
    final destLng = load.value!.deliveryCoordinates!['lng'] ?? 0.0;

    final distance = Geolocator.distanceBetween(
      currentLatitude.value,
      currentLongitude.value,
      destLat,
      destLng,
    );

    distanceToDestination.value = distance / 1000;
    final speed = currentSpeed.value > 0 ? currentSpeed.value : 40;
    estimatedMinutes.value = ((distanceToDestination.value / speed) * 60)
        .round();
  }

  void _updateMapMarkers() {
    final newMarkers = <Marker>{};

    if (currentLatitude.value != 0 && currentLongitude.value != 0) {
      newMarkers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: LatLng(currentLatitude.value, currentLongitude.value),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'موقعك'),
        ),
      );
    }

    if (load.value?.pickupCoordinates != null) {
      final lat = load.value!.pickupCoordinates!['lat'] ?? 0.0;
      final lng = load.value!.pickupCoordinates!['lng'] ?? 0.0;
      newMarkers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(lat, lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: InfoWindow(
            title: 'التحميل',
            snippet: load.value!.pickupLocation,
          ),
        ),
      );
    }

    if (load.value?.deliveryCoordinates != null) {
      final lat = load.value!.deliveryCoordinates!['lat'] ?? 0.0;
      final lng = load.value!.deliveryCoordinates!['lng'] ?? 0.0;
      newMarkers.add(
        Marker(
          markerId: const MarkerId('delivery'),
          position: LatLng(lat, lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'التسليم',
            snippet: load.value!.deliveryLocation,
          ),
        ),
      );
    }

    markers.value = newMarkers;
  }

  Future<void> startShipment() async {
    try {
      if (load.value == null) {
        _showErrorSnackbar('لم يتم تحميل بيانات الشحنة');
        return;
      }

      print(
        '🚀 Starting shipment - Current status: ${load.value!.status.name}',
      );

      final confirmed = await _showConfirmationDialog(
        'بدء الرحلة',
        'هل أنت متأكد من بدء الرحلة؟',
      );
      if (!confirmed) return;

      isUpdating.value = true;
      isTracking.value = true;

      final trackingUpdate = TrackingUpdate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        status: LoadStatus.inProgress,
        location: currentLocation.value.isNotEmpty
            ? currentLocation.value
            : 'نقطة البداية',
        description: 'تم بدء الرحلة',
        timestamp: DateTime.now(),
      );

      await _updateLoadStatus(LoadStatus.inProgress, trackingUpdate);
      _showSuccessSnackbar('تم بدء الرحلة بنجاح');
    } catch (e) {
      print('❌ Error starting shipment: $e');
      _showErrorSnackbar('فشل في بدء الرحلة: ${e.toString()}');
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> arriveAtPickup() async {
    try {
      isUpdating.value = true;

      final trackingUpdate = TrackingUpdate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        status: LoadStatus.pickup,
        location: currentLocation.value,
        description: 'وصل إلى نقطة التحميل',
        timestamp: DateTime.now(),
      );

      await _updateLoadStatus(LoadStatus.pickup, trackingUpdate);
      _showSuccessSnackbar('تم تسجيل الوصول');
    } catch (e) {
      _showErrorSnackbar('فشل في التحديث');
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> completePickup() async {
    try {
      isUpdating.value = true;

      final trackingUpdate = TrackingUpdate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        status: LoadStatus.inProgress,
        location: currentLocation.value,
        description: 'تم التحميل وبدء التوصيل',
        timestamp: DateTime.now(),
      );

      await _updateLoadStatus(LoadStatus.inProgress, trackingUpdate);
      _showSuccessSnackbar('تم التحميل بنجاح');
    } catch (e) {
      _showErrorSnackbar('فشل في التحديث');
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> completeDelivery() async {
    try {
      final confirmed = await _showConfirmationDialog(
        'تأكيد التسليم',
        'هل تم تسليم الشحنة بنجاح؟',
      );
      if (!confirmed) return;

      isUpdating.value = true;
      isTracking.value = false;

      final trackingUpdate = TrackingUpdate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        status: LoadStatus.completed,
        location: currentLocation.value,
        description: 'تم تسليم الشحنة بنجاح',
        timestamp: DateTime.now(),
      );

      await _updateLoadStatus(LoadStatus.completed, trackingUpdate);
      _showSuccessSnackbar('تم التسليم بنجاح');
      Get.back();
    } catch (e) {
      _showErrorSnackbar('فشل في التسليم');
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> takePhoto() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (file != null) {
        await _uploadPhoto(File(file.path));
      }
    } catch (e) {
      _showErrorSnackbar('فشل في التقاط الصورة');
    }
  }

  Future<void> chooseFromGallery() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (file != null) {
        await _uploadPhoto(File(file.path));
      }
    } catch (e) {
      _showErrorSnackbar('فشل في اختيار الصورة');
    }
  }

  Future<void> _uploadPhoto(File file) async {
    try {
      isUpdating.value = true;
      final url = 'https://example.com/photo.jpg';

      final trackingUpdate = TrackingUpdate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        status: load.value!.status,
        location: currentLocation.value,
        description: 'تم إضافة صورة',
        timestamp: DateTime.now(),
      );

      await _addTrackingUpdate(trackingUpdate, photoUrl: url);
      _showSuccessSnackbar('تم رفع الصورة');
    } catch (e) {
      _showErrorSnackbar('فشل في رفع الصورة');
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> uploadDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null) {
        _showSuccessSnackbar('تم اختيار المستند');
      }
    } catch (e) {
      _showErrorSnackbar('فشل في اختيار المستند');
    }
  }

  Future<void> reportIssue(String issue) async {
    try {
      isUpdating.value = true;
      final trackingUpdate = TrackingUpdate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        status: load.value!.status,
        location: currentLocation.value,
        description: 'مشكلة: $issue',
        timestamp: DateTime.now(),
      );
      await _addTrackingUpdate(trackingUpdate);
      _showSuccessSnackbar('تم تسجيل المشكلة');
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> addCustomUpdate(String description) async {
    try {
      isUpdating.value = true;
      final trackingUpdate = TrackingUpdate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        status: load.value!.status,
        location: currentLocation.value,
        description: description,
        timestamp: DateTime.now(),
      );
      await _addTrackingUpdate(trackingUpdate);
      _showSuccessSnackbar('تم إضافة التحديث');
    } finally {
      isUpdating.value = false;
    }
  }

  void _stopLocationTracking() {
    isTracking.value = false;
    _positionStreamSubscription?.cancel();
    _locationUpdateTimer?.cancel();
  }

  Future<void> _updateLoadStatus(
    LoadStatus status,
    TrackingUpdate update,
  ) async {
    try {
      print('📝 Updating load status to: ${status.name}');

      final batch = FirebaseFirestore.instance.batch();
      final loadRef = FirebaseFirestore.instance
          .collection('loads')
          .doc(loadId);

      batch.update(loadRef, {
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
        'trackingUpdates': FieldValue.arrayUnion([update.toMap()]),
      });

      await batch.commit();
      print('✅ Load status updated successfully');
    } catch (e) {
      print('❌ Error updating load status: $e');
      rethrow;
    }
  }

  Future<void> _addTrackingUpdate(
    TrackingUpdate update, {
    String? photoUrl,
  }) async {
    try {
      final updateData = {
        'trackingUpdates': FieldValue.arrayUnion([update.toMap()]),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (photoUrl != null) {
        updateData['documents'] = FieldValue.arrayUnion([photoUrl]);
      }

      await FirebaseFirestore.instance
          .collection('loads')
          .doc(loadId)
          .update(updateData);
    } catch (e) {
      print('Error adding update: $e');
      rethrow;
    }
  }

  Future<void> refreshData() async {
    await loadLoadDetails();
    _showSuccessSnackbar('تم تحديث البيانات');
  }

  void callCustomer() {
    final phone = load.value?.contactPhone ?? '';
    if (phone.isNotEmpty) {
      print('Calling: $phone');
    } else {
      _showErrorSnackbar('رقم الهاتف غير متوفر');
    }
  }

  void navigateToLocation(String type) {
    print('Navigate to: $type');
  }

  Future<bool> _showConfirmationDialog(String title, String content) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'نجح',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}
