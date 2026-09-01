import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/failures/auth_failure.dart';
import 'package:giroz_erp/features/auth/domain/usecases/login_usecase.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required LoginUseCase loginUseCase,
    required RestoreSessionUseCase restoreSessionUseCase,
    required LogoutUseCase logoutUseCase,
  })  : _loginUseCase = loginUseCase,
        _restoreSessionUseCase = restoreSessionUseCase,
        _logoutUseCase = logoutUseCase,
        super(const AuthInitial());

  final LoginUseCase _loginUseCase;
  final RestoreSessionUseCase _restoreSessionUseCase;
  final LogoutUseCase _logoutUseCase;
  bool _restoring = false;

  void _safeEmit(AuthState state) {
    if (!isClosed) emit(state);
  }

  Future<void> restoreSession() async {
    if (_restoring || isClosed) return;
    _restoring = true;
    _safeEmit(const AuthRestoring());
    try {
      final user = await _restoreSessionUseCase();
      if (isClosed) return;
      if (user != null) {
        _safeEmit(AuthSuccess(user));
      } else {
        _safeEmit(const AuthInitial());
      }
    } catch (_) {
      _safeEmit(const AuthInitial());
    } finally {
      _restoring = false;
    }
  }

  Future<void> login({
    required String identifier,
    required String password,
    required String companyId,
    bool rememberMe = false,
  }) async {
    _safeEmit(const AuthLoading());
    try {
      final user = await _loginUseCase(
        AuthParams(
          identifier: identifier,
          password: password,
          companyId: companyId,
          rememberMe: rememberMe,
        ),
      );
      _safeEmit(AuthSuccess(user));
    } on AuthFailureException catch (error) {
      _safeEmit(AuthFailure(error.code));
    } catch (_) {
      _safeEmit(const AuthFailure(AuthFailureCode.unknown));
    }
  }

  Future<void> logout() async {
    await _logoutUseCase();
    _safeEmit(const AuthInitial());
  }

  void reset() => _safeEmit(const AuthInitial());
}
