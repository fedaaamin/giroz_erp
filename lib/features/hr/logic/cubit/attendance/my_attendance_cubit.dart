import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_attendance_repository.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/my_attendance_state.dart';

class MyAttendanceCubit extends Cubit<MyAttendanceState> {
  MyAttendanceCubit({required HrAttendanceRepository remote})
      : _remote = remote,
        super(
          MyAttendanceState(
            endDate: DateTime.now(),
          ),
        );

  final HrAttendanceRepository _remote;
  String _employeeName = '';

  void setEmployeeName(String name) {
    _employeeName = name.trim().isEmpty ? 'Me' : name.trim();
  }

  Future<void> load() async {
    emit(
      state.copyWith(
        status: MyAttendanceStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final page = await _remote.getAttendanceHistory(
        startDate: state.startDate,
        endDate: _endOfDay(state.endDate),
        pageNumber: 1,
        pageSize: 100,
      );
      final items = page.items
          .map((e) => _toAttendance(e, _employeeName))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(
        state.copyWith(
          status: MyAttendanceStatus.ready,
          items: items,
          errorMessage: const Optional(null),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: MyAttendanceStatus.failure,
          errorMessage: Optional(e.message),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: MyAttendanceStatus.failure,
          errorMessage: const Optional('Failed to load attendance'),
        ),
      );
    }
  }

  Future<void> applyDateFilter({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    emit(
      state.copyWith(
        startDate: Optional(startDate),
        endDate: Optional(endDate),
      ),
    );
    await load();
  }

  Future<void> resetFilters() async {
    final now = DateTime.now();
    emit(
      state.copyWith(
        startDate: Optional(DateTime(now.year, now.month, 1)),
        endDate: Optional(now),
      ),
    );
    await load();
  }

  static DateTime? _endOfDay(DateTime? d) {
    if (d == null) return null;
    return DateTime(d.year, d.month, d.day, 23, 59, 59);
  }

  static Attendance _toAttendance(AttendanceTodayModel m, String name) {
    final date = _parseDate(m.date) ?? DateTime.now();
    final checkIn = (m.signIn ?? '').trim();
    final checkOut = (m.signOut ?? '').trim();
    final working = (m.workingHours ?? '').trim();
    final status = (m.workingHoursStatus ?? m.signInStatus ?? working).trim();
    return Attendance(
      id: '${m.id ?? date.toIso8601String()}',
      employeeName: name,
      department: '',
      date: date,
      checkIn: checkIn.isEmpty ? '-' : _normalizeTime(checkIn),
      checkOut: checkOut.isEmpty ? null : _normalizeTime(checkOut),
      signInStatus: (m.signInStatus ?? '').trim().isEmpty
          ? null
          : m.signInStatus!.trim(),
      signOutStatus: (m.signOutStatus ?? '').trim().isEmpty
          ? null
          : m.signOutStatus!.trim(),
      workingHours: working.isEmpty ? null : _normalizeTime(working),
      status: status,
    );
  }

  static DateTime? _parseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }
    return null;
  }

  static String _normalizeTime(String raw) {
    // API may send TimeSpan "08:30:00" or "8:30:00.0000000"
    final clean = raw.split('.').first.trim();
    final parts = clean.split(':');
    if (parts.length >= 2) {
      final h = parts[0].padLeft(2, '0');
      final m = parts[1].padLeft(2, '0');
      final s = parts.length > 2 ? parts[2].padLeft(2, '0') : '00';
      return '$h:$m:$s';
    }
    return clean;
  }
}
