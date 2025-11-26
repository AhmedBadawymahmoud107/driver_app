import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../chat/get_user_from_bid.dart';
import '../chat/modules/chat/views/chat_screen.dart';
import '../controllers/MainController.dart';
import '../controllers/MyBidsController.dart';
import '../controllers/AuthController.dart';
import '../models/LoadModel.dart';
import '../theme/app_theme.dart';
import '../routes/app_pages.dart';
import '../chat/data/repositories/chat_repository.dart';
import '../chat/data/repositories/user_repository.dart';

class MyBidsView extends GetView<MyBidsController> {
  const MyBidsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(MyBidsController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildStatusTabs(),
          Expanded(child: _buildBidsList()),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('عروضي', textDirection: TextDirection.rtl),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: controller.refreshBids,
        ),
      ],
    );
  }

  Widget _buildStatusTabs() {
    return Container(
      color: Colors.white,
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: _buildTabButton(
                'الكل',
                BidStatusFilter.all,
                controller.selectedStatus.value == BidStatusFilter.all,
              ),
            ),
            Expanded(
              child: _buildTabButton(
                'قيد الانتظار',
                BidStatusFilter.pending,
                controller.selectedStatus.value == BidStatusFilter.pending,
              ),
            ),
            Expanded(
              child: _buildTabButton(
                'مقبولة',
                BidStatusFilter.accepted,
                controller.selectedStatus.value == BidStatusFilter.accepted,
              ),
            ),
            Expanded(
              child: _buildTabButton(
                'مرفوضة',
                BidStatusFilter.rejected,
                controller.selectedStatus.value == BidStatusFilter.rejected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(
    String title,
    BidStatusFilter status,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () => controller.setStatusFilter(status),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppTheme.primaryColor : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppTheme.primaryColor : Colors.grey[600],
          ),
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }

  Widget _buildBidsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredBids.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        onRefresh: controller.refreshBids,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.filteredBids.length,
          itemBuilder: (context, index) {
            final bid = controller.filteredBids[index];
            return _buildBidCard(bid);
          },
        ),
      );
    });
  }

  Widget _buildBidCard(BidModel bid) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showBidDetails(bid),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'عرض رقم #${bid.id.substring(0, 8)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                  _buildStatusChip(bid.status),
                ],
              ),
              const SizedBox(height: 8),

              Text(
                'الشحنة: ${bid.loadId}', // In real app, you'd fetch load title
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.monetization_on, size: 16, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    'مبلغ العرض: ${bid.formattedBidAmount}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.local_shipping, size: 16, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    'المركبة: ${bid.vehicleType} - ${bid.vehicleNumber}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text(
                    'تاريخ العرض: ${_formatDate(bid.createdAt)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),

              if (bid.notes != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'ملاحظات: ${bid.notes}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              Row(
                children: [
                  if (bid.status == BidStatus.pending) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showEditBidDialog(bid),
                        child: const Text(
                          'تعديل العرض',
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _cancelBid(bid),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text(
                          'إلغاء العرض',
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showBidDetails(bid),
                        child: const Text(
                          'عرض التفاصيل',
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    ),
                    SizedBox(width:5),
                    const SizedBox(width: 12),
                    // Expanded(
                    //   child:ElevatedButton(
                    //
                    //     onPressed: () async {
                    //       try {
                    //         print(' الزرار اتداس! بنبدأ...');
                    //
                    //         //  نجيب الـ current user (السائق)
                    //         final driverId = FirebaseAuth.instance.currentUser?.uid;
                    //         print('🚗 Driver ID (currentUser): $driverId');
                    //
                    //         if (driverId == null) {
                    //           Get.snackbar(
                    //             'خطأ',
                    //             'لم يتم تسجيل الدخول',
                    //             backgroundColor: Colors.redAccent,
                    //             colorText: Colors.white,
                    //           );
                    //           return;
                    //         }
                    //
                    //         //  نجيب الـ userId (العميل) من الـ bidId
                    //         print('🔎 بنجيب userId من bidId...');
                    //         final userId = await getUserIdFromBid(bid.id);
                    //         print('👤 User ID (receiver): $userId');
                    //
                    //         if (userId == null) {
                    //           Get.snackbar(
                    //             'خطأ',
                    //             'تعذر العثور على المستخدم المرتبط بالرحلة',
                    //             backgroundColor: Colors.orange,
                    //             colorText: Colors.white,
                    //           );
                    //           return;
                    //         }
                    //
                    //         //  نعمل ID للمحادثة (تقدر تختار أي صيغة تضمن uniqueness)
                    //         final chatId = '${driverId}_$userId';
                    //         print('💬 Chat ID: $chatId');
                    //
                    //         //  نفتح شاشة المحادثة
                    //         print('➡️ ننتقل لشاشة المحادثة...');
                    //         Get.to(() => ChatScreen(
                    //           chatId: chatId,
                    //           currentUserId: driverId,
                    //           receiverId: userId,
                    //           receiverName: 'العميل',
                    //           receiverImage: null,
                    //         ));
                    //       } catch (e, st) {
                    //         print('❌ Error while opening chat: $e');
                    //         print(st);
                    //         Get.snackbar(
                    //           'خطأ',
                    //           'حدث خطأ أثناء فتح المحادثة',
                    //           backgroundColor: Colors.red,
                    //           colorText: Colors.white,
                    //         );
                    //       }
                    //     },
                    //
                    //     child: const Text('مراسلة'),
                    //   ),
                    //
                    // ),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            print('👇 زرار المراسلة اتداس');

                            // نجيب driver
                            final driverId = FirebaseAuth.instance.currentUser?.uid;
                            if (driverId == null) {
                              Get.snackbar(
                                'خطأ',
                                'لم يتم تسجيل الدخول',
                                backgroundColor: Colors.redAccent,
                                colorText: Colors.white,
                              );
                              return;
                            }

                            // نجيب customer
                            final userId = await getUserIdFromBid(bid.id);
                            if (userId == null) {
                              Get.snackbar(
                                'خطأ',
                                'تعذر العثور على المستخدم المرتبط بالرحلة',
                                backgroundColor: Colors.orange,
                                colorText: Colors.white,
                              );
                              return;
                            }

                            print('🔧 بنجيب أو ننشئ المحادثة...');

                            // هنا الإصلاح الحقيقي
                            final chatRepo = ChatRepository();
                            final chatId = await chatRepo.createOrGetChat(driverId, userId);

                            print('💬 Chat ID from Firestore = $chatId');

                            // نفتح شاشة الشات
                            Get.to(() => ChatScreen(
                              chatId: chatId,
                              currentUserId: driverId,
                              receiverId: userId,
                              receiverName: 'العميل',
                              receiverImage: null,
                            ));
                          } catch (e, st) {
                            print('❌ Error opening chat: $e');
                            print(st);
                            Get.snackbar(
                              'خطأ',
                              'حدث خطأ أثناء فتح المحادثة',
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          }
                        },
                        child: const Text('مراسلة'),
                      ),
                    )

                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }





  Widget _buildStatusChip(BidStatus status) {
    Color color;
    String text;

    switch (status) {
      case BidStatus.pending:
        color = Colors.orange;
        text = 'قيد الانتظار';
        break;
      case BidStatus.accepted:
        color = Colors.green;
        text = 'مقبول';
        break;
      case BidStatus.rejected:
        color = Colors.red;
        text = 'مرفوض';
        break;
      case BidStatus.cancelled:
        color = Colors.grey;
        text = 'ملغي';
        break;
      case BidStatus.expired:
        color = Colors.brown;
        text = 'منتهي الصلاحية';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.gavel_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'لا توجد عروض',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          Text(
            'لم تقدم أي عروض بعد',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Get.find<MainController>().changeTab(1),
            icon: const Icon(Icons.search),
            label: const Text('تصفح الشحنات', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  void _showBidDetails(BidModel bid) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'تفاصيل العرض #${bid.id.substring(0, 8)}',
          textDirection: TextDirection.rtl,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('مبلغ العرض:', bid.formattedBidAmount),
              _buildDetailRow(
                'المركبة:',
                '${bid.vehicleType} - ${bid.vehicleNumber}',
              ),
              _buildDetailRow(
                'التاريخ المتوقع للاستلام:',
                _formatDate(bid.estimatedPickup),
              ),
              _buildDetailRow(
                'التاريخ المتوقع للتسليم:',
                _formatDate(bid.estimatedDelivery),
              ),
              _buildDetailRow('تاريخ تقديم العرض:', _formatDate(bid.createdAt)),
              if (bid.notes != null) _buildDetailRow('الملاحظات:', bid.notes!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textDirection: TextDirection.rtl,
            ),
          ),
          Expanded(child: Text(value, textDirection: TextDirection.rtl)),
        ],
      ),
    );
  }

  void _showEditBidDialog(BidModel bid) {
    final amountController = TextEditingController(
      text: bid.bidAmount.toString(),
    );
    final notesController = TextEditingController(text: bid.notes ?? '');

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل العرض', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: 'مبلغ العرض الجديد (ريال)',
                prefixIcon: Icon(Icons.monetization_on),
              ),
              keyboardType: TextInputType.number,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', textDirection: TextDirection.rtl),
          ),
          ElevatedButton(
            onPressed: () {
              controller.updateBid(
                bid.id,
                double.tryParse(amountController.text) ?? bid.bidAmount,
                notesController.text,
              );
              Get.back();
            },
            child: const Text('حفظ التعديل', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  void _cancelBid(BidModel bid) {
    Get.dialog(
      AlertDialog(
        title: const Text('إلغاء العرض', textDirection: TextDirection.rtl),
        content: const Text(
          'هل أنت متأكد من أنك تريد إلغاء هذا العرض؟',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('لا', textDirection: TextDirection.rtl),
          ),
          ElevatedButton(
            onPressed: () {
              controller.cancelBid(bid.id);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('نعم، إلغاء', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

}
