import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/DocumentsController.dart';
import '../theme/app_theme.dart' show AppTheme;

class DocumentsView extends GetView<DocumentsController> {
  const DocumentsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(DocumentsController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return _buildBody();
      }),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'المستندات والوثائق',
        textDirection: TextDirection.rtl,
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: controller.refreshDocuments,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVerificationStatus(),
          const SizedBox(height: 24),
          _buildPhotoDocuments(),
          const SizedBox(height: 24),
          _buildRequiredDocuments(),
          const SizedBox(height: 24),
          _buildUploadedDocuments(),
        ],
      ),
    );
  }

  Widget _buildVerificationStatus() {
    return Obx(() {
      final status = controller.verificationStatus.value;
      final Color statusColor = _getStatusColor(status);
      final String statusText = _getStatusText(status);
      final IconData statusIcon = _getStatusIcon(status);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: statusColor, width: 2),
        ),
        child: Column(
          children: [
            Icon(statusIcon, color: statusColor, size: 48),
            const SizedBox(height: 12),
            Text(
              'حالة التوثيق',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 8),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            Text(
              _getStatusDescription(status),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPhotoDocuments() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الصور المطلوبة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 16),
        _buildPhotoUploadCard('selfie_photo', 'صورة شخصية (سيلفي)', Icons.person),
        const SizedBox(height: 12),
        _buildPhotoUploadCard('license_front', 'رخصة القيادة - الوجه الأمامي', Icons.credit_card),
        const SizedBox(height: 12),
        _buildPhotoUploadCard('license_back', 'رخصة القيادة - الوجه الخلفي', Icons.credit_card),
        const SizedBox(height: 12),
        _buildPhotoUploadCard('agency_document', 'صورة الوكالة', Icons.description),
      ],
    );
  }

  Widget _buildPhotoUploadCard(String documentType, String title, IconData icon) {
    return Obx(() {
      final isUploaded = controller.isDocumentUploaded(documentType);
      final isVerified = controller.isDocumentVerified(documentType);
      final uploadedDoc = controller.uploadedDocuments.firstWhereOrNull(
            (doc) => doc['documentType'] == documentType,
      );

      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _getDocumentStatusColor(isUploaded, isVerified),
                    width: 2,
                  ),
                ),
                child: isUploaded && uploadedDoc?['downloadUrl'] != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    uploadedDoc!['downloadUrl'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(icon, size: 40, color: Colors.grey);
                    },
                  ),
                )
                    : Icon(icon, size: 40, color: Colors.grey),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getDocumentSubtitle(isUploaded, isVerified),
                      style: TextStyle(
                        fontSize: 14,
                        color: _getDocumentStatusColor(isUploaded, isVerified),
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isUploaded ? Icons.visibility : Icons.camera_alt,
                  color: _getDocumentStatusColor(isUploaded, isVerified),
                ),
                onPressed: () {
                  if (isUploaded) {
                    controller.viewDocument(documentType);
                  } else {
                    controller.uploadPhotoDocument(documentType);
                  }
                },
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildRequiredDocuments() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المستندات المطلوبة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 16),
        ...controller.requiredDocuments.map((docType) =>
            _buildDocumentRequirement(docType)
        ).toList(),
      ],
    );
  }

  Widget _buildDocumentRequirement(String documentType) {
    return Obx(() {
      final isUploaded = controller.isDocumentUploaded(documentType);
      final isVerified = controller.isDocumentVerified(documentType);

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getDocumentStatusColor(isUploaded, isVerified).withOpacity(0.1),
              child: Icon(
                _getDocumentStatusIcon(isUploaded, isVerified),
                color: _getDocumentStatusColor(isUploaded, isVerified),
              ),
            ),
            title: Text(
              _getDocumentTitle(documentType),
              textDirection: TextDirection.rtl,
            ),
            subtitle: Text(
              _getDocumentSubtitle(isUploaded, isVerified),
              textDirection: TextDirection.rtl,
            ),
            trailing: isUploaded
                ? IconButton(
              icon: const Icon(Icons.visibility),
              onPressed: () => controller.viewDocument(documentType),
            )
                : IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () => controller.uploadDocument(documentType),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildUploadedDocuments() {
    return Obx(() {
      if (controller.uploadedDocuments.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'المستندات المرفوعة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 16),
          ...controller.uploadedDocuments.map((doc) =>
              _buildUploadedDocumentCard(doc)
          ).toList(),
        ],
      );
    });
  }

  Widget _buildUploadedDocumentCard(Map<String, dynamic> document) {
    final bool isVerified = document['isVerified'] ?? false;
    final String documentType = document['documentType'] ?? '';
    final String fileName = document['fileName'] ?? '';
    final DateTime uploadedAt = document['uploadedAt']?.toDate() ?? DateTime.now();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isVerified ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
          child: Icon(
            isVerified ? Icons.verified : Icons.pending,
            color: isVerified ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          _getDocumentTitle(documentType),
          textDirection: TextDirection.rtl,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fileName,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'تم الرفع: ${_formatDate(uploadedAt)}',
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleDocumentAction(value, document),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view',
              child: Text('عرض', textDirection: TextDirection.rtl),
            ),
            const PopupMenuItem(
              value: 'replace',
              child: Text('استبدال', textDirection: TextDirection.rtl),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('حذف', textDirection: TextDirection.rtl),
            ),
          ],
        ),
      ),
    );
  }

  void _handleDocumentAction(String action, Map<String, dynamic> document) {
    switch (action) {
      case 'view':
        controller.viewDocument(document['documentType']);
        break;
      case 'replace':
        final docType = document['documentType'];
        if (['selfie_photo', 'license_front', 'license_back', 'agency_document'].contains(docType)) {
          controller.uploadPhotoDocument(docType);
        } else {
          controller.uploadDocument(docType);
        }
        break;
      case 'delete':
        _showDeleteConfirmation(document);
        break;
    }
  }

  void _showDeleteConfirmation(Map<String, dynamic> document) {
    Get.dialog(
      AlertDialog(
        title: const Text('حذف المستند', textDirection: TextDirection.rtl),
        content: Text(
          'هل أنت متأكد من حذف ${_getDocumentTitle(document['documentType'])}؟',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', textDirection: TextDirection.rtl),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteDocument(document['id']);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'verified':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'verified':
        return 'موثق';
      case 'pending':
        return 'قيد المراجعة';
      case 'rejected':
        return 'مرفوض';
      default:
        return 'غير مكتمل';
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'verified':
        return Icons.verified_user;
      case 'pending':
        return Icons.hourglass_top;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.assignment;
    }
  }

  String _getStatusDescription(String status) {
    switch (status) {
      case 'verified':
        return 'تم التحقق من جميع مستنداتك بنجاح. يمكنك الآن تلقي طلبات الشحن.';
      case 'pending':
        return 'جاري مراجعة مستنداتك. سيتم إشعارك عند اكتمال المراجعة.';
      case 'rejected':
        return 'تم رفض بعض المستندات. يرجى مراجعة التعليقات وإعادة الرفع.';
      default:
        return 'يرجى رفع جميع المستندات المطلوبة لإكمال عملية التوثيق.';
    }
  }

  Color _getDocumentStatusColor(bool isUploaded, bool isVerified) {
    if (!isUploaded) return Colors.grey;
    if (isVerified) return Colors.green;
    return Colors.orange;
  }

  IconData _getDocumentStatusIcon(bool isUploaded, bool isVerified) {
    if (!isUploaded) return Icons.upload_file;
    if (isVerified) return Icons.verified;
    return Icons.pending;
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

  String _getDocumentSubtitle(bool isUploaded, bool isVerified) {
    if (!isUploaded) return 'لم يتم الرفع';
    if (isVerified) return 'تم التحقق';
    return 'قيد المراجعة';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}