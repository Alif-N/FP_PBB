import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fp_pbb/model/sos_model.dart';

/// CRUD permintaan SOS "Safe Me!" di Firestore (koleksi `sos_requests`).
class SosService {
  final _col = FirebaseFirestore.instance.collection('sos_requests');

  Future<void> send(SosRequest req) => _col.add(req.toFirestore());

  Future<void> updateStatus(String id, SosStatus status) =>
      _col.doc(id).update({'status': status.key});

  Future<void> delete(String id) => _col.doc(id).delete();

  /// Semua SOS (untuk admin), terbaru di atas.
  Stream<List<SosRequest>> watchAll() {
    return _col
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((s) => s.docs.map(SosRequest.fromFirestore).toList());
  }

  /// SOS aktif yang belum ditangani (untuk badge admin).
  Stream<int> watchActiveCount() {
    return _col
        .where('status', isEqualTo: SosStatus.active.key)
        .snapshots()
        .map((s) => s.docs.length);
  }
}
