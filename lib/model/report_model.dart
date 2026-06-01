import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Jenis bencana yang bisa dilaporkan warga.
enum DisasterType {
  banjir('banjir', 'Banjir', Icons.water),
  gempa('gempa', 'Gempa Bumi', Icons.crisis_alert),
  longsor('longsor', 'Tanah Longsor', Icons.terrain),
  kebakaran('kebakaran', 'Kebakaran', Icons.local_fire_department),
  gunung('gunung', 'Erupsi Gunung', Icons.volcano),
  angin('angin', 'Angin Kencang', Icons.air),
  lainnya('lainnya', 'Lainnya', Icons.report_problem);

  final String key;
  final String label;
  final IconData icon;
  const DisasterType(this.key, this.label, this.icon);

  static DisasterType fromKey(String? key) => DisasterType.values.firstWhere(
    (e) => e.key == key,
    orElse: () => DisasterType.lainnya,
  );
}

/// Status verifikasi laporan.
enum ReportStatus {
  pending('pending', 'Menunggu', Color(0xFFF59E0B)),
  verified('verified', 'Terverifikasi', Color(0xFF16A34A)),
  rejected('rejected', 'Ditolak', Color(0xFFDC2626));

  final String key;
  final String label;
  final Color color;
  const ReportStatus(this.key, this.label, this.color);

  static ReportStatus fromKey(String? key) => ReportStatus.values.firstWhere(
    (e) => e.key == key,
    orElse: () => ReportStatus.pending,
  );
}

class DisasterReport {
  final String id;
  final String userId;
  final String userName;
  final DisasterType type;
  final String locationText;
  final String description;
  final double? latitude;
  final double? longitude;
  final String? photoBase64;
  final String? adminNote;
  final ReportStatus status;
  final DateTime createdAt;

  DisasterReport({
    required this.id,
    required this.userId,
    required this.userName,
    required this.type,
    required this.locationText,
    required this.description,
    this.latitude,
    this.longitude,
    this.photoBase64,
    this.adminNote,
    this.status = ReportStatus.pending,
    required this.createdAt,
  });

  bool get hasLocation => latitude != null && longitude != null;
  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;

  factory DisasterReport.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    double? toDouble(dynamic v) => v == null ? null : (v as num).toDouble();
    return DisasterReport(
      id: doc.id,
      userId: (data['user_id'] ?? '').toString(),
      userName: (data['user_name'] ?? 'Warga').toString(),
      type: DisasterType.fromKey(data['type'] as String?),
      locationText: (data['location_text'] ?? '-').toString(),
      description: (data['description'] ?? '').toString(),
      latitude: toDouble(data['latitude']),
      longitude: toDouble(data['longitude']),
      photoBase64: data['photo_base64'] as String?,
      adminNote: data['admin_note'] as String?,
      status: ReportStatus.fromKey(data['status'] as String?),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'user_id': userId,
    'user_name': userName,
    'type': type.key,
    'location_text': locationText,
    'description': description,
    'latitude': latitude,
    'longitude': longitude,
    'photo_base64': photoBase64,
    'admin_note': adminNote,
    'status': status.key,
    'created_at': Timestamp.fromDate(createdAt),
  };
}
