import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';

class HrAttendanceDurationInfo {
  const HrAttendanceDurationInfo({
    required this.label,
    required this.flagged,
  });

  final String label;
  final bool flagged;
}

abstract final class HrAttendanceCardDuration {
  const HrAttendanceCardDuration._();

  static String formatClock(String raw) {
    final clean = raw.split('.').first.trim();
    final parts = clean.split(':');
    if (parts.length == 2) return '${parts[0]}:${parts[1]}:00';
    if (parts.length >= 3) {
      return '${parts[0]}:${parts[1]}:${parts[2].padLeft(2, '0')}';
    }
    return clean;
  }

  static HrAttendanceDurationInfo of(Attendance record) {
    final apiHours = (record.workingHours ?? '').trim();
    if (apiHours.isNotEmpty && apiHours != '-') {
      final label = formatClock(apiHours);
      final secs = _toSeconds(label);
      final flagged = secs != null && secs > 0 && secs < 300;
      return HrAttendanceDurationInfo(label: label, flagged: flagged);
    }

    if (!record.hasCheckedOut) {
      return const HrAttendanceDurationInfo(label: '00:00:00', flagged: false);
    }
    final inSec = _toSeconds(record.checkIn);
    final outSec = _toSeconds(record.checkOut!);
    if (inSec == null || outSec == null) {
      return const HrAttendanceDurationInfo(label: '00:00:00', flagged: false);
    }
    var diff = outSec - inSec;
    if (diff < 0) diff += 24 * 3600;
    final flagged = diff > 0 && diff < 300;
    return HrAttendanceDurationInfo(
      label: _secondsLabel(diff),
      flagged: flagged,
    );
  }

  static int? _toSeconds(String raw) {
    if (raw.trim().isEmpty || raw == '-') return null;
    final clean = raw.split('.').first.trim();
    final parts = clean.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final s = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
    return h * 3600 + m * 60 + s;
  }

  static String _secondsLabel(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }
}
