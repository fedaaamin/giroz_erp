import 'package:giroz_erp/features/auth/data/models/auth_params.dart';
import 'package:giroz_erp/features/auth/data/models/user.dart';

abstract class AuthRepository {
  Future<User> login(AuthParams params);
  Future<User?> restoreSession();
  Future<void> logout();
}
