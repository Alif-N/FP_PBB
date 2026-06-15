import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum SosStatus {
  active('active', 'Butuh Bantuan', Color(0xFFDC2626)),
  handled('handled', 'Ditangani', Color(0xFF16A34A));

  final String key;
  final String label;
  final Color color;
  const SosStatus(this.key, this.label, this.color);

  static SosStatus fromKey(String? key) => SosStatus.values.firstWhere(
    (e) => e.key == key,
    orElse: () => SosStatus.active,
  );
}

/// Sinyal "Safe Me!" — permintaan pertolongan/evakuasi dari warga ke admin.
class SosRequest {
  final String id;
  final String userId;
  final String userName;
  final String phone;
  final String note;
  final double? latitude;
  final double? longitude;
  final String? address;
  final SosStatus status;
  final DateTime createdAt;

  SosRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.phone,
    required this.note,
    this.latitude,
    this.longitude,
    this.address,
    this.status = SosStatus.active,
    required this.createdAt,
  });

  /// `true` bila koordinat lokasi tersedia.
  bool get hasLocation => latitude != null && longitude != null;

  factory SosRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    double? toDouble(dynamic v) => v == null ? null : (v as num).toDouble();
    return SosRequest(
      id: doc.id,
      userId: (data['user_id'] ?? '').toString(),
      userName: (data['user_name'] ?? 'Warga').toString(),
      phone: (data['phone'] ?? '-').toString(),
      note: (data['note'] ?? '').toString(),
      latitude: toDouble(data['latitude']),
      longitude: toDouble(data['longitude']),
      address: data['address'] as String?,
      status: SosStatus.fromKey(data['status'] as String?),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'user_id': userId,
    'user_name': userName,
    'phone': phone,
    'note': note,
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'status': status.key,
    'created_at': Timestamp.fromDate(createdAt),
  };
}
