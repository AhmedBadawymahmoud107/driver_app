import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:async';
import '../models/driver_model.dart';
import '../routes/app_pages.dart';
import '../services/firestore_service.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GetStorage _storage = GetStorage();

  // Observable variables
  var isLoading = false.obs;
  var currentDriver = Rxn<DriverModel>();
  var authState = AuthState.initial.obs;
  var isToggling = false.obs;

  // Constants
  static const String _driverStorageKey = 'cached_driver_data';
  static const String _authStateKey = 'auth_state';

  // Real-time listener subscription
  StreamSubscription<DocumentSnapshot>? _driverStatusSubscription;
  bool _isUpdatingStatus = false; // Flag to prevent listener conflicts

  @override
  void onInit() {
    super.onInit();
    print('AuthController: Initializing...');
    _initializeAuthState();
    _setupAuthListener();
  }

  void _initializeAuthState() {
    try {
      final cachedDriverData = _storage.read(_driverStorageKey);
      if (cachedDriverData != null) {
        currentDriver.value = DriverModel.fromMap(Map<String, dynamic>.from(cachedDriverData));
        print('AuthController: Loaded cached driver: ${currentDriver.value?.name}');
      }

      final savedAuthState = _storage.read(_authStateKey);
      if (savedAuthState != null) {
        authState.value = AuthState.values.firstWhere(
              (state) => state.toString() == savedAuthState,
          orElse: () => AuthState.initial,
        );
      }
    } catch (e) {
      print('AuthController: Error during initialization: $e');
      authState.value = AuthState.initial;
      _showError('خطأ في تحميل البيانات المحفوظة');
    }
  }

  Future<bool> toggleAvailability() async {
    if (isToggling.value) {
      print('AuthController: Toggle already in progress');
      return false;
    }

    try {
      isToggling.value = true;
      _isUpdatingStatus = true; // Prevent listener interference

      final driver = currentDriver.value;
      if (driver == null) {
        print('AuthController: No driver found');
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      final currentStatus = driver.availabilityStatus;
      print('AuthController: Current status: $currentStatus');

      String newStatus;
      switch (currentStatus) {
        case 'available':
          newStatus = 'offline';
          break;
        case 'offline':
          newStatus = 'available';
          break;
        case 'busy':
          newStatus = await _showBusyStatusDialog() ?? currentStatus;
          break;
        case 'emergency':
          _showError('لا يمكن تغيير الحالة أثناء حالة الطوارئ');
          return false;
        default:
          newStatus = 'available';
      }

      if (newStatus == currentStatus) {
        print('AuthController: No status change needed');
        return false;
      }

      print('AuthController: Changing from $currentStatus to $newStatus');

      // Update UI immediately for better UX
      final tempDriver = _createUpdatedDriver(driver, newStatus);
      currentDriver.value = tempDriver;
      update(); // Force UI rebuild

      print('AuthController: UI updated to: ${currentDriver.value?.availabilityStatus}');

      // Update backend
      DriverAvailabilityStatus statusEnum = _convertStatusToEnum(newStatus);
      final success = await FirestoreService.updateDriverAvailability(statusEnum);

      if (success) {
        // Save to storage
        await _storage.write(_driverStorageKey, tempDriver.toMap());
        print('AuthController: Backend update successful');
        _showSuccess(newStatus == 'available' ? 'أصبحت متاحاً للعمل' : 'أصبحت غير متصل');
        return true;
      } else {
        // Revert UI changes on failure
        currentDriver.value = driver;
        update();
        _showError('فشل في تحديث حالة التوفر');
        return false;
      }
    } catch (e) {
      print('AuthController: Error in toggleAvailability: $e');
      _showError('حدث خطأ أثناء تغيير حالة التوفر');
      return false;
    } finally {
      isToggling.value = false;
      // Re-enable listener after a short delay
      Timer(const Duration(seconds: 2), () {
        _isUpdatingStatus = false;
      });
    }
  }

  DriverModel _createUpdatedDriver(DriverModel driver, String newStatus) {
    // Create a new driver object with updated status
    return DriverModel(
      firebaseUid: driver.firebaseUid,
      name: driver.name,
      email: driver.email,
      phone: driver.phone,
      address: driver.address,
      availabilityStatus: newStatus, // Updated status
      cancellationRate: driver.cancellationRate,
      cancelledRides: driver.cancelledRides,
      city: driver.city,
      completedRides: driver.completedRides,
      completionRate: driver.completionRate,
      country: driver.country,
      createdAt: driver.createdAt,
      dateOfBirth: driver.dateOfBirth,
      gender: driver.gender,
      issuingState: driver.issuingState,
      joinDate: driver.joinDate,
      lastActive: driver.lastActive,
      lastModifiedBy: driver.lastModifiedBy,
      latitude: driver.latitude,
      licenseClass: driver.licenseClass,
      licenseExpiry: driver.licenseExpiry,
      licenseNumber: driver.licenseNumber,
      licenseType: driver.licenseType,
      locationAddress: driver.locationAddress,
      longitude: driver.longitude,
      postalCode: driver.postalCode,
      rating: driver.rating,
      state: driver.state,
      status: driver.status,
      syncUpdatedAt: DateTime.now().toIso8601String(),
      totalEarnings: driver.totalEarnings,
      totalRides: driver.totalRides,
      updatedAt: DateTime.now().toString(),
      verificationStatus: driver.verificationStatus,
      verifiedAt: driver.verifiedAt,
      vehicleIds: driver.vehicleIds,
      totalVehicles: driver.totalVehicles,
    );
  }

  DriverAvailabilityStatus _convertStatusToEnum(String status) {
    switch (status) {
      case 'available':
        return DriverAvailabilityStatus.available;
      case 'busy':
        return DriverAvailabilityStatus.busy;
      case 'offline':
        return DriverAvailabilityStatus.offline;
      case 'on_trip':
        return DriverAvailabilityStatus.onTrip;
      case 'emergency':
        return DriverAvailabilityStatus.emergency;
      default:
        return DriverAvailabilityStatus.offline;
    }
  }

  void _listenToDriverStatus() {
    final driver = currentDriver.value;
    if (driver?.firebaseUid != null) {
      _driverStatusSubscription?.cancel();

      _driverStatusSubscription = FirebaseFirestore.instance
          .collection('drivers')
          .doc(driver!.firebaseUid)
          .snapshots()
          .listen((snapshot) {
        // Skip updates while we're manually updating status
        if (_isUpdatingStatus) {
          print('AuthController: Skipping listener update during manual update');
          return;
        }

        if (snapshot.exists) {
          final data = snapshot.data() as Map<String, dynamic>;
          final newStatus = data['availabilityStatus'] as String?;

          if (newStatus != null && newStatus != driver.availabilityStatus) {
            print('AuthController: Real-time update from ${driver.availabilityStatus} to $newStatus');

            final updatedDriver = _createUpdatedDriver(driver, newStatus);
            currentDriver.value = updatedDriver;
            _storage.write(_driverStorageKey, updatedDriver.toMap());
            update();

            print('AuthController: Status synchronized to $newStatus');
          }
        }
      });
    }
  }

  Future<String?> _showBusyStatusDialog() async {
    return await Get.dialog<String>(
      AlertDialog(
        title: const Text('تغيير حالة التوفر', textDirection: TextDirection.rtl),
        content: const Text(
          'حالتك الحالية: مشغول\nإلى أي حالة تريد التغيير؟',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', textDirection: TextDirection.rtl),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: 'available'),
            child: const Text('متاح', textDirection: TextDirection.rtl),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: 'offline'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
            child: const Text('غير متصل', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'available':
        return 'متاح';
      case 'busy':
        return 'مشغول';
      case 'offline':
        return 'غير متصل';
      case 'on_trip':
        return 'في رحلة';
      case 'emergency':
        return 'طوارئ';
      default:
        return 'غير محدد';
    }
  }

  Future<bool> updateDriverStatus(String status) async {
    try {
      final driver = currentDriver.value;
      if (driver == null) return false;

      DriverAvailabilityStatus statusEnum = _convertStatusToEnum(status);
      final success = await FirestoreService.updateDriverAvailability(statusEnum);

      if (success) {
        final updatedDriver = _createUpdatedDriver(driver, status);
        currentDriver.value = updatedDriver;
        _storage.write(_driverStorageKey, updatedDriver.toMap());
        update();
      }

      return success;
    } catch (e) {
      print('AuthController: Error updating driver status: $e');
      return false;
    }
  }

  // Helper getters
  bool get isAvailable => currentDriver.value?.availabilityStatus == 'available';
  bool get isBusy => currentDriver.value?.availabilityStatus == 'busy';
  bool get isOffline => currentDriver.value?.availabilityStatus == 'offline';
  bool get isOnTrip => currentDriver.value?.availabilityStatus == 'on_trip';
  bool get isInEmergency => currentDriver.value?.availabilityStatus == 'emergency';

  String get currentStatusText {
    final driver = currentDriver.value;
    if (driver == null) return 'غير محدد';
    return _getStatusText(driver.availabilityStatus);
  }

  void _setupAuthListener() {
    _auth.authStateChanges().listen(
      _onAuthStateChanged,
      onError: (error) {
        print('AuthController: Auth state change error: $error');
        _handleAuthError(error);
      },
    );
  }

  void _onAuthStateChanged(User? user) async {
    print('AuthController: Auth state changed - User: ${user?.email ?? 'null'}');

    try {
      if (user != null) {
        print('AuthController: User signed in - UID: ${user.uid}');
        authState.value = AuthState.authenticated;
        await _loadDriverData(user.uid);
        _listenToDriverStatus();
        _saveAuthState();
      } else {
        print('AuthController: User signed out');
        authState.value = AuthState.unauthenticated;
        currentDriver.value = null;
        _driverStatusSubscription?.cancel();
        _clearUserData();
      }
    } catch (e) {
      print('AuthController: Error handling auth state change: $e');
      _handleAuthError(e);
    }
  }

  Future<void> _loadDriverData(String firebaseUid) async {
    try {
      print('AuthController: Loading driver data for UID: $firebaseUid');

      final driverModel = await FirestoreService.getDriverProfile(firebaseUid);

      if (driverModel != null) {
        currentDriver.value = driverModel;
        _storage.write(_driverStorageKey, driverModel.toMap());
        print('AuthController: Driver data loaded - Name: ${driverModel.name}');
      } else {
        print('AuthController: Driver document not found for UID: $firebaseUid');
        _showError('لم يتم العثور على بيانات السائق');
      }
    } catch (e) {
      print('AuthController: Error loading driver data: $e');
      _handleDataLoadError(e);
    }
  }

  Future<bool> login(String email, String password) async {
    if (!_validateLoginInput(email, password)) return false;

    try {
      _setLoadingState(true);
      authState.value = AuthState.loading;

      UserCredential credential = await _auth
          .signInWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 30));

      if (credential.user != null) {
        await Future.delayed(const Duration(milliseconds: 1000));

        if (currentDriver.value != null) {
          Get.offAllNamed(Routes.MAIN);
          _showSuccess('تم تسجيل الدخول بنجاح! أهلاً بك مرة أخرى.');
          return true;
        } else {
          await _auth.signOut();
          _showError('لم يتم العثور على حساب سائق مرتبط بهذا البريد الإلكتروني');
          return false;
        }
      } else {
        _showError('فشل في المصادقة. يرجى المحاولة مرة أخرى.');
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _showError(_getErrorMessage(e.code));
      return false;
    } catch (e) {
      _showError('حدث خطأ غير متوقع أثناء تسجيل الدخول.');
      return false;
    } finally {
      _setLoadingState(false);
      if (authState.value == AuthState.loading) {
        authState.value = AuthState.unauthenticated;
      }
    }
  }

  Future<bool> register(String email, String password, String name, {
    Map<String, dynamic>? additionalData,
  }) async {
    if (!_validateRegistrationInput(email, password, name)) return false;

    try {
      _setLoadingState(true);
      authState.value = AuthState.loading;

      UserCredential credential = await _auth
          .createUserWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 30));

      if (credential.user != null) {
        await _createDriverDocument(credential.user!.uid, email.trim(), name.trim(), additionalData);
        await credential.user!.updateDisplayName(name.trim());
        await Future.delayed(const Duration(milliseconds: 1000));

        Get.offAllNamed(Routes.MAIN);
        _showSuccess('تم إنشاء الحساب بنجاح! مرحباً بك كسائق جديد.');
        return true;
      } else {
        _showError('فشل في إنشاء الحساب. يرجى المحاولة مرة أخرى.');
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _showError(_getErrorMessage(e.code));
      return false;
    } catch (e) {
      _showError('حدث خطأ غير متوقع أثناء إنشاء الحساب.');
      return false;
    } finally {
      _setLoadingState(false);
      if (authState.value == AuthState.loading) {
        authState.value = AuthState.unauthenticated;
      }
    }
  }

  Future<void> _createDriverDocument(
      String firebaseUid,
      String email,
      String name,
      Map<String, dynamic>? additionalData,
      ) async {
    try {
      final now = DateTime.now();
      final dateFormatter = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final dateTimeFormatter = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

      final driverModel = DriverModel(
        firebaseUid: firebaseUid,
        name: name,
        email: email,
        phone: additionalData?['phone'] ?? '',
        address: additionalData?['address'],
        availabilityStatus: 'offline',
        cancellationRate: 0.0,
        cancelledRides: 0,
        city: additionalData?['city'] ?? '',
        completedRides: 0,
        completionRate: 0.0,
        country: additionalData?['country'] ?? 'Egypt',
        createdAt: dateTimeFormatter,
        dateOfBirth: additionalData?['dateOfBirth'] ?? '',
        gender: additionalData?['gender'] ?? '',
        issuingState: additionalData?['issuingState'] ?? '',
        joinDate: dateFormatter,
        lastActive: null,
        lastModifiedBy: 'system',
        latitude: null,
        licenseClass: additionalData?['licenseClass'] ?? '',
        licenseExpiry: additionalData?['licenseExpiry'] ?? '',
        licenseNumber: additionalData?['licenseNumber'] ?? '',
        licenseType: additionalData?['licenseType'] ?? '',
        locationAddress: '',
        longitude: null,
        postalCode: additionalData?['postalCode'] ?? '',
        rating: '5.00',
        state: additionalData?['state'] ?? '',
        status: 'active',
        syncUpdatedAt: now.toIso8601String(),
        totalEarnings: '0.00',
        totalRides: 0,
        updatedAt: dateTimeFormatter,
        verificationStatus: 'pending',
        verifiedAt: null,
        vehicleIds: [],
        totalVehicles: 0,
      );

      final success = await FirestoreService.createDriverProfile(driverModel);

      if (success) {
        currentDriver.value = driverModel;
        _storage.write(_driverStorageKey, driverModel.toMap());
      } else {
        throw Exception('Failed to create driver profile in Firestore');
      }
    } catch (e) {
      throw Exception('فشل في إنشاء ملف السائق: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    try {
      _setLoadingState(true);
      _driverStatusSubscription?.cancel();
      await _auth.signOut().timeout(const Duration(seconds: 10));
      _clearUserData();
      Get.offAllNamed(Routes.LOGIN);
      _showSuccess('تم تسجيل الخروج بنجاح. نراك قريباً!');
    } catch (e) {
      _showError('فشل في تسجيل الخروج. يرجى المحاولة مرة أخرى.');
    } finally {
      _setLoadingState(false);
    }
  }

  Future<bool> resetPassword(String email) async {
    if (email.trim().isEmpty || !GetUtils.isEmail(email.trim())) {
      _showError('يرجى إدخال عنوان بريد إلكتروني صحيح.');
      return false;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email.trim()).timeout(const Duration(seconds: 15));
      _showSuccess('تم إرسال رابط إعادة تعيين كلمة المرور إلى $email.');
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(_getErrorMessage(e.code));
      return false;
    } catch (e) {
      _showError('فشل في إرسال رابط إعادة تعيين كلمة المرور.');
      return false;
    }
  }

  bool _validateLoginInput(String email, String password) {
    if (email.trim().isEmpty || !GetUtils.isEmail(email.trim()) || password.isEmpty || password.length < 6) {
      _showError('البريد الإلكتروني أو كلمة المرور غير صحيحة.');
      return false;
    }
    return true;
  }

  bool _validateRegistrationInput(String email, String password, String name) {
    if (name.trim().isEmpty || name.trim().length < 2) {
      _showError('الاسم يجب أن يكون حرفين على الأقل.');
      return false;
    }
    return _validateLoginInput(email, password);
  }

  void _setLoadingState(bool loading) => isLoading.value = loading;
  void _saveAuthState() => _storage.write(_authStateKey, authState.value.toString());

  void _clearUserData() {
    _storage.remove(_driverStorageKey);
    _storage.remove(_authStateKey);
    currentDriver.value = null;
  }

  void _handleAuthError(dynamic error) {
    authState.value = AuthState.error;
    currentDriver.value = null;
    _showError('حدث خطأ في المصادقة.');
  }

  void _handleDataLoadError(dynamic error) {
    _showError('فشل في تحميل بيانات المستخدم.');
  }

  void _showSuccess(String message) {
    Get.snackbar('نجح', message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        icon: const Icon(Icons.check_circle, color: Colors.green));
  }

  void _showError(String message) {
    Get.snackbar('خطأ', message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        icon: const Icon(Icons.error, color: Colors.red));
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found': return 'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.';
      case 'wrong-password': return 'كلمة المرور غير صحيحة.';
      case 'email-already-in-use': return 'يوجد حساب مرتبط بهذا البريد الإلكتروني بالفعل.';
      case 'weak-password': return 'كلمة المرور ضعيفة جداً.';
      case 'invalid-email': return 'تنسيق البريد الإلكتروني غير صحيح.';
      default: return 'فشلت المصادقة. يرجى المحاولة مرة أخرى.';
    }
  }

  bool get isLoggedIn => _auth.currentUser != null;
  bool get isAuthenticated => authState.value == AuthState.authenticated;
  bool get hasDriverData => currentDriver.value != null;
  String? get currentUserEmail => currentDriver.value?.email;
  String? get currentUserId => _auth.currentUser?.uid;
  String? get driverName => currentDriver.value?.name;
  String? get driverPhone => currentDriver.value?.phone;
  bool get isDriverVerified => currentDriver.value?.isVerified ?? false;

  @override
  void onClose() {
    _driverStatusSubscription?.cancel();
    super.onClose();
  }
}

enum AuthState { initial, loading, authenticated, unauthenticated, error }