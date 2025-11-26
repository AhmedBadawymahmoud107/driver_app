import 'package:cloud_firestore/cloud_firestore.dart';

/// 🧩 وظيفة الفايل ده:
/// تجيب userId الخاص بالـ load المرتبطة بـ bid معيّن.
/// بتدخل bidId وتاخد منه userId (أو null لو مش لاقي).
Future<String?> getUserIdFromBid(String bidId) async {
  try {
    final db = FirebaseFirestore.instance;

    // 1️⃣ نجيب مستند الـ bid
    final bidSnap = await db.collection('bids').doc(bidId).get();
    if (!bidSnap.exists) {
      print('⚠️ Bid not found for id: $bidId');
      return null;
    }

    final bidData = bidSnap.data();
    if (bidData == null) return null;

    final loadId = bidData['loadId'] as String?;
    if (loadId == null) {
      print('⚠️ loadId not found inside bid document');
      return null;
    }

    // 2️⃣ نحاول نجيب مستند الـ load اللي بيطابق loadId
    final loadSnap = await db.collection('loads').doc(loadId).get();

    if (loadSnap.exists) {
      final loadData = loadSnap.data();
      return loadData?['userId'] as String?;
    }

    // 3️⃣ fallback في حالة loadId مش هو docId
    final query = await db
        .collection('loads')
        .where('id', isEqualTo: loadId)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final loadData = query.docs.first.data();
      return loadData['userId'] as String?;
    }

    print('⚠️ No load found for loadId: $loadId');
    return null;
  } catch (e) {
    print('❌ Error getting userId from bid: $e');
    return null;
  }
}
