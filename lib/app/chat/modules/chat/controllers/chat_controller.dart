// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:get/get.dart';
// import '../../../data/models/message_model.dart';
// import '../../../data/repositories/chat_repository.dart';
//
//
// class ChatController extends GetxController {
//   final ChatRepository _chatRepository = ChatRepository();
//
//   var messages = <MessageModel>[].obs;
//   var isSending = false.obs;
//
//   late String chatId;
//   late String currentUserId;
//   late String receiverId;
//   String? receiverToken;
//
//   ChatController({
//     required this.chatId,
//     required this.currentUserId,
//     required this.receiverId,
//     this.receiverToken,
//   });
//
//   @override
//   void onInit() {
//     super.onInit();
//     listenToMessages();
//   }
//
//   void listenToMessages() {
//     _chatRepository.getMessages(chatId).listen((messageList) {
//       messages.value = messageList;
//     });
//   }
//
//   Future<void> sendMessage(String text) async {
//     if (text.trim().isEmpty) return;
//
//     isSending.value = true;
//
//     final message = MessageModel(
//       id: '',
//       chatId: chatId,
//       senderId: currentUserId,
//       receiverId: receiverId,
//       text: text.trim(),
//       createdAt: Timestamp.now(),
//       isSeen: false,
//     );
//
//     await _chatRepository.sendMessage(message, receiverToken ?? '');
//     isSending.value = false;
//   }
//
//   Future<void> markAsSeen(String messageId) async {
//     await _chatRepository.markMessageAsSeen(chatId, messageId);
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../data/models/message_model.dart';
import '../../../data/repositories/chat_repository.dart';

class ChatController extends GetxController {
  final ChatRepository _chatRepository = ChatRepository();

  var messages = <MessageModel>[].obs;
  var isSending = false.obs;

  late String chatId;
  late String currentUserId;
  late String receiverId;
  String? receiverToken;

  ChatController({
    required this.chatId,
    required this.currentUserId,
    required this.receiverId,
    this.receiverToken,
  });

  @override
  void onInit() {
    super.onInit();
    listenToMessages();
  }

  void listenToMessages() {
    _chatRepository.getMessages(chatId).listen((messageList) {
      messages.value = messageList;
    });
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    isSending.value = true;

    final message = MessageModel(
      id: '',
      chatId: chatId,
      senderId: currentUserId,
      receiverId: receiverId,
      text: text.trim(),
      createdAt: Timestamp.now(),
      isSeen: false,
    );

    await _chatRepository.sendMessage(message, receiverToken ?? '');
    isSending.value = false;
  }

  Future<void> markAsSeen(String messageId) async {
    await _chatRepository.markMessageAsSeen(chatId, messageId);
  }
}
