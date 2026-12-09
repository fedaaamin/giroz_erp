import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.identifier,
    required this.companyId,
    required this.displayName,
    required this.role,
    this.email = '',
    this.userId = '',
  });

  /// Employee id from auth `EmployeeId`.
  final String id;

  /// Auth `UserId` used for sales list scoping (`SalesPersonId`).
  final String userId;
  final String identifier;
  final String companyId;
  final String displayName;
  final UserRole role;
  final String email;

  String get primaryEmail => email.trim().isNotEmpty ? email : identifier;

  /// Prefer auth `UserId`; fall back to employee `id` for mock/local sessions.
  String get salesPersonId {
    final value = userId.trim();
    if (value.isNotEmpty) return value;
    return id.trim();
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    identifier,
    companyId,
    displayName,
    role,
    email,
  ];
}
