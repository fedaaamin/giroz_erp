import 'package:giroz_erp/features/auth/data/models/user.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';

/// Logged-in user plus the company lookup from the auth API.
class AuthSession {
  const AuthSession({
    required this.user,
    required this.companyId,
    required this.companies,
  });

  final User user;
  final String companyId;
  final List<CompanyOption> companies;
}
