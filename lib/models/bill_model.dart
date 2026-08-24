import 'package:equatable/equatable.dart';

class BillModel extends Equatable {
  const BillModel({this.id = '', this.vendorId = '', this.amount = 0});

  final String id;
  final String vendorId;
  final double amount;

  factory BillModel.fromJson(Map<String, dynamic> json) => BillModel(
        id: json['id'] as String? ?? '',
        vendorId: json['vendorId'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {'id': id, 'vendorId': vendorId, 'amount': amount};

  BillModel copyWith({String? id, String? vendorId, double? amount}) => BillModel(
        id: id ?? this.id,
        vendorId: vendorId ?? this.vendorId,
        amount: amount ?? this.amount,
      );

  @override
  List<Object?> get props => [id, vendorId, amount];
}
