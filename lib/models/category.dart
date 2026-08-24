import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import 'product.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.products,
    required this.icon,
    required this.color,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
    required this.createdBy,
    required this.modifiedBy,
    required this.device,
    required this.appVersion,
  });

  final String id;
  final String name;
  final List<Product> products;
  final String icon;
  final String color;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final String createdBy;
  final String modifiedBy;
  final String device;
  final String appVersion;

  factory Category.create({
    required String name,
    List<Product> products = const [],
    String icon = 'category',
    String color = '#8BC34A',
    String createdBy = '',
    String modifiedBy = '',
    String device = 'unknown',
    String appVersion = 'unknown',
  }) {
    final now = DateTime.now();
    return Category(
      id: const Uuid().v4(),
      name: name.trim(),
      products: products,
      icon: icon,
      color: color,
      createdAt: now,
      updatedAt: now,
      isDeleted: false,
      createdBy: createdBy,
      modifiedBy: modifiedBy,
      device: device,
      appVersion: appVersion,
    );
  }

  factory Category.fromJson(Map<String, dynamic> json, {String? id}) {
    final createdAtValue = json['createdAt'];
    final updatedAtValue = json['updatedAt'];
    return Category(
      id: id ?? json['id'] as String? ?? const Uuid().v4(),
      name: json['name'] as String? ?? '',
      products: (json['products'] as List<dynamic>? ?? const []).map((item) {
        if (item is Map<String, dynamic>) {
          return Product.fromJson(item);
        }
        return Product.create(name: item.toString());
      }).toList(),
      icon: json['icon'] as String? ?? 'category',
      color: json['color'] as String? ?? '#8BC34A',
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ?? DateTime.now(),
      updatedAt: updatedAtValue is Timestamp
          ? updatedAtValue.toDate()
          : DateTime.tryParse(updatedAtValue?.toString() ?? '') ?? DateTime.now(),
      isDeleted: json['isDeleted'] as bool? ?? false,
      createdBy: json['createdBy'] as String? ?? '',
      modifiedBy: json['modifiedBy'] as String? ?? '',
      device: json['device'] as String? ?? '',
      appVersion: json['appVersion'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'products': products.map((product) => product.toJson()).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'isDeleted': isDeleted,
        'createdBy': createdBy,
        'modifiedBy': modifiedBy,
        'device': device,
        'appVersion': appVersion,
        'nameLower': name.toLowerCase(),
      };

  Category copyWith({
    String? id,
    String? name,
    List<Product>? products,
    String? icon,
    String? color,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    String? createdBy,
    String? modifiedBy,
    String? device,
    String? appVersion,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      products: products ?? this.products,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      createdBy: createdBy ?? this.createdBy,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      device: device ?? this.device,
      appVersion: appVersion ?? this.appVersion,
    );
  }

  @override
  List<Object?> get props => [id, name, products, updatedAt];
}
