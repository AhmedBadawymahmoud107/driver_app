import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:driver_app/app/models/DriverActivityModel.dart';
import '../models/vehicle_model.dart';
import '../services/firestore_service.dart';
import '../controllers/AuthController.dart';
import '../controllers/VehicleInfoController.dart';
import '../controllers/MainController.dart';

class AddVehicleController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Form key and controllers
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController loadCapacityController = TextEditingController();
  final TextEditingController colorController = TextEditingController();
  final TextEditingController registrationExpiryController =
      TextEditingController();
  final TextEditingController insuranceExpiryController =
      TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Observable variables
  var selectedVehicleType = Rxn<VehicleType>();
  var selectedFuelType = FuelType.diesel.obs;
  var selectedMake = ''.obs;
  var selectedModel = ''.obs;
  var isLoading = false.obs;
  var isLoadingTypes = true.obs;
  var isActive = true.obs;

  // License images (front/back)
  final ImagePicker _imagePicker = ImagePicker();
  var licenseFrontUrl = RxnString();
  var licenseBackUrl = RxnString();
  var isUploadingLicense = false.obs;

  // Firebase data
  var vehicleTypes = <VehicleType>[].obs;
  var vehicleMakes = <Map<String, dynamic>>[].obs;
  var vehicleModels = <Map<String, dynamic>>[].obs;

  // Filtered models based on selected make
  var availableModels = <Map<String, dynamic>>[].obs;

  final List<FuelType> fuelTypes = [
    FuelType.diesel,
    FuelType.petrol,
    FuelType.electric,
    FuelType.hybrid,
  ];

  @override
  void onInit() {
    super.onInit();
    print('🚗 AddVehicleController: onInit() called');
    _loadAllDataFromFirebase();
    _setupValidation();
  }

  Future<void> _loadAllDataFromFirebase() async {
    try {
      isLoadingTypes.value = true;
      print('🔄 AddVehicleController: Loading all data from Firebase...');

      // Load all data in parallel
      await Future.wait([
        _loadVehicleTypesFromFirebase(),
        _loadVehicleMakesFromFirebase(),
        _loadVehicleModelsFromFirebase(),
      ]);

      print('✅ AddVehicleController: All data loaded successfully');
    } catch (e) {
      print('❌ AddVehicleController: Error loading data: $e');
      _showError('فشل في تحميل البيانات من السيرفر');
    } finally {
      isLoadingTypes.value = false;
    }
  }

  // استبدل هذه الدوال في AddVehicleController

  // استبدل هذه الدوال في AddVehicleController

  Future<void> _loadVehicleTypesFromFirebase() async {
    try {
      print('🔄 Loading vehicle types from Firebase...');

      final snapshot = await _firestore.collection('vehicle_types').get();

      print(
        '📦 Retrieved ${snapshot.docs.length} documents from vehicle_types',
      );

      if (snapshot.docs.isNotEmpty) {
        final types = <VehicleType>[];

        for (var doc in snapshot.docs) {
          try {
            final data = doc.data();
            print('📄 Document ${doc.id}: $data');

            // استخدم حقل type مباشرة
            String? typeString = data['type'] as String?;

            print('🔍 Type value: $typeString');

            if (typeString != null && typeString.isNotEmpty) {
              try {
                final vehicleType = VehicleTypeExtension.fromString(typeString);
                if (!types.contains(vehicleType)) {
                  types.add(vehicleType);
                  print('✅ Added type: ${vehicleType.displayName}');
                }
              } catch (e) {
                print('⚠️ Could not parse type: $typeString');
              }
            }
          } catch (e) {
            print('❌ Error parsing vehicle type doc ${doc.id}: $e');
          }
        }

        if (types.isNotEmpty) {
          vehicleTypes.value = types;
          selectedVehicleType.value = types.first;
          print('✅ Successfully loaded ${types.length} vehicle types');
        } else {
          print('⚠️ No valid types parsed, using defaults');
          _loadDefaultVehicleTypes();
        }
      } else {
        print('⚠️ No documents in vehicle_types, using defaults');
        _loadDefaultVehicleTypes();
      }
    } catch (e) {
      print('❌ Error loading vehicle types: $e');
      _loadDefaultVehicleTypes();
    }
  }

  Future<void> _loadVehicleMakesFromFirebase() async {
    try {
      print('🔄 Loading vehicle makes from Firebase...');

      final snapshot = await _firestore.collection('vehicle_makes').get();

      print(
        '📦 Retrieved ${snapshot.docs.length} documents from vehicle_makes',
      );

      if (snapshot.docs.isNotEmpty) {
        vehicleMakes.value = snapshot.docs.map((doc) {
          final data = doc.data();

          // استخدم البيانات كما هي من Firebase
          final makeData = {
            'id': doc.id,
            'name': data['name'] ?? '',
            'name_ar': data['name'] ?? '', // استخدم name مباشرة
          };

          print('✅ Make: ${makeData['name']} (ID: ${doc.id})');
          return makeData;
        }).toList();

        print('✅ Total makes loaded: ${vehicleMakes.length}');
      } else {
        print('⚠️ No vehicle makes found, using defaults');
        _loadDefaultMakes();
      }
    } catch (e) {
      print('❌ Error loading vehicle makes: $e');
      _loadDefaultMakes();
    }
  }

  Future<void> _loadVehicleModelsFromFirebase() async {
    try {
      print('🔄 Loading vehicle models from Firebase...');

      final snapshot = await _firestore.collection('vehicle_models').get();

      print(
        '📦 Retrieved ${snapshot.docs.length} documents from vehicle_models',
      );

      if (snapshot.docs.isNotEmpty) {
        vehicleModels.value = snapshot.docs.map((doc) {
          final data = doc.data();

          // استخدم البيانات كما هي
          final modelData = {
            'id': doc.id,
            'name': data['name'] ?? '',
            'name_ar': data['name'] ?? '', // استخدم name مباشرة
            'make_id':
                data['make_id']?.toString() ??
                data['vehicle_make_id']?.toString() ??
                '',
          };

          print(
            '✅ Model: ${modelData['name']} (make_id: ${modelData['make_id']})',
          );
          return modelData;
        }).toList();

        print('✅ Total models loaded: ${vehicleModels.length}');
      } else {
        print('⚠️ No vehicle models found, using defaults');
        _loadDefaultModels();
      }
    } catch (e) {
      print('❌ Error loading vehicle models: $e');
      _loadDefaultModels();
    }
  }

  void setMake(String makeId) {
    print('🏭 Setting make: $makeId');
    selectedMake.value = makeId;
    selectedModel.value = '';

    // Filter models based on selected make
    availableModels.value = vehicleModels.where((model) {
      final modelMakeId = model['make_id']?.toString() ?? '';
      return modelMakeId == makeId;
    }).toList();

    print('📋 Available models for $makeId: ${availableModels.length}');

    if (availableModels.isEmpty) {
      print('⚠️ No models found for make: $makeId');
    }
  }

  void _loadDefaultVehicleTypes() {
    print('📦 Loading default vehicle types...');
    vehicleTypes.value = [
      VehicleType.truck,
      VehicleType.van,
      VehicleType.pickup,
      VehicleType.trailer,
      VehicleType.container,
    ];
    selectedVehicleType.value = VehicleType.truck;
  }

  void _loadDefaultMakes() {
    print('📦 Loading default makes...');
    vehicleMakes.value = [
      {'id': 'toyota', 'name': 'Toyota', 'name_ar': 'تويوتا'},
      {'id': 'nissan', 'name': 'Nissan', 'name_ar': 'نيسان'},
      {'id': 'mitsubishi', 'name': 'Mitsubishi', 'name_ar': 'ميتسوبيشي'},
      {'id': 'isuzu', 'name': 'Isuzu', 'name_ar': 'إيسوزو'},
      {'id': 'hino', 'name': 'Hino', 'name_ar': 'هينو'},
      {'id': 'mercedes', 'name': 'Mercedes-Benz', 'name_ar': 'مرسيدس'},
      {'id': 'volvo', 'name': 'Volvo', 'name_ar': 'فولفو'},
    ];
  }

  void _loadDefaultModels() {
    print('📦 Loading default models...');
    vehicleModels.value = [
      {
        'id': 'hilux',
        'name': 'Hilux',
        'name_ar': 'هايلكس',
        'make_id': 'toyota',
      },
      {
        'id': 'landcruiser',
        'name': 'Land Cruiser',
        'name_ar': 'لاندكروزر',
        'make_id': 'toyota',
      },
      {
        'id': 'patrol',
        'name': 'Patrol',
        'name_ar': 'باترول',
        'make_id': 'nissan',
      },
      {
        'id': 'urvan',
        'name': 'Urvan',
        'name_ar': 'أورفان',
        'make_id': 'nissan',
      },
      {
        'id': 'l200',
        'name': 'L200',
        'name_ar': 'L200',
        'make_id': 'mitsubishi',
      },
      {
        'id': 'canter',
        'name': 'Canter',
        'name_ar': 'كانتر',
        'make_id': 'mitsubishi',
      },
    ];
  }

  void _setupValidation() {
    print('🔧 Setting up validation listeners');

    vehicleNumberController.addListener(() {
      final text = vehicleNumberController.text.toUpperCase();
      if (text != vehicleNumberController.text) {
        vehicleNumberController.value = vehicleNumberController.value.copyWith(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    });

    yearController.addListener(() {
      final text = yearController.text;
      if (text.length > 4) {
        yearController.text = text.substring(0, 4);
      }
    });
  }

  void setVehicleType(VehicleType type) {
    print('🚛 Setting vehicle type: $type');
    selectedVehicleType.value = type;

    // Auto-set load capacity based on vehicle type
    String newCapacity;
    switch (type) {
      case VehicleType.pickup:
        newCapacity = '1.5';
        break;
      case VehicleType.van:
        newCapacity = '3.0';
        break;
      case VehicleType.truck:
        newCapacity = '7.5';
        break;
      case VehicleType.trailer:
        newCapacity = '20.0';
        break;
      case VehicleType.container:
        newCapacity = '30.0';
        break;
    }

    loadCapacityController.text = newCapacity;
  }

  void setFuelType(FuelType type) {
    print('⛽ Setting fuel type: $type');
    selectedFuelType.value = type;
  }

  void setModel(String modelId) {
    print('🚗 Setting model: $modelId');
    selectedModel.value = modelId;
  }

  Future<void> selectDate(TextEditingController controller) async {
    print('📅 Opening date picker');

    try {
      final DateTime? pickedDate = await showDatePicker(
        context: Get.context!,
        initialDate: DateTime.now().add(const Duration(days: 365)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 3650)),
      );

      if (pickedDate != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
        controller.text = formattedDate;
        print('📅 Date selected: $formattedDate');
      }
    } catch (e) {
      print('❌ Error opening date picker: $e');
      _showError('حدث خطأ في فتح التقويم');
    }
  }

  Future<void> addVehicle() async {
    print('🚀 Starting addVehicle process');

    if (!formKey.currentState!.validate()) {
      print('❌ Form validation failed');
      _showError('يرجى تصحيح الأخطاء في النموذج');
      return;
    }

    if (selectedVehicleType.value == null) {
      _showError('يرجى اختيار نوع المركبة');
      return;
    }

    if (selectedMake.value.isEmpty) {
      _showError('يرجى اختيار العلامة التجارية');
      return;
    }

    if (selectedModel.value.isEmpty) {
      _showError('يرجى اختيار الموديل');
      return;
    }

    try {
      isLoading.value = true;

      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      final yearInt = int.tryParse(yearController.text.trim());
      final capacityDouble = double.tryParse(
        loadCapacityController.text.trim(),
      );

      if (yearInt == null) {
        _showError('سنة الصنع غير صحيحة');
        return;
      }

      if (capacityDouble == null) {
        _showError('حمولة المركبة غير صحيحة');
        return;
      }

      // Get brand and model names
      final makeName =
          vehicleMakes.firstWhere(
            (m) => m['id'] == selectedMake.value,
          )['name_ar'] ??
          selectedMake.value;
      final modelName =
          vehicleModels.firstWhere(
            (m) => m['id'] == selectedModel.value,
          )['name_ar'] ??
          selectedModel.value;

      // Ensure license images uploaded
      if (licenseFrontUrl.value == null || licenseFrontUrl.value!.isEmpty) {
        _showError('يرجى رفع صورة رخصة المركبة (الوجه الأمامي)');
        return;
      }
      if (licenseBackUrl.value == null || licenseBackUrl.value!.isEmpty) {
        _showError('يرجى رفع صورة رخصة المركبة (الوجه الخلفي)');
        return;
      }

      final vehicle = VehicleModel(
        id: '',
        driverId: driver.firebaseUid,
        vehicleNumber: vehicleNumberController.text.trim().toUpperCase(),
        vehicleType: selectedVehicleType.value!,
        brand: makeName,
        model: modelName,
        year: yearInt,
        loadCapacity: capacityDouble,
        fuelType: selectedFuelType.value,
        color: colorController.text.trim(),
        registrationExpiry: _parseDate(
          registrationExpiryController.text.trim(),
        ),
        insuranceExpiry: _parseDate(insuranceExpiryController.text.trim()),
        isActive: isActive.value,
        approvalStatus: VehicleApprovalStatus.pending, // Set to pending status
        licenseFrontUrl: licenseFrontUrl.value,
        licenseBackUrl: licenseBackUrl.value,
        notes: notesController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      print('🏗️ VehicleModel created');

      final validationErrors = _validateVehicleData(vehicle);
      if (validationErrors.isNotEmpty) {
        _showError(validationErrors.values.first);
        return;
      }

      final isDuplicate = await _checkDuplicateVehicleNumber(
        vehicle.vehicleNumber,
      );
      if (isDuplicate) {
        _showError('رقم المركبة مسجل مسبقاً');
        return;
      }

      final vehicleId = await FirestoreService.addVehicle(vehicle);

      if (vehicleId != null && vehicleId.isNotEmpty) {
        print('✅ Vehicle added: $vehicleId');

        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.vehicleAdded,
          'تم إضافة مركبة جديدة: ${vehicle.vehicleNumber}',
          metadata: {
            'vehicle_id': vehicleId,
            'vehicle_number': vehicle.vehicleNumber,
            'vehicle_type': vehicle.vehicleType.name,
            'brand': makeName,
            'model': modelName,
          },
        );

        try {
          final vehicleInfoController = Get.find<VehicleInfoController>();
          await vehicleInfoController.loadVehicles();
        } catch (e) {
          print('⚠️ Failed to refresh vehicles: $e');
        }

        _showSuccess('تم إضافة المركبة بنجاح');
        _clearForm();

        // Navigate to main screen and switch to home tab
        Get.offAllNamed('/main');

        // Wait a bit for the navigation to complete, then switch to home tab
        Future.delayed(const Duration(milliseconds: 500), () {
          try {
            if (Get.isRegistered<MainController>()) {
              final mainController = Get.find<MainController>();
              mainController.changeTab(0);
            }
          } catch (e) {
            print('⚠️ Failed to switch to home tab: $e');
          }
        });
      } else {
        _showError('فشل في إضافة المركبة');
      }
    } catch (e, stackTrace) {
      print('💥 Error: $e');
      print('📚 Stack: $stackTrace');
      _showError('حدث خطأ أثناء إضافة المركبة');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickLicenseImage({required bool isFront}) async {
    try {
      final ImageSource? source = await Get.dialog<ImageSource>(
        AlertDialog(
          title: const Text('اختر مصدر الصورة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('الكاميرا'),
                onTap: () => Get.back(result: ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('المعرض'),
                onTap: () => Get.back(result: ImageSource.gallery),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          ],
        ),
      );

      if (source == null) return;

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );

      if (image == null) return;

      isUploadingLicense.value = true;

      final file = File(image.path);
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      final fileName =
          'vehicle_license_${isFront ? 'front' : 'back'}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await FirestoreService.uploadDocument(
        driver.firebaseUid,
        fileName,
        file,
      );

      if (url != null) {
        if (isFront) {
          licenseFrontUrl.value = url;
        } else {
          licenseBackUrl.value = url;
        }
        _showSuccess('تم رفع الصورة بنجاح');
      } else {
        _showError('فشل في رفع الصورة');
      }
    } catch (e) {
      _showError('حدث خطأ أثناء اختيار/رفع الصورة');
    } finally {
      isUploadingLicense.value = false;
    }
  }

  Future<bool> _checkDuplicateVehicleNumber(String vehicleNumber) async {
    try {
      final currentDriverId = _authController.currentDriver.value?.firebaseUid;
      if (currentDriverId == null) return false;

      final existingVehicles = await FirestoreService.getDriverVehicles(
        currentDriverId,
      );
      return existingVehicles.any(
        (vehicle) =>
            vehicle.vehicleNumber.toUpperCase() == vehicleNumber.toUpperCase(),
      );
    } catch (e) {
      print('❌ Error checking duplicate: $e');
      return false;
    }
  }

  Map<String, String> _validateVehicleData(VehicleModel vehicle) {
    final errors = <String, String>{};

    if (vehicle.vehicleNumber.length < 3) {
      errors['vehicleNumber'] = 'رقم المركبة قصير جداً';
    }
    if (vehicle.brand.length < 2) {
      errors['brand'] = 'اسم العلامة التجارية قصير جداً';
    }
    if (vehicle.model.length < 2) {
      errors['model'] = 'اسم الموديل قصير جداً';
    }

    final currentYear = DateTime.now().year;
    if (vehicle.year < 1990 || vehicle.year > currentYear + 1) {
      errors['year'] = 'سنة الصنع غير صحيحة';
    }
    if (vehicle.loadCapacity <= 0 || vehicle.loadCapacity > 100) {
      errors['loadCapacity'] = 'حمولة المركبة غير صحيحة';
    }

    return errors;
  }

  DateTime? _parseDate(String dateStr) {
    if (dateStr.isEmpty) return null;
    try {
      return DateTime.parse(dateStr);
    } catch (e) {
      return null;
    }
  }

  void _clearForm() {
    vehicleNumberController.clear();
    yearController.clear();
    loadCapacityController.clear();
    colorController.clear();
    registrationExpiryController.clear();
    insuranceExpiryController.clear();
    notesController.clear();
    selectedVehicleType.value = vehicleTypes.isNotEmpty
        ? vehicleTypes.first
        : null;
    selectedFuelType.value = FuelType.diesel;
    selectedMake.value = '';
    selectedModel.value = '';
    availableModels.clear();
    isActive.value = true;
    licenseFrontUrl.value = null;
    licenseBackUrl.value = null;
  }

  String? validateVehicleNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال رقم المركبة';
    }
    if (value.trim().length < 3) {
      return 'رقم المركبة قصير جداً';
    }
    return null;
  }

  String? validateYear(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال سنة الصنع';
    }
    final year = int.tryParse(value.trim());
    if (year == null) {
      return 'سنة الصنع غير صحيحة';
    }
    final currentYear = DateTime.now().year;
    if (year < 1990 || year > currentYear + 1) {
      return 'سنة الصنع يجب أن تكون بين 1990 و ${currentYear + 1}';
    }
    return null;
  }

  String? validateLoadCapacity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال حمولة المركبة';
    }
    final capacity = double.tryParse(value.trim());
    if (capacity == null) {
      return 'حمولة المركبة غير صحيحة';
    }
    if (capacity <= 0 || capacity > 100) {
      return 'حمولة المركبة يجب أن تكون بين 0 و 100';
    }
    return null;
  }

  String? validateColor(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال لون المركبة';
    }
    return null;
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'نجح',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF388E3C),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.check_circle, color: Colors.white),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFD32F2F),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.white),
    );
  }

  @override
  void onClose() {
    vehicleNumberController.dispose();
    yearController.dispose();
    loadCapacityController.dispose();
    colorController.dispose();
    registrationExpiryController.dispose();
    insuranceExpiryController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
