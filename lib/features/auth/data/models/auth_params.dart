import 'package:equatable/equatable.dart';

class AuthParams extends Equatable {
  const AuthParams({
    required this.identifier,
    required this.password,
    this.companyId = '',
    this.rememberMe = false,
    this.deviceId,
    this.deviceToken,
  });

  final String identifier;
  final String password;

  /// Used only by local mock fallback (not sent to HR API).
  final String companyId;
  final bool rememberMe;
  final String? deviceId;
  final String? deviceToken;

  @override
  List<Object?> get props => [
    identifier,
    password,
    companyId,
    rememberMe,
    deviceId,
    deviceToken,
  ];
}
