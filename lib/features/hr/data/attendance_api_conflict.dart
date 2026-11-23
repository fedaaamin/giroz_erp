import 'package:giroz_erp/core/networking/api_exception.dart';

/// Maps attendance API text errors until the backend sends typed codes.
enum AttendanceApiConflict { alreadyCheckedIn, alreadyCheckedOut, other }

AttendanceApiConflict classifyAttendanceConflict(ApiException error) {
  final blob = '${error.message} ${error.errors.join(' ')}'.toLowerCase();

  final alreadyCheckedOut =
      (blob.contains('already') &&
          (blob.contains('check-out') ||
              blob.contains('checkout') ||
              blob.contains('checked out'))) ||
      blob.contains('not checked') ||
      blob.contains('no check') ||
      blob.contains('no open session');

  if (alreadyCheckedOut) {
    return AttendanceApiConflict.alreadyCheckedOut;
  }

  final alreadyCheckedIn =
      blob.contains('already') ||
      blob.contains('checked in') ||
      blob.contains('check-in') ||
      blob.contains('checkin') ||
      blob.contains('open session') ||
      blob.contains('موجود');

  if (alreadyCheckedIn) {
    return AttendanceApiConflict.alreadyCheckedIn;
  }

  return AttendanceApiConflict.other;
}
