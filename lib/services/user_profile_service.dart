import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileService {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _ref(String uid) =>
      _db.collection('users').doc(uid);

  // Stream profile realtime
  Stream<Map<String, dynamic>> watchProfile(String uid) {
    return _ref(uid).snapshots().map((snap) => snap.data() ?? <String, dynamic>{});
  }

  // tạo user doc nếu chưa có
  Future<void> ensureUserDoc({required String uid, String? email}) async {
    final doc = _ref(uid);
    final snap = await doc.get();

    if (!snap.exists) {
      await doc.set({
        'email': email,
        'name': (email ?? 'user').split('@').first,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // update tên
  Future<void> updateName({required String uid, required String name}) async {
    await _ref(uid).set({
      'name': name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}