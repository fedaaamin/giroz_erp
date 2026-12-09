import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/auth/data/models/auth_params.dart';
import 'package:giroz_erp/features/auth/data/models/auth_failure.dart';
import 'package:giroz_erp/features/auth/data/models/user.dart';
import 'package:giroz_erp/features/auth/data/repos/auth_repository.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/profile/data/repos/profile_repository.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository repository,
    required ProfileRepository profileLocal,
  }) : _repository = repository,
       _profileLocal = profileLocal,
       super(const AuthInitial());

  final AuthRepository _repository;
  final ProfileRepository _profileLocal;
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
      final session = await _repository.restoreSession();
      if (isClosed) return;
      if (session != null) {
        _profileLocal.syncFromAuth(session.user);
        _safeEmit(
          AuthSuccess(
            session.user,
            companyId: session.companyId,
            companies: session.companies,
          ),
        );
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
      final session = await _repository.login(
        AuthParams(
          identifier: identifier,
          password: password,
          companyId: companyId,
          rememberMe: rememberMe,
        ),
      );
      _profileLocal.syncFromAuth(session.user);
      _safeEmit(
        AuthSuccess(
          session.user,
          companyId: session.companyId,
          companies: session.companies,
        ),
      );
    } on AuthFailureException catch (error) {
      _safeEmit(AuthFailure(error.code));
    } catch (_) {
      _safeEmit(const AuthFailure(AuthFailureCode.unknown));
    }
  }

  Future<void> selectCompany(CompanyOption company) async {
    final current = state;
    if (current is! AuthSuccess) return;
    final id = company.value.trim();
    if (id.isEmpty) return;

    final companies = [
      for (final item in current.companies)
        CompanyOption(
          value: item.value,
          text: item.text,
          selected: item.value == id,
        ),
    ];
    await _repository.selectCompany(id, companies);
    if (isClosed) return;

    final previous = current.user;
    _safeEmit(
      AuthSuccess(
        User(
          id: previous.id,
          userId: previous.userId,
          identifier: previous.identifier,
          companyId: id,
          displayName: previous.displayName,
          role: previous.role,
          email: previous.email,
        ),
        companyId: id,
        companies: companies,
      ),
    );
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
