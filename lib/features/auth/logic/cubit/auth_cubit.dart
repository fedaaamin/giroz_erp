import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/auth/data/models/auth_params.dart';
import 'package:giroz_erp/features/auth/data/models/auth_failure.dart';
import 'package:giroz_erp/features/auth/data/repos/auth_repository.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/profile/data/datasources/local_datasource.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository repository,
    required ProfileLocalDataSource profileLocal,
  })  : _repository = repository,
        _profileLocal = profileLocal,
        super(const AuthInitial());

  final AuthRepository _repository;
  final ProfileLocalDataSource _profileLocal;
  bool _restoring = false;
  bool _loggingOut = false;

  void _safeEmit(AuthState state) {
    if (!isClosed) emit(state);
  }

  Future<void> restoreSession() async {
    if (_restoring || isClosed) return;
    _restoring = true;
    _safeEmit(const AuthRestoring());
    try {
      final user = await _repository.restoreSession();
      if (isClosed) return;
      if (user != null) {
        _profileLocal.syncFromAuth(user);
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
      final user = await _repository.login(
        AuthParams(
          identifier: identifier,
          password: password,
          companyId: companyId,
          rememberMe: rememberMe,
        ),
      );
      _profileLocal.syncFromAuth(user);
      _safeEmit(AuthSuccess(user));
    } on AuthFailureException catch (error) {
      _safeEmit(AuthFailure(error.code));
    } catch (_) {
      _safeEmit(const AuthFailure(AuthFailureCode.unknown));
    }
  }

  Future<void> logout() async {
    if (_loggingOut || state is AuthInitial) return;
    _loggingOut = true;
    try {
      await _repository.logout();
      _safeEmit(const AuthInitial());
    } finally {
      _loggingOut = false;
    }
  }

  void reset() => _safeEmit(const AuthInitial());
}
