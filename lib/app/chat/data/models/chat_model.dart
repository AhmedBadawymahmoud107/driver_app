import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String id;                 // ID المحادثة
  final List<String> users;        // [senderId, receiverId]
  final String? lastMessage;       // آخر رسالة
  final String? lastSenderId;      // آخر مرسل
  final Timestamp? lastMessageAt;  // وقت آخر رسالة

  ChatModel({
    required this.id,
    required this.users,
    this.lastMessage,
    this.lastSenderId,
    this.lastMessageAt,
  });

  factory ChatModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ChatModel(
      id: documentId,
      users: List<String>.from(data['users'] ?? []),
      lastMessage: data['lastMessage'],
      lastSenderId: data['lastSenderId'],
      lastMessageAt: data['lastMessageAt'] is int
          ? Timestamp.fromMillisecondsSinceEpoch(data['lastMessageAt'])
          : data['lastMessageAt'] is Timestamp
          ? data['lastMessageAt']
          : null,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'users': users,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'lastMessageAt': lastMessageAt ?? FieldValue.serverTimestamp(),
    };
  }
}
