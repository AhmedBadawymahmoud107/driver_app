// app/modules/chat/bindings/chat_binding.dart
import 'package:get/get.dart';

import '../modules/chat/controllers/chat_controller.dart';

class ChatBinding extends Bindings {
  final String chatId;
  final String currentUserId;
  final String receiverId;
  final String? receiverToken;

  ChatBinding({
    required this.chatId,
    required this.currentUserId,
    required this.receiverId,
    this.receiverToken,
  });

  @override
  void dependencies() {
    Get.lazyPut<ChatController>(() => ChatController(
      chatId: chatId,
      currentUserId: currentUserId,
      receiverId: receiverId,
      receiverToken: receiverToken,
    ));
  }
}

// import 'package:get/get.dart';
// import '../modules/chat/controllers/chat_controller.dart';
//
// class ChatBinding extends Bindings {
//   final String chatId;
//   final String currentUserId;
//   final String receiverId;
//   final String? receiverToken; // لو انت هتستخدم توكن للإشعارات
//
//   ChatBinding({
//     required this.chatId,
//     required this.currentUserId,
//     required this.receiverId,
//     this.receiverToken,
//   });
//
//   @override
//   void dependencies() {
//     // Get.lazyPut: ينشئ الـ controller أول مرة يُستخدم فيها
//     Get.lazyPut<ChatController>(() => ChatController(
//       chatId: chatId,
//       currentUserId: currentUserId,
//       receiverId: receiverId,
//       receiverToken: receiverToken,
//     ));
//   }
// }
