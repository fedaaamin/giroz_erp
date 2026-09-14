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
      'manager' || 'admin' || 'administrator' || 'hr manager' || 'supervisor' =>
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
}
