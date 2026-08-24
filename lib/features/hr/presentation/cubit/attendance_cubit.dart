import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/domain/usecases/hr_usecases.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  AttendanceCubit({
    required GetAttendance getAttendance,
    required AddAttendance addAttendance,
    required UpdateAttendance updateAttendance,
  })  : _getAttendance = getAttendance,
        _addAttendance = addAttendance,
        _updateAttendance = updateAttendance,
        super(const AttendanceState());

  final GetAttendance _getAttendance;
  final AddAttendance _addAttendance;
  final UpdateAttendance _updateAttendance;

  static const departments = [
    'Administration',
    'Engineering',
    'HR & Recruitment',
  ];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getAttendance();
      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          visibleItems: _apply(items, state),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load attendance',
        ),
      );
    }
  }

  void applyFilters({
    required String employeeQuery,
    String? department,
    DateTime? fromDate,
    DateTime? toDate,
  }) {
    final next = state.copyWith(
      employeeQuery: employeeQuery,
      department: department,
      clearDepartment: department == null,
      fromDate: fromDate,
      clearFromDate: fromDate == null,
      toDate: toDate,
      clearToDate: toDate == null,
    );
    emit(next.copyWith(visibleItems: _apply(state.items, next)));
  }

  void resetFilters() {
    final next = state.copyWith(
      employeeQuery: '',
      clearDepartment: true,
      clearFromDate: true,
      clearToDate: true,
    );
    emit(next.copyWith(visibleItems: _apply(state.items, next)));
  }

  Future<void> add(Attendance attendance) async {
    final created = await _addAttendance(attendance);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _apply(items, state),
      ),
    );
  }

  Future<void> update(Attendance attendance) async {
    final updated = await _updateAttendance(attendance);
    final items = state.items
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _apply(items, state),
      ),
    );
  }

  /// Latest day per employee after filters (employee cards).
  List<Attendance> employeeCards(List<Attendance> filtered) {
    final latest = <String, Attendance>{};
    for (final item in filtered) {
      final key = item.employeeName.trim().toLowerCase();
      final existing = latest[key];
      if (existing == null || item.date.isAfter(existing.date)) {
        latest[key] = item;
      }
    }
    final list = latest.values.toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Attendance for [employeeName] in same calendar month as [month].
  List<Attendance> monthHistoryFor(String employeeName, DateTime month) {
    final name = employeeName.trim().toLowerCase();
    final list = state.items.where((item) {
      if (item.employeeName.trim().toLowerCase() != name) return false;
      return item.date.year == month.year && item.date.month == month.month;
    }).toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<Attendance> _apply(List<Attendance> source, AttendanceState filters) {
    final q = filters.employeeQuery.trim().toLowerCase();
    return source.where((item) {
      if (filters.department != null && item.department != filters.department) {
        return false;
      }
      if (filters.fromDate != null) {
        final from = DateTime(
          filters.fromDate!.year,
          filters.fromDate!.month,
          filters.fromDate!.day,
        );
        final d = DateTime(item.date.year, item.date.month, item.date.day);
        if (d.isBefore(from)) return false;
      }
      if (filters.toDate != null) {
        final to = DateTime(
          filters.toDate!.year,
          filters.toDate!.month,
          filters.toDate!.day,
        );
        final d = DateTime(item.date.year, item.date.month, item.date.day);
        if (d.isAfter(to)) return false;
      }
      if (q.isEmpty) return true;
      return item.employeeName.toLowerCase().contains(q);
    }).toList(growable: false);
  }
}
