import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class BillImageModel extends Equatable {
  const BillImageModel({
    required this.id,
    required this.categoryId,
    required this.imageUrl,
    required this.uploadedAt,
    required this.uploadedBy,
  });

  final String id;
  final String categoryId;
  final String imageUrl;
  final DateTime uploadedAt;
  final String uploadedBy;

  factory BillImageModel.create({
    required String categoryId,
    required String imageUrl,
    required String uploadedBy,
  }) {
    final now = DateTime.now();
    return BillImageModel(
      id: const Uuid().v4(),
      categoryId: categoryId,
      imageUrl: imageUrl,
      uploadedAt: now,
      uploadedBy: uploadedBy,
    );
  }

  factory BillImageModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final uploadedAtValue = json['uploadedAt'];
    return BillImageModel(
      id: id ?? json['id'] as String? ?? const Uuid().v4(),
      categoryId: json['categoryId'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      uploadedAt: uploadedAtValue is Timestamp
          ? uploadedAtValue.toDate()
          : DateTime.tryParse(uploadedAtValue?.toString() ?? '') ?? DateTime.now(),
      uploadedBy: json['uploadedBy'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'imageUrl': imageUrl,
        'uploadedAt': Timestamp.fromDate(uploadedAt),
        'uploadedBy': uploadedBy,
      };

  @override
  List<Object?> get props => [id, categoryId, imageUrl, uploadedAt, uploadedBy];
}
