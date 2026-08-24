import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  const CategoryModel({this.id = '', this.name = ''});

  final String id;
  final String name;

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  CategoryModel copyWith({String? id, String? name}) => CategoryModel(
        id: id ?? this.id,
        name: name ?? this.name,
      );

  @override
  List<Object?> get props => [id, name];
}
