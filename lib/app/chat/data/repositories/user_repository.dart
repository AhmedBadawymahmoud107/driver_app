import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class UserRepository {
  final FirebaseService _firebaseService = FirebaseService();
  final String _collection = 'users';

  ///  إضافة مستخدم جديد إلى Firestore
  Future<void> addUser(UserModel user) async {
    await _firebaseService.addDocument(_collection, user.toMap());
  }

  ///  تحديث بيانات المستخدم
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _firebaseService.updateDocument(_collection, userId, data);
  }

  ///  جلب مستخدم معين (حسب الـ ID)
  Future<UserModel?> getUserById(String userId) async {
    final doc = await _firebaseService.getDocument(_collection, userId);
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  ///  جلب كل المستخدمين (اختياري)
  Future<List<UserModel>> getAllUsers() async {
    final docs = await _firebaseService.getAllDocuments(_collection);
    return docs
        .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  ///  الاستماع لتغييرات بيانات مستخدم معين (Real-time)
  Stream<UserModel?> listenToUser(String userId) {
    return _firebaseService.listenToDocument(_collection, userId).map((doc) {
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }
}
