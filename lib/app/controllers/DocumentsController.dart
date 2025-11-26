import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../controllers/AuthController.dart';
import '../models/DriverActivityModel.dart';
import '../services/firestore_service.dart';

class DocumentsController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();
  final ImagePicker _imagePicker = ImagePicker();

  // Observable variables
  var uploadedDocuments = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var isUploading = false.obs;
  var verificationStatus = 'pending'.obs;
  var uploadProgress = 0.0.obs;

  // Required document types (excluding photo documents)
  final List<String> requiredDocuments = [
    'driving_license',
    'vehicle_registration',
    'insurance',
    'national_id',
    'commercial_license',
    'vehicle_inspection',
  ];

  // Photo document types
  final List<String> photoDocuments = [
    'selfie_photo',
    'license_front',
    'license_back',
    'agency_document',
  ];

  @override
  void onInit() {
    super.onInit();
    loadDocuments();
    _checkVerificationStatus();
  }

  Future<void> loadDocuments() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        print('DocumentsController: No driver found');
        return;
      }

      isLoading.value = true;
      print('DocumentsController: Loading documents...');

      final docs = await FirestoreService.getDriverDocuments(driver.firebaseUid);
      uploadedDocuments.value = docs;

      _checkVerificationStatus();

      print('DocumentsController: Loaded ${docs.length} documents');
    } catch (e) {
      print('DocumentsController: Error loading documents: $e');
      _showError('فشل في تحميل المستندات. يرجى المحاولة مرة أخرى.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDocuments() async {
    try {
      await loadDocuments();
      _showSuccess('تم تحديث قائمة المستندات');
    } catch (e) {
      print('DocumentsController: Error refreshing documents: $e');
      _showError('فشل في تحديث المستندات');
    }
  }

  void _checkVerificationStatus() {
    final driver = _authController.currentDriver.value;
    if (driver != null) {
      verificationStatus.value = driver.verificationStatus ?? 'pending';
    }

    // Check if all required documents (including photos) are uploaded and verified
    final allRequiredDocs = [...requiredDocuments, ...photoDocuments];
    final uploadedTypes = uploadedDocuments.map((doc) => doc['documentType']).toSet();
    final verifiedTypes = uploadedDocuments
        .where((doc) => doc['isVerified'] == true)
        .map((doc) => doc['documentType'])
        .toSet();

    if (uploadedTypes.containsAll(allRequiredDocs)) {
      if (verifiedTypes.containsAll(allRequiredDocs)) {
        verificationStatus.value = 'verified';
      } else {
        verificationStatus.value = 'pending';
      }
    } else {
      verificationStatus.value = 'incomplete';
    }
  }

  Future<void> uploadPhotoDocument(String documentType) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Show source selection dialog
      final ImageSource? source = await _showImageSourceDialog();
      if (source == null) return;

      // Pick image
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        isUploading.value = true;
        uploadProgress.value = 0.0;

        final file = File(image.path);
        final fileName = '${documentType}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final fileSize = await file.length();

        print('DocumentsController: Uploading photo $documentType: $fileName');

        // Validate file size (max 10MB)
        if (fileSize > 10 * 1024 * 1024) {
          _showError('حجم الصورة كبير جداً. الحد الأقصى 10 ميجابايت.');
          return;
        }

        // Upload to Firebase Storage
        final downloadUrl = await FirestoreService.uploadDocument(
          driver.firebaseUid,
          fileName,
          file,
        );

        if (downloadUrl != null) {
          uploadProgress.value = 0.5;

          // Save document metadata
          final docId = await FirestoreService.saveDocumentMetadata(
            firebaseUid: driver.firebaseUid,
            documentType: documentType,
            fileName: fileName,
            downloadUrl: downloadUrl,
            fileSize: fileSize,
          );

          if (docId != null) {
            uploadProgress.value = 1.0;

            // Log photo upload activity
            await FirestoreService.logDriverActivity(
              driver.firebaseUid,
              ActivityType.profileUpdate,
              'تم رفع صورة: ${_getDocumentTitle(documentType)}',
              metadata: {
                'document_type': documentType,
                'document_id': docId,
                'file_name': fileName,
                'file_size': fileSize,
              },
            );

            await loadDocuments();
            _showSuccess('تم رفع الصورة بنجاح');
          } else {
            _showError('فشل في حفظ معلومات الصورة');
          }
        } else {
          _showError('فشل في رفع الصورة');
        }
      }
    } catch (e) {
      print('DocumentsController: Error uploading photo: $e');
      _showError('فشل في رفع الصورة. يرجى المحاولة مرة أخرى.');
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return await Get.dialog<ImageSource?>(
      AlertDialog(
        title: const Text('اختر مصدر الصورة', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('الكاميرا', textDirection: TextDirection.rtl),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('المعرض', textDirection: TextDirection.rtl),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  Future<void> uploadDocument(String documentType) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Pick file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        isUploading.value = true;
        uploadProgress.value = 0.0;

        final file = File(result.files.single.path!);
        final fileName = result.files.single.name;
        final fileSize = result.files.single.size;

        print('DocumentsController: Uploading $documentType document: $fileName');

        // Validate file size (max 10MB)
        if (fileSize > 10 * 1024 * 1024) {
          _showError('حجم الملف كبير جداً. الحد الأقصى 10 ميجابايت.');
          return;
        }

        // Upload to Firebase Storage
        final downloadUrl = await FirestoreService.uploadDocument(
          driver.firebaseUid,
          '${documentType}_${DateTime.now().millisecondsSinceEpoch}',
          file,
        );

        if (downloadUrl != null) {
          uploadProgress.value = 0.5;

          // Save document metadata
          final docId = await FirestoreService.saveDocumentMetadata(
            firebaseUid: driver.firebaseUid,
            documentType: documentType,
            fileName: fileName,
            downloadUrl: downloadUrl,
            fileSize: fileSize,
          );

          if (docId != null) {
            uploadProgress.value = 1.0;

            // Log document upload activity
            await FirestoreService.logDriverActivity(
              driver.firebaseUid,
              ActivityType.profileUpdate,
              'تم رفع مستند: ${_getDocumentTitle(documentType)}',
              metadata: {
                'document_type': documentType,
                'document_id': docId,
                'file_name': fileName,
                'file_size': fileSize,
              },
            );

            await loadDocuments();
            _showSuccess('تم رفع المستند بنجاح');
          } else {
            _showError('فشل في حفظ معلومات المستند');
          }
        } else {
          _showError('فشل في رفع الملف');
        }
      }
    } catch (e) {
      print('DocumentsController: Error uploading document: $e');
      _showError('فشل في رفع المستند. يرجى المحاولة مرة أخرى.');
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
    }
  }

  Future<void> viewDocument(String documentType) async {
    try {
      final doc = uploadedDocuments.firstWhereOrNull(
            (d) => d['documentType'] == documentType,
      );

      if (doc != null) {
        final downloadUrl = doc['downloadUrl'];
        if (downloadUrl != null) {
          Get.dialog(
            AlertDialog(
              title: Text(
                _getDocumentTitle(documentType),
                textDirection: TextDirection.rtl,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('اسم الملف: ${doc['fileName']}', textDirection: TextDirection.rtl),
                  Text('حجم الملف: ${_formatFileSize(doc['fileSize'])}', textDirection: TextDirection.rtl),
                  Text('تاريخ الرفع: ${_formatDate(doc['uploadedAt']?.toDate())}', textDirection: TextDirection.rtl),
                  Text('حالة التحقق: ${doc['isVerified'] ? 'تم التحقق' : 'قيد المراجعة'}', textDirection: TextDirection.rtl),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('إغلاق', textDirection: TextDirection.rtl),
                ),
                ElevatedButton(
                  onPressed: () {
                    Get.back();
                    // Here you would open the actual document
                    // launchUrl(Uri.parse(downloadUrl));
                  },
                  child: const Text('عرض الملف', textDirection: TextDirection.rtl),
                ),
              ],
            ),
          );

          // Log document view activity
          final driver = _authController.currentDriver.value;
          if (driver != null) {
            await FirestoreService.logDriverActivity(
              driver.firebaseUid,
              ActivityType.profileUpdate,
              'تم عرض مستند: ${_getDocumentTitle(documentType)}',
              metadata: {
                'document_type': documentType,
                'document_id': doc['id'],
              },
            );
          }
        }
      } else {
        _showError('لم يتم العثور على المستند');
      }
    } catch (e) {
      print('DocumentsController: Error viewing document: $e');
      _showError('فشل في عرض المستند');
    }
  }

  Future<void> deleteDocument(String documentId) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      final doc = uploadedDocuments.firstWhereOrNull((d) => d['id'] == documentId);

      print('DocumentsController: Deleting document $documentId');

      // Delete from Firestore
      uploadedDocuments.removeWhere((d) => d['id'] == documentId);

      // Log document deletion activity
      if (doc != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم حذف مستند: ${_getDocumentTitle(doc['documentType'])}',
          metadata: {
            'document_type': doc['documentType'],
            'document_id': documentId,
          },
        );
      }

      _checkVerificationStatus();
      _showSuccess('تم حذف المستند بنجاح');
    } catch (e) {
      print('DocumentsController: Error deleting document: $e');
      _showError('فشل في حذف المستند. يرجى المحاولة مرة أخرى.');
    }
  }

  bool isDocumentUploaded(String documentType) {
    return uploadedDocuments.any((doc) => doc['documentType'] == documentType);
  }

  bool isDocumentVerified(String documentType) {
    final doc = uploadedDocuments.firstWhereOrNull(
          (d) => d['documentType'] == documentType,
    );
    return doc?['isVerified'] == true;
  }

  double get completionPercentage {
    final allDocs = [...requiredDocuments, ...photoDocuments];
    final uploadedCount = allDocs.where(isDocumentUploaded).length;
    return uploadedCount / allDocs.length;
  }

  double get verificationPercentage {
    final allDocs = [...requiredDocuments, ...photoDocuments];
    final verifiedCount = allDocs.where(isDocumentVerified).length;
    return verifiedCount / allDocs.length;
  }

  List<String> get missingDocuments {
    final allDocs = [...requiredDocuments, ...photoDocuments];
    return allDocs.where((doc) => !isDocumentUploaded(doc)).toList();
  }

  List<String> get pendingVerificationDocuments {
    final allDocs = [...requiredDocuments, ...photoDocuments];
    return allDocs
        .where((doc) => isDocumentUploaded(doc) && !isDocumentVerified(doc))
        .toList();
  }

  String _getDocumentTitle(String documentType) {
    switch (documentType) {
      case 'selfie_photo':
        return 'صورة شخصية';
      case 'license_front':
        return 'رخصة القيادة - أمامي';
      case 'license_back':
        return 'رخصة القيادة - خلفي';
      case 'agency_document':
        return 'صورة الوكالة';
      case 'driving_license':
        return 'رخصة القيادة';
      case 'vehicle_registration':
        return 'استمارة المركبة';
      case 'insurance':
        return 'وثيقة التأمين';
      case 'national_id':
        return 'الهوية الوطنية';
      case 'commercial_license':
        return 'الرخصة التجارية';
      case 'vehicle_inspection':
        return 'فحص المركبة';
      default:
        return documentType;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'غير محدد';
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'نجح',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[800],
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.red),
    );
  }

  @override
  void onClose() {
    super.onClose();
  }
}