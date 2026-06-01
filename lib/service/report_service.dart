import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fp_pbb/model/report_model.dart';

/// CRUD laporan bencana warga di Firestore (koleksi `reports`).
class ReportService {
  final _col = FirebaseFirestore.instance.collection('reports');

  Future<void> create(DisasterReport report) async {
    await _col.add(report.toFirestore());
  }

  /// Update isi laporan (dipakai saat pengguna mengedit laporannya).
  Future<void> update(DisasterReport report) async {
    await _col.doc(report.id).update({
      'type': report.type.key,
      'location_text': report.locationText,
      'description': report.description,
      'latitude': report.latitude,
      'longitude': report.longitude,
      'photo_base64': report.photoBase64,
    });
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }

  Future<void> updateStatus(String id, ReportStatus status) async {
    await _col.doc(id).update({'status': status.key});
  }

  /// Admin memberi catatan pada laporan.
  Future<void> setAdminNote(String id, String note) async {
    await _col.doc(id).update({'admin_note': note});
  }

  /// Semua laporan, terbaru di atas (untuk admin).
  Stream<List<DisasterReport>> watchAll() {
    return _col
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DisasterReport.fromFirestore).toList());
  }

  /// Laporan milik satu pengguna.
  Stream<List<DisasterReport>> watchByUser(String uid) {
    return _col
        .where('user_id', isEqualTo: uid)
        .snapshots()
        .map(
          (snap) => snap.docs.map(DisasterReport.fromFirestore).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
  }

  /// Laporan terverifikasi (tampil sebagai peringatan publik di Alert).
  Stream<List<DisasterReport>> watchVerified() {
    return _col
        .where('status', isEqualTo: ReportStatus.verified.key)
        .snapshots()
        .map(
          (snap) => snap.docs.map(DisasterReport.fromFirestore).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
  }
}
