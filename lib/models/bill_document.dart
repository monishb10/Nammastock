import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class BillDocument extends Equatable {
  const BillDocument({
    required this.id,
    required this.categoryId,
    required this.imagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String categoryId;
  final String imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory BillDocument.create({
    required String categoryId,
    required String imagePath,
  }) {
    final now = DateTime.now();
    return BillDocument(
      id: const Uuid().v4(),
      categoryId: categoryId,
      imagePath: imagePath,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory BillDocument.fromJson(Map<String, dynamic> json, {String? id}) {
    final createdAtValue = json['createdAt'];
    final updatedAtValue = json['updatedAt'];
    return BillDocument(
      id: id ?? json['id'] as String? ?? const Uuid().v4(),
      categoryId: json['categoryId'] as String? ?? '',
      imagePath: json['imagePath'] as String? ?? '',
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ?? DateTime.now(),
      updatedAt: updatedAtValue is Timestamp
          ? updatedAtValue.toDate()
          : DateTime.tryParse(updatedAtValue?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'imagePath': imagePath,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  @override
  List<Object?> get props => [id, categoryId, imagePath, updatedAt];
}
