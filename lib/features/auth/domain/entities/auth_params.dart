import 'package:equatable/equatable.dart';

class AuthParams extends Equatable {
  const AuthParams({
    required this.identifier,
    required this.password,
    required this.companyId,
    this.rememberMe = false,
  });

  final String identifier;
  final String password;
  final String companyId;
  final bool rememberMe;

  @override
  List<Object?> get props => [identifier, password, companyId, rememberMe];
}
