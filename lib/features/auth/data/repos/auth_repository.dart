import 'package:giroz_erp/features/auth/data/models/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_session.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';

abstract class AuthRepository {
  Future<AuthSession> login(AuthParams params);
  Future<AuthSession?> restoreSession();
  Future<void> logout();
  Future<void> selectCompany(String companyId, List<CompanyOption> companies);
}
