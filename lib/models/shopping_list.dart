import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class ShoppingListModel extends Equatable {
  const ShoppingListModel({
    required this.id,
    required this.title,
    required this.items,
    required this.createdAt,
    this.updatedAt,
    this.categoryId,
    this.categoryName,
    this.vendorId,
    this.status = 'draft',
    this.totalProducts = 0,
    this.userId = '',
    this.itemDetails = const [],
    this.createdDate = '',
    this.createdTime = '',
    this.createdBy = '',
    this.modifiedBy = '',
    this.isDeleted = false,
    this.device = '',
    this.appVersion = '',
  });

  final String id;
  final String title;
  final List<String> items;
  final List<Map<String, dynamic>> itemDetails;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? categoryId;
  final String? categoryName;
  final String? vendorId;
  final String status;
  final int totalProducts;
  final String userId;
  final String createdDate;
  final String createdTime;
  final String createdBy;
  final String modifiedBy;
  final bool isDeleted;
  final String device;
  final String appVersion;

  factory ShoppingListModel.create({
    required String title,
    List<String> items = const [],
    String? categoryId,
    String? categoryName,
    String? vendorId,
    String? userId,
    List<Map<String, dynamic>> itemDetails = const [],
    String createdBy = '',
    String modifiedBy = '',
    String device = '',
    String appVersion = '',
  }) {
    final now = DateTime.now();
    return ShoppingListModel(
      id: const Uuid().v4(),
      title: title.trim(),
      items: items,
      createdAt: now,
      updatedAt: now,
      categoryId: categoryId,
      categoryName: categoryName,
      vendorId: vendorId,
      status: 'active',
      totalProducts: items.length,
      userId: userId ?? '',
      createdDate: '${now.day}/${now.month}/${now.year}',
      createdTime: '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      createdBy: createdBy,
      modifiedBy: modifiedBy,
      isDeleted: false,
      device: device,
      appVersion: appVersion,
      itemDetails: itemDetails,
    );
  }

  factory ShoppingListModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final createdAtValue = json['createdAt'];
    final updatedAtValue = json['updatedAt'];
    return ShoppingListModel(
      id: id ?? json['id'] as String? ?? const Uuid().v4(),
      title: json['title'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? const []).map((item) => item.toString()).toList(),
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ?? DateTime.now(),
      updatedAt: updatedAtValue is Timestamp
          ? updatedAtValue.toDate()
          : DateTime.tryParse(updatedAtValue?.toString() ?? ''),
      categoryId: json['categoryId'] as String?,
      categoryName: json['categoryName'] as String?,
      vendorId: json['vendorId'] as String?,
      status: json['status'] as String? ?? 'active',
      totalProducts: json['totalProducts'] as int? ?? (json['items'] as List<dynamic>? ?? []).length,
      userId: json['userId'] as String? ?? '',
      itemDetails: (json['itemDetails'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(),
      createdDate: json['createdDate'] as String? ?? '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      createdTime: json['createdTime'] as String? ?? '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      createdBy: json['createdBy'] as String? ?? '',
      modifiedBy: json['modifiedBy'] as String? ?? '',
      isDeleted: json['isDeleted'] as bool? ?? false,
      device: json['device'] as String? ?? '',
      appVersion: json['appVersion'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'items': items,
        'itemDetails': itemDetails,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'vendorId': vendorId,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt ?? createdAt),
        'createdDate': createdDate,
        'createdTime': createdTime,
        'totalProducts': totalProducts,
        'userId': userId,
        'createdBy': createdBy,
        'modifiedBy': modifiedBy,
        'isDeleted': isDeleted,
        'device': device,
        'appVersion': appVersion,
      };

  ShoppingListModel copyWith({
    String? id,
    String? title,
    List<String>? items,
    List<Map<String, dynamic>>? itemDetails,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? categoryId,
    String? categoryName,
    String? vendorId,
    String? status,
    int? totalProducts,
    String? userId,
    String? createdDate,
    String? createdTime,
    String? createdBy,
    String? modifiedBy,
    bool? isDeleted,
    String? device,
    String? appVersion,
  }) {
    return ShoppingListModel(
      id: id ?? this.id,
      title: title ?? this.title,
      items: items ?? this.items,
      itemDetails: itemDetails ?? this.itemDetails,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      vendorId: vendorId ?? this.vendorId,
      status: status ?? this.status,
      totalProducts: totalProducts ?? this.totalProducts,
      userId: userId ?? this.userId,
      createdDate: createdDate ?? this.createdDate,
      createdTime: createdTime ?? this.createdTime,
      createdBy: createdBy ?? this.createdBy,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      isDeleted: isDeleted ?? this.isDeleted,
      device: device ?? this.device,
      appVersion: appVersion ?? this.appVersion,
    );
  }

  @override
  List<Object?> get props => [id, title, items, itemDetails, createdAt, updatedAt, categoryId, categoryName, createdDate, createdTime, totalProducts, userId];
}
