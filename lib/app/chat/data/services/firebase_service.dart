import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ///  Get current user
  User? get currentUser => _auth.currentUser;

  ///  Get user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Sign out user
  Future<void> signOut() async {
    await _auth.signOut();
  }

  ///  Add new document to a collection
  Future<DocumentReference> addDocument(String collection, Map<String, dynamic> data) async {
    return await _firestore.collection(collection).add(data);
  }

  ///  Update document
  Future<void> updateDocument(String collection, String docId, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(docId).update(data);
  }

  /// Delete document
  Future<void> deleteDocument(String collection, String docId) async {
    await _firestore.collection(collection).doc(docId).delete();
  }

  /// Get document once
  Future<DocumentSnapshot> getDocument(String collection, String docId) async {
    return await _firestore.collection(collection).doc(docId).get();
  }

  ///  Get all documents (once)
  Future<List<QueryDocumentSnapshot>> getAllDocuments(String collection) async {
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs;
  }

  ///  Listen to collection changes (real-time)
  Stream<QuerySnapshot> listenToCollection(
      String collection, {
        String? orderBy,
        bool descending = false,
        String? whereField,
        dynamic isEqualTo,
        bool? arrayContains,
      }) {
    Query query = _firestore.collection(collection);

    if (whereField != null && isEqualTo != null) {
      query = query.where(whereField, isEqualTo: isEqualTo);
    }
    if (whereField != null && arrayContains == true) {
      query = query.where(whereField, arrayContains: isEqualTo);
    }
    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    return query.snapshots();
  }

  ///  Listen to single document (real-time)
  Stream<DocumentSnapshot> listenToDocument(String collection, String docId) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }
}
