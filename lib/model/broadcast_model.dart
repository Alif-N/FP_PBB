import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Tingkat keparahan peringatan broadcast.
enum AlertLevel {
  info('info', 'Informasi', Color(0xFF0EA5E9), Icons.info_outline),
  warning('warning', 'Waspada', Color(0xFFF59E0B), Icons.warning_amber_rounded),
  danger('danger', 'Bahaya', Color(0xFFDC2626), Icons.crisis_alert);

  final String key;
  final String label;
  final Color color;
  final IconData icon;
  const AlertLevel(this.key, this.label, this.color, this.icon);

  static AlertLevel fromKey(String? key) => AlertLevel.values.firstWhere(
    (e) => e.key == key,
    orElse: () => AlertLevel.info,
  );
}

/// Peringatan/mitigasi yang disiarkan admin ke seluruh warga.
class AlertBroadcast {
  final String id;
  final String title;
  final String message;
  final AlertLevel level;
  final String adminName;
  final DateTime createdAt;

  AlertBroadcast({
    required this.id,
    required this.title,
    required this.message,
    required this.level,
    required this.adminName,
    required this.createdAt,
  });

  factory AlertBroadcast.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlertBroadcast(
      id: doc.id,
      title: (data['title'] ?? 'Peringatan').toString(),
      message: (data['message'] ?? '').toString(),
      level: AlertLevel.fromKey(data['level'] as String?),
      adminName: (data['admin_name'] ?? 'Admin SIGAP').toString(),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'message': message,
    'level': level.key,
    'admin_name': adminName,
    'created_at': Timestamp.fromDate(createdAt),
  };
}
