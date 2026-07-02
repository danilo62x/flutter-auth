import 'package:auth/domain/models/user.dart';

/// Raw API model with manual JSON (de)serialization.
class UserApiModel {
  const UserApiModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.avatar,
  });

  final String id;
  final String fullName;
  final String email;
  final String? avatar;

  factory UserApiModel.fromJson(Map<String, dynamic> json) => UserApiModel(
        id: json['id'] as String,
        fullName: (json['full_name'] ?? json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        avatar: json['avatar_url'] as String?,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'full_name': fullName,
        'email': email,
        'avatar_url': avatar,
      };

  /// Transform the transport model into the clean domain model.
  User toDomain() => User(id: id, name: fullName, email: email, avatarUrl: avatar);
}
