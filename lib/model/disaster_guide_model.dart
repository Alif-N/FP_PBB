import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum GuideSeverity {
  lowRisk('low_risk', 'Low Risk', Color(0xFF16A34A)),
  highRisk('high_risk', 'High Risk', Color(0xFFDC2626));

  final String key;
  final String label;
  final Color color;
  const GuideSeverity(this.key, this.label, this.color);

  static GuideSeverity fromKey(String? key) => GuideSeverity.values.firstWhere(
    (e) => e.key == key,
    orElse: () => GuideSeverity.lowRisk,
  );
}

class DisasterGuide {
  final String id;
  final String title;
  final String content;
  final String? imageUrl;
  final GuideSeverity severity;
  final List<String> steps;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DisasterGuide({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    this.severity = GuideSeverity.lowRisk,
    this.steps = const [],
    required this.createdAt,
    this.updatedAt,
  });

  factory DisasterGuide.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DisasterGuide(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      content: (data['content'] ?? '') as String,
      imageUrl: data['image_url'] as String?,
      severity: GuideSeverity.fromKey(data['severity'] as String?),
      steps: List<String>.from(data['steps'] ?? const []),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'content': content,
    'image_url': imageUrl,
    'severity': severity.key,
    'steps': steps,
    'created_at': Timestamp.fromDate(createdAt),
    'updated_at': FieldValue.serverTimestamp(),
  };

  DisasterGuide copyWith({
    String? title,
    String? content,
    String? imageUrl,
    GuideSeverity? severity,
    List<String>? steps,
  }) {
    return DisasterGuide(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      severity: severity ?? this.severity,
      steps: steps ?? this.steps,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
