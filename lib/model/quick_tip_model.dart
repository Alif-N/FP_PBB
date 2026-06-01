import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum TipIcon {
  medical('medical', 'P3K / Medis', Icons.medical_services_outlined),
  backpack('backpack', 'Tas / Perlengkapan', Icons.backpack_outlined),
  call('call', 'Kontak Darurat', Icons.call_outlined),
  water('water', 'Air Bersih', Icons.water_drop_outlined),
  flashlight('flashlight', 'Senter / Listrik', Icons.flashlight_on_outlined),
  food('food', 'Makanan', Icons.restaurant_outlined),
  shield('shield', 'Perlindungan', Icons.shield_outlined),
  info('info', 'Informasi Umum', Icons.info_outline);

  final String key;
  final String label;
  final IconData icon;
  const TipIcon(this.key, this.label, this.icon);

  static TipIcon fromKey(String? key) => TipIcon.values.firstWhere(
    (e) => e.key == key,
    orElse: () => TipIcon.info,
  );
}

class QuickTip {
  final String id;
  final String title;
  final String description;
  final TipIcon icon;
  final DateTime createdAt;
  final DateTime? updatedAt;

  QuickTip({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.createdAt,
    this.updatedAt,
  });

  factory QuickTip.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuickTip(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      icon: TipIcon.fromKey(data['icon'] as String?),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'description': description,
    'icon': icon.key,
    'created_at': Timestamp.fromDate(createdAt),
    'updated_at': FieldValue.serverTimestamp(),
  };

  QuickTip copyWith({String? title, String? description, TipIcon? icon}) {
    return QuickTip(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  } 
}
