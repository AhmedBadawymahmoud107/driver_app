import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/controllers/AppController.dart';
import 'app/controllers/AuthController.dart';
import 'app/controllers/DriverController.dart';
import 'app/controllers/LocationController.dart';
import 'app/controllers/NotificationController.dart';
import 'app/routes/app_pages.dart';
import 'app/services/NotificationService.dart';
import 'app/theme/app_theme.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase initialization error: $e');
  }

  // Initialize GetStorage
  try {
    await GetStorage.init();
  } catch (e) {
    print('GetStorage initialization error: $e');
  }

  // Initialize Awesome Notifications
  try {
    await NotificationService.initialize();
  } catch (e) {
    print('Notification service initialization error: $e');
  }

  // Set up Firebase Crashlytics
  if (!kDebugMode) {
    FlutterError.onError = (FlutterErrorDetails details) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // Set preferred orientations
  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } catch (e) {
    print('System chrome orientation error: $e');
  }

  // Initialize global controllers with better memory management
  _initializeGlobalControllers();

  runApp(const FreightDriverApp());
}

void _initializeGlobalControllers() {
  try {
    // Use lazyPut for better memory management
    Get.lazyPut<AppController>(() => AppController(), fenix: true);
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<DriverController>(() => DriverController(), fenix: true);
    Get.lazyPut<LocationController>(() => LocationController(), fenix: true);
    Get.lazyPut<NotificationController>(() => NotificationController(), fenix: true);
    // Get.lazyPut<LoadController>(() => LoadController(), fenix: true);
  } catch (e) {
    print('Controller initialization error: $e');
  }
}

class FreightDriverApp extends StatelessWidget {
  const FreightDriverApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Freight Driver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
      locale: Get.deviceLocale,
      fallbackLocale: const Locale('en', 'US'),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
      // Global error handling
      unknownRoute: GetPage(
        name: '/notfound',
        page: () => const Scaffold(
          body: Center(
            child: Text('Page not found'),
          ),
        ),
      ),
    );
  }
}

// Error Controller for global error handling
class ErrorController extends GetxController {
  var lastError = ''.obs;
  var errorCount = 0.obs;

  void recordError(String error) {
    lastError.value = error;
    errorCount.value++;
    print('Global error recorded: $error');
  }

  void showErrorDialog(String title, String message) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}