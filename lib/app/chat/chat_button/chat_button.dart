import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/repositories/chat_repository.dart';
import '../data/services/firebase_service.dart';
import '../modules/chat/views/chat_screen.dart';


class ChatButton extends StatelessWidget {
  final String otherUserId;
  final String? receiverName;
  final String? receiverImage;

  const ChatButton({
    Key? key,
    required this.otherUserId,
    this.receiverName,
    this.receiverImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        try {
          final currentUserId = FirebaseService().currentUserId;
          if (currentUserId == null) {
            Get.snackbar('خطأ', 'لم يتم العثور على المستخدم الحالي');
            return;
          }

          final chatId =
          await ChatRepository().createOrGetChat(currentUserId, otherUserId);

          Get.to(() => ChatScreen(
            chatId: chatId,
            currentUserId: currentUserId,
            receiverId: otherUserId,
            receiverName: receiverName ?? 'مستخدم',
            receiverImage: receiverImage,
          ));
        } catch (e) {
          debugPrint('❌ خطأ أثناء فتح المحادثة: $e');
          Get.snackbar('خطأ', 'حدث خطأ أثناء فتح المحادثة');
        }
      },
      icon: Icon(
        Icons.chat,
        color: Colors.blue[600],
      ),
      style: IconButton.styleFrom(
        backgroundColor: Colors.green[50],
      ),
    );
  }
}
