import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/network/api_exception.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/features/hr/data/datasources/hr_remote_datasource.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_models.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/employee_dashboard_location.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/employee_dashboard_state.dart';

class EmployeeDashboardCubit extends Cubit<EmployeeDashboardState> {
  EmployeeDashboardCubit({
    required HrRemoteDataSource remote,
    required BiometricAuthService biometric,
  })  : _remote = remote,
        _biometric = biometric,
        super(const EmployeeDashboardState());

  final HrRemoteDataSource _remote;
  final BiometricAuthService _biometric;
  final EmployeeDashboardLocation _location = const EmployeeDashboardLocation();
  bool _actionInFlight = false;

  Future<void> load() async {
    if (_actionInFlight) return;
    emit(
      state.copyWith(
        status: EmployeeDashboardStatus.loading,
        clearError: true,
        clearActionMessage: true,
      ),
    );
    try {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);

      final positionFuture = _location.resolve();
      final summaryFuture = _remote.getProfileDashboard();
      final todayFuture = _remote.getAttendanceToday();
      final statsFuture = _remote.getAttendanceSummary(
        startDate: monthStart,
        endDate: now,
      );

      final position = await positionFuture;
      GeofenceStatusResult? geo;
      if (position != null) {
        try {
          final status = await _remote.validateLocation(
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
          today: today,
          attendanceSummary: summaryStats,
          withinOfficeZone: geo?.within,
          locationLabel: geo?.label ?? 'Enable location',
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: e.message,
          locationLabel: state.locationLabel ?? 'Enable location',
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: 'Failed to load dashboard',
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
          clearError: true,
          clearActionMessage: true,
        ),
      );

      final position = await _location.resolve(required: true);
      if (position == null) {
        emit(
          state.copyWith(
            status: EmployeeDashboardStatus.ready,
            errorMessage:
                'Enable GPS + location permission, then try check-out again',
          ),
        );
        return;
      }

      AttendanceTodayModel result;
      try {
        result = await _remote.checkOut(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } on ApiException catch (e) {
        // Already checked out / no open session — still reset UI.
        final msg = e.message.toLowerCase();
        if (msg.contains('already') ||
            msg.contains('not checked') ||
            msg.contains('no check') ||
            msg.contains('check-out') ||
            msg.contains('checkout')) {
          result = AttendanceTodayModel(
            id: state.today?.id,
            date: state.today?.date,
            signIn: state.today?.signIn ?? 'done',
            signOut: state.today?.signOut ??
                DateTime.now().toIso8601String(),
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
          today: result,
          summary: state.summary.copyWith(isCheckedIn: false),
          actionMessage: 'Checked out — you can check in again',
          clearError: true,
        ),
      );
      unawaited(_refreshAfterAction());
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: 'Check-out failed: $e',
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
          clearError: true,
          clearActionMessage: true,
        ),
      );

      final position = await _location.resolve(required: true);
      if (position == null) {
        emit(
          state.copyWith(
            status: EmployeeDashboardStatus.ready,
            errorMessage:
                'Enable GPS + location permission, then try check-in again',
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
            errorMessage: bio.detail == null || bio.detail!.isEmpty
                ? base
                : '$base (${bio.detail})',
          ),
        );
        return;
      }

      var wantCheckOut = state.isCheckedIn;
      AttendanceTodayModel result;

      try {
        result = wantCheckOut
            ? await _remote.checkOut(
                latitude: position.latitude,
                longitude: position.longitude,
              )
            : await _remote.checkIn(
                latitude: position.latitude,
                longitude: position.longitude,
              );
      } on ApiException catch (e) {
        // Stale UI: trying check-in but server still open → check out then in.
        final msg = '${e.message} ${e.errors.join(' ')}'.toLowerCase();
        final alreadyIn = !wantCheckOut &&
            (msg.contains('already') ||
                msg.contains('checked in') ||
                msg.contains('check-in') ||
                msg.contains('checkin') ||
                msg.contains('open session') ||
                msg.contains('موجود'));
        if (!alreadyIn) rethrow;

        await _remote.checkOut(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        result = await _remote.checkIn(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        wantCheckOut = false;
      }

      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          today: result,
          summary: state.summary.copyWith(isCheckedIn: result.isCheckedIn),
          actionMessage: wantCheckOut
              ? 'Checked out successfully'
              : 'Checked in successfully',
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
          errorMessage: detail,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDashboardStatus.ready,
          errorMessage: 'Check-in/out failed: $e',
        ),
      );
    } finally {
      _actionInFlight = false;
    }
  }

  Future<void> _refreshAfterAction() async {
    try {
      final today = await _remote.getAttendanceToday();
      final summary = await _remote.getProfileDashboard();
      if (isClosed || _actionInFlight) return;
      final live = today ?? state.today;
      emit(
        state.copyWith(
          today: live,
          summary: summary.copyWith(
            isCheckedIn: live?.isCheckedIn ?? summary.isCheckedIn,
          ),
        ),
      );
    } catch (_) {}
  }
}
