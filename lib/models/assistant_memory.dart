import 'package:cloud_firestore/cloud_firestore.dart';

class AssistantMemory {
  const AssistantMemory({
    required this.id,
    required this.key,
    required this.value,
    required this.confidence,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String key;
  final String value;
  final double confidence;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AssistantMemory.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? const <String, dynamic>{};
    return AssistantMemory(
      id: document.id,
      key: data['key'] as String? ?? '',
      value: data['value'] as String? ?? '',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0.8,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'value': value,
        'confidence': confidence,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };
}
