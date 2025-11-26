import 'package:get/get.dart';
import '../routes/app_pages.dart';
import 'AppController.dart';
import 'AuthController.dart';

class SplashController extends GetxController {
  final AppController _appController = Get.find<AppController>();
  final AuthController _authController = Get.find<AuthController>();

  @override
  void onInit() {
    super.onInit();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    try {
      print('SplashController: Starting navigation logic');

      // Wait for 2 seconds to show splash screen
      await Future.delayed(const Duration(seconds: 2));

      // Wait a bit more for auth state to initialize
      await Future.delayed(const Duration(milliseconds: 500));

      print('SplashController: Auth state: ${_authController.authState.value}');
      print('SplashController: Is logged in: ${_authController.isLoggedIn}');
      print(
        'SplashController: Has driver data: ${_authController.hasDriverData}',
      );
      print(
        'SplashController: Is first time: ${_appController.isFirstTime.value}',
      );

      // Check authentication state more robustly
      if (_authController.isAuthenticated && _authController.hasDriverData) {
        // Check verification status
        if (_authController.isVerificationPending) {
          print(
            'SplashController: User authenticated but verification pending, navigating to PENDING_VERIFICATION',
          );
          Get.offAllNamed(Routes.PENDING_VERIFICATION);
        } else if (_authController.isVerified) {
          print(
            'SplashController: User is authenticated and verified, navigating to MAIN',
          );
          Get.offAllNamed(Routes.MAIN);
        } else {
          print(
            'SplashController: User authenticated but verification status unknown, navigating to MAIN',
          );
          Get.offAllNamed(Routes.MAIN);
        }
      } else if (_authController.authState.value == AuthState.loading) {
        // Wait for auth state to resolve
        print('SplashController: Auth state is loading, waiting...');
        await _waitForAuthStateResolution();
      } else if (_appController.isFirstTime.value) {
        // Show onboarding for first-time users
        print('SplashController: First time user, navigating to ONBOARDING');
        Get.offAllNamed(Routes.ONBOARDING);
      } else {
        // Go to login
        print('SplashController: Not authenticated, navigating to LOGIN');
        Get.offAllNamed(Routes.LOGIN);
      }
    } catch (e) {
      print('SplashController Error: $e');
      // Fallback to login if there's any error
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  /// Wait for auth state to resolve from loading state
  Future<void> _waitForAuthStateResolution() async {
    int attempts = 0;
    const maxAttempts = 10; // Maximum 5 seconds wait (500ms * 10)

    while (_authController.authState.value == AuthState.loading &&
        attempts < maxAttempts) {
      await Future.delayed(const Duration(milliseconds: 500));
      attempts++;
      print('SplashController: Waiting for auth resolution, attempt $attempts');
    }

    // After waiting, decide where to navigate
    if (_authController.isAuthenticated && _authController.hasDriverData) {
      // Check verification status
      if (_authController.isVerificationPending) {
        print(
          'SplashController: Auth resolved - verification pending, navigating to PENDING_VERIFICATION',
        );
        Get.offAllNamed(Routes.PENDING_VERIFICATION);
      } else if (_authController.isVerified) {
        print('SplashController: Auth resolved - verified, navigating to MAIN');
        Get.offAllNamed(Routes.MAIN);
      } else {
        print('SplashController: Auth resolved - navigating to MAIN');
        Get.offAllNamed(Routes.MAIN);
      }
    } else if (_appController.isFirstTime.value) {
      print(
        'SplashController: Auth resolved - first time user, navigating to ONBOARDING',
      );
      Get.offAllNamed(Routes.ONBOARDING);
    } else {
      print(
        'SplashController: Auth resolved - not authenticated, navigating to LOGIN',
      );
      Get.offAllNamed(Routes.LOGIN);
    }
  }
}
