import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/disaster_guide_model.dart';

class DisasterGuideService {
  final _col = FirebaseFirestore.instance.collection('disaster_guides');

  Future<String> create(DisasterGuide guide) async {
    final ref = await _col.add(guide.toFirestore());
    return ref.id;
  }

  Future<DisasterGuide?> get(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return DisasterGuide.fromFirestore(doc);
  }

  Future<void> update(DisasterGuide guide) async {
    await _col.doc(guide.id).update(guide.toFirestore());
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }

  Stream<List<DisasterGuide>> watchAll() {
    return _col
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DisasterGuide.fromFirestore).toList());
  }
}