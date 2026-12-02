import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';

enum ClaimsStatus { initial, loading, success, failure }

class ClaimsState extends Equatable {
  const ClaimsState({
    this.status = ClaimsStatus.initial,
    this.claimCodes = const {},
    this.errorMessage,
  });

  final ClaimsStatus status;
  final Set<String> claimCodes;
  final String? errorMessage;

  bool get hasAnyClaim => claimCodes.isNotEmpty;

  bool get isReady => status == ClaimsStatus.success;

  bool hasClaim(GirozClaim claim) {
    if (claim == GirozClaim.unknown) return false;
    final search = claim.value.toLowerCase();
    for (final code in claimCodes) {
      if (code.toLowerCase() == search) return true;
    }
    return false;
  }

  bool hasAny(Iterable<GirozClaim> claims) {
    for (final claim in claims) {
      if (hasClaim(claim)) return true;
    }
    return false;
  }

  bool hasAll(Iterable<GirozClaim> claims) {
    for (final claim in claims) {
      if (!hasClaim(claim)) return false;
    }
    return true;
  }

  /// Module / action allowed only after successful load + matching claim(s).
  bool allows(GirozClaim claim) => isReady && hasClaim(claim);

  bool allowsAll(Iterable<GirozClaim> claims) => isReady && hasAll(claims);

  bool allowsAny(Iterable<GirozClaim> claims) => isReady && hasAny(claims);

  bool get canAccessCrmModule => allows(GirozClaim.leadCrm);

  bool get canAccessSalesModule => allows(GirozClaim.sales);

  bool get canAccessHrModule => allows(GirozClaim.canSeeHrModule);

  /// Company flag is the main gate; claim check can be tightened later.
  bool get canAccessTrackerModule => isReady;

  bool get canAccessTaskModule =>
      allows(GirozClaim.taskmanagementmaindashboard);

  ClaimsState copyWith({
    ClaimsStatus? status,
    Set<String>? claimCodes,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ClaimsState(
      status: status ?? this.status,
      claimCodes: claimCodes ?? this.claimCodes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, claimCodes, errorMessage];
}
