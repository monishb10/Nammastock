import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  const UserModel({
    this.id = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.photoUrl = '',
    this.premium = false,
    this.language = 'en',
    this.theme = 'light',
    this.lastLogin,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final bool premium;
  final String language;
  final String theme;
  final DateTime? lastLogin;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        photoUrl: json['photoUrl'] as String? ?? '',
        premium: json['premium'] as bool? ?? false,
        language: json['language'] as String? ?? 'en',
        theme: json['theme'] as String? ?? 'light',
        lastLogin: json['lastLogin'] != null
            ? DateTime.parse(json['lastLogin'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
        'premium': premium,
        'language': language,
        'theme': theme,
        if (lastLogin != null) 'lastLogin': lastLogin!.toIso8601String(),
      };

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    bool? premium,
    String? language,
    String? theme,
    DateTime? lastLogin,
  }) =>
      UserModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        photoUrl: photoUrl ?? this.photoUrl,
        premium: premium ?? this.premium,
        language: language ?? this.language,
        theme: theme ?? this.theme,
        lastLogin: lastLogin ?? this.lastLogin,
      );

  @override
  List<Object?> get props =>
      [id, name, email, phone, photoUrl, premium, language, theme, lastLogin];
}
