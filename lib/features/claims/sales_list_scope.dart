import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';

/// Resolves `SalesPersonId` for sales list GETs when View All is missing.
abstract final class SalesListScope {
  static String? salesPersonId({
    required ClaimsCubit claims,
    required AuthCubit auth,
    required bool Function(ClaimsState claims) canViewAll,
  }) {
    if (canViewAll(claims.state)) return null;
    final state = auth.state;
    if (state is! AuthSuccess) return null;
    final id = state.user.salesPersonId;
    if (id.isEmpty) return null;
    return id;
  }
}
