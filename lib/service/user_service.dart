import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/user_model.dart';

class UserService {
  final _col = FirebaseFirestore.instance.collection('users');

  Future<void> createUser(UserModel user) async {
    await _col.doc(user.uid).set(user.toFirestore());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<void> updateUser(UserModel user) async {
    await _col.doc(user.uid).update({
      ...user.toFirestore(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deactivateUser(String uid) async {
    await _col.doc(uid).update({
      'is_active': false,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<UserModel>> watchAllUsers() {
    return _col
        .where('is_active', isEqualTo: true)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromFirestore).toList());
  }

  Stream<List<UserModel>> watchUsersByRole(UserRole role) {
    return _col
        .where('role', isEqualTo: role.name)
        .where('is_active', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromFirestore).toList());
  }
}
