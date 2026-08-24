import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

class BillCategory extends Equatable {
  const BillCategory({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.modifiedBy,
    required this.device,
    required this.appVersion,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String modifiedBy;
  final String device;
  final String appVersion;

  factory BillCategory.create({
    required String name,
    String createdBy = '',
    String modifiedBy = '',
    String device = 'unknown',
    String appVersion = 'unknown',
  }) {
    final now = DateTime.now();
    return BillCategory(
      id: const Uuid().v4(),
      name: name.trim(),
      createdAt: now,
      updatedAt: now,
      createdBy: createdBy,
      modifiedBy: modifiedBy,
      device: device,
      appVersion: appVersion,
    );
  }

  factory BillCategory.fromJson(Map<String, dynamic> json, {String? id}) {
    final createdAtValue = json['createdAt'];
    final updatedAtValue = json['updatedAt'];
    return BillCategory(
      id: id ?? json['id'] as String? ?? const Uuid().v4(),
      name: json['name'] as String? ?? '',
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ?? DateTime.now(),
      updatedAt: updatedAtValue is Timestamp
          ? updatedAtValue.toDate()
          : DateTime.tryParse(updatedAtValue?.toString() ?? '') ?? DateTime.now(),
      createdBy: json['createdBy'] as String? ?? '',
      modifiedBy: json['modifiedBy'] as String? ?? '',
      device: json['device'] as String? ?? '',
      appVersion: json['appVersion'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'createdBy': createdBy,
        'modifiedBy': modifiedBy,
        'device': device,
        'appVersion': appVersion,
        'nameLower': name.toLowerCase(),
      };

  BillCategory copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? modifiedBy,
    String? device,
    String? appVersion,
  }) {
    return BillCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      device: device ?? this.device,
      appVersion: appVersion ?? this.appVersion,
    );
  }

  @override
  List<Object?> get props => [id, name, updatedAt];
}
