import 'package:get/get.dart';

class LocationController extends GetxController {
  var hasLocationPermission = false.obs;
  var isLocationEnabled = false.obs;

  Future<void> getCurrentLocation() async {
    print('LocationController: Getting current location...');
    // Implement your location logic here
  }

  Future<void> stopLocationTracking() async {
    print('LocationController: Stopping location tracking...');
    // Implement your location logic here
  }
}