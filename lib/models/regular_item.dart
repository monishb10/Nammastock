import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class RegularItem extends Equatable {
  const RegularItem({
    required this.id,
    required this.name,
    required this.createdAt,
    this.isChecked = false,
    this.order = 0,
    this.quantity,
    this.unit = '',
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final bool isChecked;
  final int order;
  final num? quantity;
  final String unit;

  factory RegularItem.create({required String name, required int order, num? quantity, String unit = ''}) {
    return RegularItem(
      id: const Uuid().v4(),
      name: name.trim(),
      createdAt: DateTime.now(),
      order: order,
      quantity: quantity,
      unit: unit,
    );
  }

  factory RegularItem.fromJson(Map<String, dynamic> json) {
    return RegularItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isChecked: json['isChecked'] as bool? ?? false,
      order: json['order'] as int? ?? 0,
      quantity: json['quantity'] is num ? json['quantity'] as num : num.tryParse(json['quantity']?.toString() ?? ''),
      unit: json['unit'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': Timestamp.fromDate(createdAt),
        'isChecked': isChecked,
        'order': order,
          'quantity': quantity,
          'unit': unit,
      };

        RegularItem copyWith({String? id, String? name, DateTime? createdAt, bool? isChecked, int? order, num? quantity, String? unit}) {
    return RegularItem(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      isChecked: isChecked ?? this.isChecked,
      order: order ?? this.order,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }

  @override
  List<Object?> get props => [id, name, createdAt, isChecked, order, quantity, unit];
}
