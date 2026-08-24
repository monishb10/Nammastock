import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class BillCategoryModel extends Equatable {
  const BillCategoryModel({
    required this.id,
    required this.categoryName,
    required this.createdAt,
    required this.createdBy,
    required this.color,
    required this.icon,
  });

  final String id;
  final String categoryName;
  final DateTime createdAt;
  final String createdBy;
  final String color;
  final String icon;

  factory BillCategoryModel.create({
    required String categoryName,
    required String createdBy,
    String color = '#8BC34A',
    String icon = 'receipt_long_rounded',
  }) {
    final now = DateTime.now();
    return BillCategoryModel(
      id: const Uuid().v4(),
      categoryName: categoryName.trim(),
      createdAt: now,
      createdBy: createdBy,
      color: color,
      icon: icon,
    );
  }

  factory BillCategoryModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final createdAtValue = json['createdAt'];
    return BillCategoryModel(
      id: id ?? json['id'] as String? ?? const Uuid().v4(),
      categoryName: json['categoryName'] as String? ?? '',
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ?? DateTime.now(),
      createdBy: json['createdBy'] as String? ?? '',
      color: json['color'] as String? ?? '#8BC34A',
      icon: json['icon'] as String? ?? 'receipt_long_rounded',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryName': categoryName,
        'createdAt': Timestamp.fromDate(createdAt),
        'createdBy': createdBy,
        'color': color,
        'icon': icon,
        'categoryNameLower': categoryName.toLowerCase(),
      };

  BillCategoryModel copyWith({
    String? id,
    String? categoryName,
    DateTime? createdAt,
    String? createdBy,
    String? color,
    String? icon,
  }) {
    return BillCategoryModel(
      id: id ?? this.id,
      categoryName: categoryName ?? this.categoryName,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }

  @override
  List<Object?> get props => [id, categoryName, createdAt, createdBy, color, icon];
}
