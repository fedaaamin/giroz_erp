import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_entity.dart';
import 'package:giroz_erp/features/auth/domain/failures/auth_failure.dart';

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
  const AuthSuccess(this.user);

  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.code);

  final AuthFailureCode code;

  @override
  List<Object?> get props => [code];
}
