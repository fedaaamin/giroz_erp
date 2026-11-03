import 'package:giroz_erp/core/constants/app_claims.dart';

enum UserRole {
  manager,
  employee;

  bool get isManager => this == UserRole.manager;
  bool get isEmployee => this == UserRole.employee;

  String get label => switch (this) {
        UserRole.manager => 'Manager',
        UserRole.employee => 'Employee',
      };

  static UserRole? fromPersisted(String? raw) {
    final key = raw?.trim().toLowerCase();
    return switch (key) {
      'manager' ||
      'admin' ||
      'administrator' ||
      'superadmin' ||
      'super admin' ||
      'system admin' ||
      'hr manager' ||
      'supervisor' =>
        UserRole.manager,
      'employee' || 'staff' || 'user' => UserRole.employee,
      _ => null,
    };
  }

  /// Maps API `Roles: string[]` → app role (manager wins if present).
  static UserRole fromApiRoles(List<String> roles) {
    for (final role in roles) {
      final mapped = fromPersisted(role);
      if (mapped == UserRole.manager) return UserRole.manager;
    }
    for (final role in roles) {
      final mapped = fromPersisted(role);
      if (mapped != null) return mapped;
    }
    return UserRole.employee;
  }

  /// Login claims that unlock manager HR hub (interim until User/Claims fetch).
  static UserRole fromApiRolesAndClaims(
    List<String> roles,
    List<String> claims,
  ) {
    final fromRoles = fromApiRoles(roles);
    if (fromRoles.isManager) return UserRole.manager;
    if (claims.hasAnyClaim(_managerHrClaims)) return UserRole.manager;
    return fromRoles;
  }

  static const _managerHrClaims = [
    GirozClaim.hrDashboard,
    GirozClaim.generalattendance,
  ];
}
