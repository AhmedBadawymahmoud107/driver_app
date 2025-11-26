import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;              // ID الرسالة (doc id)
  final String chatId;          // معرف المحادثة
  final String senderId;        // معرف المرسل
  final String receiverId;      // معرف المستقبل
  final String text;            // نص الرسالة
  final bool isSeen;            // هل تم قراءتها
  final Timestamp? createdAt;   // وقت الإرسال

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.isSeen,
    this.createdAt,
  });

  factory MessageModel.fromMap(Map<String, dynamic> data, String documentId) {
    return MessageModel(
      id: documentId,
      chatId: data['chatId'] ?? '',
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      text: data['text'] ?? '',
      isSeen: data['isSeen'] ?? false,
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'isSeen': isSeen,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
