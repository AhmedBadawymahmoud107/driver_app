// // controller_initialization.dart
// // This file shows how to properly initialize and use all controllers together
//
// import 'package:get/get.dart';
// import '../models/driver_model.dart';
// import 'AuthController.dart';
// import 'DriverController.dart';
// import 'LoadController.dart';
// import 'LocationController.dart';
// import 'MainController.dart';
// import 'NotificationController.dart';
//
//
// class ControllerInitialization {
//   /// Initialize all controllers in the correct order
//   /// Call this in your main.dart before running the app
//   static Future<void> initializeControllers() async {
//
//     // 1. Initialize Core Controllers First
//     // These are always needed regardless of auth status
//     Get.put(AuthController(), permanent: true);
//     Get.put(NotificationController(), permanent: true);
//     Get.put(LocationController(), permanent: true);
//
//     // 2. Initialize Main Controller
//     // This will handle the initialization of other controllers based on auth state
//     Get.put(MainController(), permanent: true);
//
//     print('Controllers initialized successfully');
//   }
//
//   /// Initialize driver-specific controllers (called when user logs in)
//   static void initializeDriverControllers() {
//     if (!Get.isRegistered<DriverController>()) {
//       Get.put(DriverController());
//     }
//     if (!Get.isRegistered<LoadController>()) {
//       Get.put(LoadController());
//     }
//   }
//
//   /// Clean up driver-specific controllers (called when user logs out)
//   static void cleanupDriverControllers() {
//     if (Get.isRegistered<DriverController>()) {
//       Get.delete<DriverController>();
//     }
//     if (Get.isRegistered<LoadController>()) {
//       Get.delete<LoadController>();
//     }
//   }
//
//   /// Get controller instances safely
//   static T? getController<T extends GetxController>() {
//     try {
//       return Get.find<T>();
//     } catch (e) {
//       print('Controller $T not found: $e');
//       return null;
//     }
//   }
// }
//
// // Example usage in main.dart:
// /*
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Initialize Firebase
//   await Firebase.initializeApp();
//
//   // Initialize Notifications
//   await NotificationService.initialize();
//
//   // Initialize Controllers
//   await ControllerInitialization.initializeControllers();
//
//   runApp(MyApp());
// }
// */
//
// // Example usage in a view:
// /*
// class HomeView extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     // Get controllers
//     final mainController = Get.find<MainController>();
//     final authController = Get.find<AuthController>();
//     final driverController = ControllerInitialization.getController<DriverController>();
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Obx(() => Text('Hello ${mainController.currentDriverName}')),
//         actions: [
//           Obx(() => Badge(
//             label: Text('${mainController.unreadNotifications}'),
//             child: IconButton(
//               icon: Icon(Icons.notifications),
//               onPressed: () => Get.toNamed('/notifications'),
//             ),
//           )),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Availability Toggle
//           Obx(() => SwitchListTile(
//             title: Text('Available for loads'),
//             subtitle: Text(driverController?.availabilityStatus.value.displayName ?? 'Offline'),
//             value: mainController.isDriverOnline,
//             onChanged: mainController.canGoOnline
//               ? (_) => mainController.toggleAvailability()
//               : null,
//           )),
//
//           // Driver Stats
//           if (driverController != null)
//             Obx(() => Card(
//               child: Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     Text('Rating: ${driverController.currentRating.toStringAsFixed(1)}⭐'),
//                     Text('Total Rides: ${driverController.totalRides}'),
//                     Text('Earnings: ₹${driverController.totalEarnings.toStringAsFixed(0)}'),
//                   ],
//                 ),
//               ),
//             )),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: mainController.refreshData,
//         child: Icon(Icons.refresh),
//       ),
//     );
//   }
// }
// */
// //
// // // Example controller communication:
// // class ControllerCommunicationExample {
// //   static void demonstrateControllerInteraction() {
// //     // Get controllers
// //     final authController = Get.find<AuthController>();
// //     final driverController = ControllerInitialization.getController<DriverController>();
// //     final locationController = Get.find<LocationController>();
// //     final notificationController = Get.find<NotificationController>();
// //     final loadController = ControllerInitialization.getController<LoadController>();
// //
// //     // Example: When driver goes online
// //     if (driverController != null) {
// //       driverController.updateAvailabilityStatus(AvailabilityStatus.available);
// //
// //       // This will automatically:
// //       // 1. Start location tracking via LocationController
// //       // 2. Show notification via NotificationController
// //       // 3. Update Firebase via DriverController
// //       // 4. Load available loads via LoadController
// //     }
// //
// //     // Example: When a new load becomes available
// //     if (loadController != null && notificationController != null) {
// //       // LoadController will automatically show notification for matching loads
// //       // NotificationController will handle the notification display and actions
// //     }
// //
// //     // Example: When user logs out
// //     authController.logout();
// //     // This will automatically:
// //     // 1. Clean up driver-specific controllers
// //     // 2. Stop location tracking
// //     // 3. Clear notifications
// //     // 4. Navigate to login screen
// //   }
// // }
//
// // Troubleshooting Guide
// class TroubleshootingGuide {
//   static void debugControllers() {
//     print('=== Controller Debug Info ===');
//
//     // Check if controllers are registered
//     print('AuthController: ${Get.isRegistered<AuthController>()}');
//     print('DriverController: ${Get.isRegistered<DriverController>()}');
//     print('LocationController: ${Get.isRegistered<LocationController>()}');
//     print('NotificationController: ${Get.isRegistered<NotificationController>()}');
//     print('LoadController: ${Get.isRegistered<LoadController>()}');
//     print('MainController: ${Get.isRegistered<MainController>()}');
//
//     // Check authentication state
//     try {
//       final authController = Get.find<AuthController>();
//       print('User authenticated: ${authController.isAuthenticated}');
//       print('User ID: ${authController.userId}');
//     } catch (e) {
//       print('AuthController not available: $e');
//     }
//
//     // Check location permissions
//     try {
//       final locationController = Get.find<LocationController>();
//       print('Location permission: ${locationController.hasLocationPermission.value}');
//       print('Location enabled: ${locationController.isLocationEnabled.value}');
//     } catch (e) {
//       print('LocationController not available: $e');
//     }
//
//     print('=== End Debug Info ===');
//   }
// }