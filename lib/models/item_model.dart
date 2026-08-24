import 'package:equatable/equatable.dart';

class ItemModel extends Equatable {
  const ItemModel({this.id = '', this.name = '', this.quantity = 0});

  final String id;
  final String name;
  final int quantity;

  factory ItemModel.fromJson(Map<String, dynamic> json) => ItemModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        quantity: json['quantity'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'quantity': quantity};

  ItemModel copyWith({String? id, String? name, int? quantity}) => ItemModel(
        id: id ?? this.id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
      );

  @override
  List<Object?> get props => [id, name, quantity];
}
