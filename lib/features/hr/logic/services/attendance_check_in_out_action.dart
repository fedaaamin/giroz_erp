import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/attendance_api_conflict.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_models.dart';

typedef AttendanceLatLngCall = Future<AttendanceTodayModel> Function({
  required double latitude,
  required double longitude,
});

class AttendanceCheckInOutResult {
  const AttendanceCheckInOutResult({
    required this.today,
    required this.didCheckOut,
  });

  final AttendanceTodayModel today;
  final bool didCheckOut;
}

/// Shared check-in/out + already-checked-in recovery.
class AttendanceCheckInOutAction {
  const AttendanceCheckInOutAction();

  Future<AttendanceCheckInOutResult> run({
    required bool wantCheckOut,
    required double latitude,
    required double longitude,
    required AttendanceLatLngCall checkIn,
    required AttendanceLatLngCall checkOut,
  }) async {
    try {
      final result = wantCheckOut
          ? await checkOut(latitude: latitude, longitude: longitude)
          : await checkIn(latitude: latitude, longitude: longitude);
      return AttendanceCheckInOutResult(
        today: result,
        didCheckOut: wantCheckOut,
      );
    } on ApiException catch (error) {
      final conflict = classifyAttendanceConflict(error);
      if (wantCheckOut ||
          conflict != AttendanceApiConflict.alreadyCheckedIn) {
        rethrow;
      }

      await checkOut(latitude: latitude, longitude: longitude);
      final result = await checkIn(
        latitude: latitude,
        longitude: longitude,
      );
      return AttendanceCheckInOutResult(
        today: result,
        didCheckOut: false,
      );
    }
  }
}
