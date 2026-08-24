import 'package:equatable/equatable.dart';

class VendorListModel extends Equatable {
  const VendorListModel({this.id = '', this.name = '', this.items = const []});

  final String id;
  final String name;
  final List<String> items;

  factory VendorListModel.fromJson(Map<String, dynamic> json) => VendorListModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        items: List<String>.from(json['items'] as List<dynamic>? ?? const []),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'items': items};

  VendorListModel copyWith({String? id, String? name, List<String>? items}) => VendorListModel(
        id: id ?? this.id,
        name: name ?? this.name,
        items: items ?? this.items,
      );

  @override
  List<Object?> get props => [id, name, items];
}
