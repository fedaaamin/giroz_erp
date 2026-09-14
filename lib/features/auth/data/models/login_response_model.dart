import 'package:giroz_erp/features/auth/domain/entities/user_role.dart';

/// Maps API `LoginResponse.Data` payload.
class LoginResponseModel {
  const LoginResponseModel({
    required this.token,
    required this.refreshToken,
    required this.expiresAt,
    required this.employeeId,
    required this.name,
    required this.email,
    required this.roles,
  });

  final String token;
  final String refreshToken;
  final DateTime? expiresAt;
  final String employeeId;
  final String name;
  final String email;
  final List<String> roles;

  UserRole get primaryRole => UserRole.fromApiRoles(roles);

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final rolesRaw = json['Roles'] ?? json['roles'];
    final roles = <String>[];
    if (rolesRaw is List) {
      for (final r in rolesRaw) {
        if (r == null) continue;
        roles.add(r.toString());
      }
    }

    final expiresRaw = json['ExpiresAt'] ?? json['expiresAt'];
    return LoginResponseModel(
      token: (json['Token'] ?? json['token'] ?? '').toString(),
      refreshToken:
          (json['RefreshToken'] ?? json['refreshToken'] ?? '').toString(),
      expiresAt: expiresRaw == null
          ? null
          : DateTime.tryParse(expiresRaw.toString()),
      employeeId: (json['EmployeeId'] ?? json['employeeId'] ?? '').toString(),
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      email: (json['Email'] ?? json['email'] ?? '').toString(),
      roles: roles,
    );
  }
}
