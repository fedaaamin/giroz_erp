import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';

/// Claim checks for the Tracker module.
abstract final class TrackerClaimAccess {
  static bool canAccess(ClaimsState claims) => claims.canAccessTrackerModule;
}
