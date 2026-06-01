import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fp_pbb/model/broadcast_model.dart';

/// Broadcast peringatan admin di Firestore (koleksi `broadcasts`).
class BroadcastService {
  final _col = FirebaseFirestore.instance.collection('broadcasts');

  Future<void> send(AlertBroadcast b) => _col.add(b.toFirestore());

  Future<void> delete(String id) => _col.doc(id).delete();

  /// Semua broadcast (arsip), terbaru di atas.
  Stream<List<AlertBroadcast>> watchAll() {
    return _col
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((s) => s.docs.map(AlertBroadcast.fromFirestore).toList());
  }

  /// Hanya broadcast terbaru (untuk pemicu modal real-time).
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
