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
  });

  final String id;
  final String identifier;
  final String companyId;
  final String displayName;
  final UserRole role;
  final String email;

  String get primaryEmail => email.trim().isNotEmpty ? email : identifier;

  @override
  List<Object?> get props => [
    id,
    identifier,
    companyId,
    displayName,
    role,
    email,
  ];
}
