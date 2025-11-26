import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class ChatRepository {
  final FirebaseService _firebaseService = FirebaseService();
  final String _chatCollection = 'chats';
  final String _messageCollection = 'messages';

  /// إنشاء محادثة جديدة (أو استرجاع القديمة لو موجودة)
  Future<String> createOrGetChat(String userAId, String userBId) async {
    // البحث عن محادثة موجودة بالفعل بين المستخدمين
    final snapshot = await FirebaseFirestore.instance
        .collection(_chatCollection)
        .where('users', arrayContains: userAId)
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data['users'] != null &&
          (data['users'] as List).contains(userBId)) {
        return doc.id; // المحادثة موجودة
      }
    }

    // إنشاء محادثة جديدة — خلي lastMessageAt null هنا
    final chat = ChatModel(
      id: '',
      users: [userAId, userBId],
      lastMessage: '',
      lastSenderId: '',
      // lastMessageAt: null, // <-- تعديل هنا
      lastMessageAt: Timestamp.now(),

    );

    final docRef = await _firebaseService.addDocument(
      _chatCollection,
      chat.toMap(),
    );
    return docRef.id;
  }

  /// إرسال رسالة
  Future<void> sendMessage(MessageModel message, String receiverToken) async {
    // حفظ الرسالة في Firestore
    await _firebaseService.addDocument('$_messageCollection/${message.chatId}/items', message.toMap());

    // تحديث آخر رسالة في المحادثة
    await _firebaseService.updateDocument(_chatCollection, message.chatId, {
      'lastMessage': message.text,
      'lastSenderId': message.senderId,
      'lastMessageAt': FieldValue.serverTimestamp(), // ده مقبول داخل خريطة التحديث
    });

    // إرسال إشعار للطرف الثاني (باستخدام FCM)
    await NotificationService.sendPushNotification(
      token: receiverToken,
      title: 'رسالة جديدة',
      body: message.text,
    );
  }

  /// جلب كل الرسائل داخل محادثة معينة
  Stream<List<MessageModel>> getMessages(String chatId) {
    return FirebaseFirestore.instance
        .collection('$_messageCollection/$chatId/items')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  /// جلب كل المحادثات الخاصة بمستخدم معين
  Stream<List<ChatModel>> getUserChats(String userId) {
    return FirebaseFirestore.instance
        .collection(_chatCollection)
        .where('users', arrayContains: userId)
    // شيل orderBy مؤقتًا لأنه ممكن يبوظ النتيجة لو null
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ChatModel.fromMap(doc.data(), doc.id))
        .toList()
      ..sort((a, b) {
        // ترتيب يدوي داخل الكود بدل Firestore
        final atA = a.lastMessageAt?.millisecondsSinceEpoch ?? 0;
        final atB = b.lastMessageAt?.millisecondsSinceEpoch ?? 0;
        return atB.compareTo(atA);
      }),
    );
  }


  /// تحديث حالة قراءة الرسالة
  Future<void> markMessageAsSeen(String chatId, String messageId) async {
    await FirebaseFirestore.instance
        .collection('$_messageCollection/$chatId/items')
        .doc(messageId)
        .update({'isSeen': true});
  }
}
