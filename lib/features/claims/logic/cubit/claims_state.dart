import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/claims/crm_claim_codes.dart';
import 'package:giroz_erp/features/claims/data/models/crm_claim.dart';

enum ClaimsStatus { initial, loading, success, failure }

class ClaimsState extends Equatable {
  const ClaimsState({
    this.status = ClaimsStatus.initial,
    this.claims = const [],
    this.claimCodes = const {},
    this.errorMessage,
  });

  final ClaimsStatus status;
  final List<CrmClaim> claims;
  final Set<String> claimCodes;
  final String? errorMessage;

  bool get hasAnyClaim => claimCodes.isNotEmpty;

  bool hasClaim(CrmClaimCode claim) => claimCodes.contains(claim.code);

  /// CRM menu (`LCRM`). Allow while loading; hide after failed/empty success.
  bool get canAccessCrmModule {
    if (status == ClaimsStatus.failure) return false;
    if (status != ClaimsStatus.success) return true;
    return hasClaim(CrmClaimCode.leadCrmMenu);
  }

  ClaimsState copyWith({
    ClaimsStatus? status,
    List<CrmClaim>? claims,
    Set<String>? claimCodes,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ClaimsState(
      status: status ?? this.status,
      claims: claims ?? this.claims,
      claimCodes: claimCodes ?? this.claimCodes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, claims, claimCodes, errorMessage];
}
