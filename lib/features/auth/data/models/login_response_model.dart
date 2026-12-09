import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';

/// Maps API `LoginResponse.Data`.
class LoginResponseModel {
  const LoginResponseModel({
    required this.token,
    required this.refreshToken,
    required this.expiresAt,
    required this.employeeId,
    this.userId = '',
    required this.name,
    required this.email,
    required this.roles,
    this.primaryCompanyId = '',
    this.claims = const [],
    this.companies = const [],
    required this.baseUrl,
  });

  final String token;
  final String refreshToken;
  final DateTime? expiresAt;
  final String employeeId;
  final String userId;
  final String name;
  final String email;
  final List<String> roles;
  final String primaryCompanyId;
  final List<String> claims;
  final List<CompanyOption> companies;
  final String baseUrl;

  UserRole get primaryRole => UserRole.fromApiRoles(roles);

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      token: jsonText(jsonAt(json, 'Token')),
      refreshToken: jsonText(jsonAt(json, 'RefreshToken')),
      expiresAt: jsonDate(jsonAt(json, 'ExpiresAt')),
      employeeId: jsonText(jsonAt(json, 'EmployeeId')),
      userId: jsonText(jsonAt(json, 'UserId')),
      name: jsonText(jsonAt(json, 'Name')),
      email: jsonText(jsonAt(json, 'Email')),
      roles: _rolesOf(jsonAt(json, 'Roles')),
      primaryCompanyId: jsonText(jsonAt(json, 'PrimaryCompanyId')),
      claims: _rolesOf(jsonAt(json, 'Claims')),
      companies: [
        for (final item in jsonMaps(jsonAt(json, 'Companies')))
          CompanyOption.fromJson(item),
      ],
      baseUrl: jsonText(jsonAt(json, 'BaseUrl')),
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
