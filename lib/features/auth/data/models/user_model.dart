import 'package:giroz_erp/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.identifier,
    required super.companyId,
    required super.displayName,
  });

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      identifier: entity.identifier,
      companyId: entity.companyId,
      displayName: entity.displayName,
    );
  }

  UserEntity toEntity() => this;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'identifier': identifier,
      'companyId': companyId,
      'displayName': displayName,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      identifier: json['identifier'] as String,
      companyId: json['companyId'] as String,
      displayName: json['displayName'] as String,
    );
  }
}
