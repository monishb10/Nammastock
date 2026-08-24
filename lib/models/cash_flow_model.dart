import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class CashFlowModel extends Equatable {
  const CashFlowModel({
    required this.id,
    required this.shoppingListId,
    required this.shoppingListName,
    required this.amount,
    required this.createdAt,
    required this.imagePath,
  });

  final String id;
  final String shoppingListId;
  final String shoppingListName;
  final double amount;
  final DateTime createdAt;
  final String imagePath;

  factory CashFlowModel.fromJson(Map<String, dynamic> json, {String? id}) {
    final createdAtValue = json['createdAt'];
    return CashFlowModel(
      id: id ?? json['id'] as String? ?? '',
      shoppingListId: json['shoppingListId'] as String? ?? '',
      shoppingListName: json['shoppingListName'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ?? DateTime.now(),
      imagePath: json['imagePath'] as String? ?? 'lib/images/ns_logo_main.png',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'shoppingListId': shoppingListId,
        'shoppingListName': shoppingListName,
        'amount': amount,
        'createdAt': Timestamp.fromDate(createdAt),
        'imagePath': imagePath,
      };

  CashFlowModel copyWith({String? id, String? shoppingListId, String? shoppingListName, double? amount, DateTime? createdAt, String? imagePath}) => CashFlowModel(
        id: id ?? this.id,
        shoppingListId: shoppingListId ?? this.shoppingListId,
        shoppingListName: shoppingListName ?? this.shoppingListName,
        amount: amount ?? this.amount,
        createdAt: createdAt ?? this.createdAt,
        imagePath: imagePath ?? this.imagePath,
      );

  @override
  List<Object?> get props => [id, shoppingListId, shoppingListName, amount, createdAt];
}
