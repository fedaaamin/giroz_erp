import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/auth/data/models/user.dart';
import 'package:giroz_erp/features/auth/data/models/auth_failure.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Checking persisted "Remember Me" session on app start.
final class AuthRestoring extends AuthState {
  const AuthRestoring();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthSuccess extends AuthState {
  const AuthSuccess(
    this.user, {
    required this.companyId,
    this.companies = const [],
  });

  final User user;
  final String companyId;
  final List<CompanyOption> companies;

  @override
  List<Object?> get props => [user, companyId, companies];
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.code);

  final AuthFailureCode code;

  @override
  List<Object?> get props => [code];
}
