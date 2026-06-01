import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fp_pbb/model/broadcast_model.dart';

class BroadcastService {
  final _col = FirebaseFirestore.instance.collection('broadcasts');

  Future<void> send(AlertBroadcast b) => _col.add(b.toFirestore());

  Future<void> delete(String id) => _col.doc(id).delete();

  Stream<List<AlertBroadcast>> watchAll() {
    return _col
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((s) => s.docs.map(AlertBroadcast.fromFirestore).toList());
  }

  Stream<AlertBroadcast?> watchLatest() {
    return _col
        .orderBy('created_at', descending: true)
        .limit(1)
        .snapshots()
        .map(
          (s) => s.docs.isEmpty
              ? null
              : AlertBroadcast.fromFirestore(s.docs.first),
        );
  }
}
