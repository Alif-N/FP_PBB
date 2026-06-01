import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/quick_tip_model.dart';

class QuickTipService {
  final _col = FirebaseFirestore.instance.collection('quick_tips');

  Future<String> create(QuickTip tip) async {
    final ref = await _col.add(tip.toFirestore());
    return ref.id;
  }

  Future<QuickTip?> get(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return QuickTip.fromFirestore(doc);
  }

  Future<void> update(QuickTip tip) async {
    await _col.doc(tip.id).update(tip.toFirestore());
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }

  Stream<List<QuickTip>> watchAll() {
    return _col
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(QuickTip.fromFirestore).toList());
  }
}
