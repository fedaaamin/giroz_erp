import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/claims/crm_claim_codes.dart';
import 'package:giroz_erp/features/claims/data/repos/claims_repository.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';

class ClaimsCubit extends Cubit<ClaimsState> {
  ClaimsCubit({required ClaimsRepository repository})
      : _repository = repository,
        super(const ClaimsState());

  final ClaimsRepository _repository;
  int _loadRequestId = 0;

  bool get hasAnyClaim => state.hasAnyClaim;

  bool get canAccessCrmModule => state.canAccessCrmModule;

  bool hasClaim(CrmClaimCode claim) => state.hasClaim(claim);

  Future<void> load() async {
    final requestId = ++_loadRequestId;
    emit(state.copyWith(status: ClaimsStatus.loading, clearError: true));
    try {
      final claims = await _repository.getCrmClaims();
      if (isClosed || requestId != _loadRequestId) return;
      emit(
        ClaimsState(
          status: ClaimsStatus.success,
          claims: claims,
          claimCodes: {
            for (final claim in claims)
              if (claim.claimCode.isNotEmpty) claim.claimCode,
          },
        ),
      );
    } catch (error) {
      if (isClosed || requestId != _loadRequestId) return;
      emit(
        state.copyWith(
          status: ClaimsStatus.failure,
          claims: const [],
          claimCodes: const {},
          errorMessage: _errorText(error),
        ),
      );
    }
  }

  void clear() {
    _loadRequestId++;
    emit(const ClaimsState());
  }

  String _errorText(Object error) {
    if (error is ApiException) return error.message;
    return 'Failed to load CRM claims';
  }
}
