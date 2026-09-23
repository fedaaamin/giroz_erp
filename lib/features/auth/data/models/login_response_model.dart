import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';

/// Maps API `LoginResponse.Data`.
class LoginResponseModel {
  const LoginResponseModel({
    required this.token,
    required this.refreshToken,
    required this.expiresAt,
    required this.employeeId,
    required this.name,
    required this.email,
    required this.roles,
    this.primaryCompanyId = '',
  });

  final String token;
  final String refreshToken;
  final DateTime? expiresAt;
  final String employeeId;
  final String name;
  final String email;
  final List<String> roles;
  final String primaryCompanyId;

  UserRole get primaryRole => UserRole.fromApiRoles(roles);

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      token: jsonText(jsonAt(json, 'Token')),
      refreshToken: jsonText(jsonAt(json, 'RefreshToken')),
      expiresAt: jsonDate(jsonAt(json, 'ExpiresAt')),
      employeeId: jsonText(jsonAt(json, 'EmployeeId')),
      name: jsonText(jsonAt(json, 'Name')),
      email: jsonText(jsonAt(json, 'Email')),
      roles: _rolesOf(jsonAt(json, 'Roles')),
      primaryCompanyId: jsonText(jsonAt(json, 'PrimaryCompanyId')),
    );
  }

  static List<String> _rolesOf(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item != null) item.toString(),
    ];
  }
}
