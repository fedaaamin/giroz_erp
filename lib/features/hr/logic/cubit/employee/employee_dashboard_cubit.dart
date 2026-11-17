import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/features/hr/data/attendance_api_conflict.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_attendance_repository.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_dashboard_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_dashboard_state.dart';
import 'package:giroz_erp/features/hr/logic/services/attendance_check_in_out_action.dart';
import 'package:giroz_erp/features/hr/logic/services/attendance_location_resolver.dart';

class EmployeeDashboardCubit extends Cubit<EmployeeDashboardState> {
  EmployeeDashboardCubit({
    required HrAttendanceRepository attendance,
    required HrDashboardRepository dashboard,
    required BiometricAuthService biometric,
  })  : _attendance = attendance,
        _dashboard = dashboard,
        _biometric = biometric,
        super(const EmployeeDashboardState());

  final HrAttendanceRepository _attendance;
  final HrDashboardRepository _dashboard;
  final BiometricAuthService _biometric;
  final AttendanceLocationResolver _location =
      const AttendanceLocationResolver();
  final AttendanceCheckInOutAction _checkInOut =
      const AttendanceCheckInOutAction();
  bool _actionInFlight = false;

  Future<void> load() async {
    if (_actionInFlight) return;
    emit(
      state.copyWith(
        status: EmployeeDashboardStatus.loading,
        errorMessage: const Optional(null),
        actionMessage: const Optional(null),
      ),
    );
    try {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);

      final positionFuture = _location.resolve();
      final summaryFuture = _dashboard.getProfileDashboard();
      final todayFuture = _attendance.getAttendanceToday();
      final statsFuture = _attendance.getAttendanceSummary(
        startDate: monthStart,
        endDate: now,
      );

      final position = await positionFuture;
      GeofenceStatusResult? geo;
      if (position != null) {
        try {
          final status = await _attendance.validateLocation(
            latitude: position.latitude,
            longitude: position.longitude,
          );
          geo = GeofenceStatusResult(
            within: status.isWithinGeofence,
            label: status.isWithinGeofence
                ? (status.officeLocation?.trim().isNotEmpty == true
                    ? status.officeLocation!.trim()
                    : 'Within office zone')
                : (status.message?.trim().isNotEmpty == true
                    ? status.message!.trim()
                    : 'Outside office zone'),
          );
        } on ApiException {
          geo = const GeofenceStatusResult(
            within: null,
            label: 'Location unavailable',
          );
        } catch (_) {
          geo = const GeofenceStatusResult(
            within: null,
            label: 'Location unavailable',
          );
        }
      }

      final summary = await summaryFuture;
      final today = await todayFuture;
      final summaryStats = await statsFuture;

      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          summary: summary,
          today: Optional(today),
          attendanceSummary: summaryStats,
          withinOfficeZone: geo?.within,
          locationLabel: geo?.label ?? 'Enable location',
          errorMessage: const Optional(null),
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: Optional(e.message),
          locationLabel: state.locationLabel ?? 'Enable location',
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: const Optional('Failed to load dashboard'),
        ),
      );
    }
  }

  /// Force server check-out (no biometric) so Check In can work again.
  Future<void> forceCheckOut() async {
    if (_actionInFlight) return;
    _actionInFlight = true;
    try {
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.actionLoading,
          errorMessage: const Optional(null),
          actionMessage: const Optional(null),
        ),
      );

      final position = await _location.resolve(required: true);
      if (position == null) {
        emit(
          state.copyWith(
            status: EmployeeDashboardStatus.ready,
            errorMessage: const Optional(
              'Enable GPS + location permission, then try check-out again',
            ),
          ),
        );
        return;
      }

      AttendanceTodayModel result;
      try {
        result = await _attendance.checkOut(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } on ApiException catch (e) {
        // Already checked out / no open session — still reset UI.
        if (classifyAttendanceConflict(e) ==
            AttendanceApiConflict.alreadyCheckedOut) {
          result = AttendanceTodayModel(
            id: state.today?.id,
            date: state.today?.date,
            signIn: state.today?.signIn ?? 'done',
            signOut:
                state.today?.signOut ?? DateTime.now().toIso8601String(),
            checkInLocation: state.today?.checkInLocation,
          );
        } else {
          rethrow;
        }
      }

      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          today: Optional(result),
          summary: state.summary.copyWith(isCheckedIn: false),
          actionMessage: const Optional('Checked out — you can check in again'),
          errorMessage: const Optional(null),
        ),
      );
      unawaited(_refreshAfterAction());
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: Optional(e.message),
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: Optional('Check-out failed: $e'),
        ),
      );
    } finally {
      _actionInFlight = false;
    }
  }

  Future<void> toggleCheckInOut({
    required String biometricReason,
    required String biometricUnavailableMessage,
    required String biometricCanceledMessage,
    required String biometricFailedMessage,
  }) async {
    if (_actionInFlight ||
        state.status == EmployeeDashboardStatus.actionLoading) {
      return;
    }
    _actionInFlight = true;

    try {
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.actionLoading,
          errorMessage: const Optional(null),
          actionMessage: const Optional(null),
        ),
      );

      final position = await _location.resolve(required: true);
      if (position == null) {
        emit(
          state.copyWith(
            status: EmployeeDashboardStatus.ready,
            errorMessage: const Optional(
              'Enable GPS + location permission, then try check-in again',
            ),
          ),
        );
        return;
      }

      final bio = await _biometric.authenticate(reason: biometricReason);
      if (bio.outcome == BiometricAuthOutcome.canceled ||
          bio.outcome == BiometricAuthOutcome.failed) {
        final base = bio.outcome == BiometricAuthOutcome.canceled
            ? biometricCanceledMessage
            : biometricFailedMessage;
        emit(
          state.copyWith(
            status: EmployeeDashboardStatus.ready,
            errorMessage: Optional(
              bio.detail == null || bio.detail!.isEmpty
                  ? base
                  : '$base (${bio.detail})',
            ),
          ),
        );
        return;
      }

      final action = await _checkInOut.run(
        wantCheckOut: state.isCheckedIn,
        latitude: position.latitude,
        longitude: position.longitude,
        checkIn: _attendance.checkIn,
        checkOut: _attendance.checkOut,
      );
      final result = action.today;
      final wantCheckOut = action.didCheckOut;

      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          today: Optional(result),
          summary: state.summary.copyWith(isCheckedIn: result.isCheckedIn),
          actionMessage: Optional(
              wantCheckOut
                  ? 'Checked out successfully'
                  : 'Checked in successfully'),
          withinOfficeZone: result.isWithinGeofence ?? state.withinOfficeZone,
          locationLabel: result.isWithinGeofence == true
              ? 'Within office zone'
              : (result.checkInLocation ??
                  result.checkOutLocation ??
                  state.locationLabel),
        ),
      );

      unawaited(_refreshAfterAction());
    } on ApiException catch (e) {
      if (isClosed) return;
      final detail = e.errors.isEmpty
          ? e.message
          : '${e.message}: ${e.errors.join(', ')}';
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: Optional(detail),
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: Optional('Check-in/out failed: $e'),
        ),
      );
    } finally {
      _actionInFlight = false;
    }
  }

  Future<void> _refreshAfterAction() async {
    try {
      final today = await _attendance.getAttendanceToday();
      final summary = await _dashboard.getProfileDashboard();
      if (isClosed || _actionInFlight) return;
      final live = today ?? state.today;
      emit(
        state.copyWith(
          today: Optional(live),
          summary: summary.copyWith(
            isCheckedIn: live?.isCheckedIn ?? summary.isCheckedIn,
          ),
        ),
      );
    } on ApiException {
      // Keep prior UI state if refresh fails after a successful action.
    } catch (_) {
      // Keep prior UI state if refresh fails after a successful action.
    }
  }
}
