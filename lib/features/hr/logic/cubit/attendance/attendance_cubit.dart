import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_attendance_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  AttendanceCubit({required HrAttendanceRepository repository})
    : _repository = repository,
      super(const AttendanceState());

  final HrAttendanceRepository _repository;

  static const _pageSize = 20;

  Future<void> load() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: ListStatus.loading,
        errorMessage: const Optional(null),
        pageNumber: 1,
        hasNextPage: false,
        loadingMore: false,
      ),
    );
    await _fetchPage(
      pageNumber: 1,
      replace: true,
      fromDate: state.fromDate,
      toDate: state.toDate,
      departmentId: state.departmentId,
      employeeId: state.employeeId,
    );
  }

  Future<void> loadFilterLookups() async {
    if (isClosed) return;
    if (state.lookups.departments.isNotEmpty ||
        state.lookups.employees.isNotEmpty) {
      return;
    }
    emit(state.copyWith(lookupsLoading: true));
    try {
      final lookups = await _repository.getAttendanceFilterLookups();
      if (isClosed) return;
      emit(state.copyWith(lookups: lookups, lookupsLoading: false));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(lookupsLoading: false));
    }
  }

  Future<void> loadMore() async {
    if (isClosed) return;
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;
    emit(state.copyWith(loadingMore: true));
    await _fetchPage(
      pageNumber: state.pageNumber + 1,
      replace: false,
      fromDate: state.fromDate,
      toDate: state.toDate,
      departmentId: state.departmentId,
      employeeId: state.employeeId,
    );
  }

  Future<void> applyFilters({
    int? departmentId,
    String? employeeId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    if (isClosed) return;
    final next = state.copyWith(
      departmentId: Optional(departmentId),
      employeeId: Optional(
        employeeId == null || employeeId.trim().isEmpty ? null : employeeId,
      ),
      fromDate: Optional(fromDate),
      toDate: Optional(toDate),
      status: ListStatus.loading,
      errorMessage: const Optional(null),
      pageNumber: 1,
      hasNextPage: false,
      loadingMore: false,
    );
    emit(next);
    await _fetchPage(
      pageNumber: 1,
      replace: true,
      fromDate: fromDate,
      toDate: toDate,
      departmentId: departmentId,
      employeeId: employeeId,
    );
  }

  Future<void> resetFilters() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        departmentId: const Optional(null),
        employeeId: const Optional(null),
        fromDate: const Optional(null),
        toDate: const Optional(null),
        status: ListStatus.loading,
        errorMessage: const Optional(null),
        pageNumber: 1,
        hasNextPage: false,
        loadingMore: false,
      ),
    );
    await _fetchPage(
      pageNumber: 1,
      replace: true,
      fromDate: null,
      toDate: null,
      departmentId: null,
      employeeId: null,
    );
  }

  /// Month history for one employee (card tap → month page).
  Future<List<Attendance>> fetchEmployeeMonthHistory({
    required String employeeId,
    required DateTime month,
  }) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final page = await _repository.getTeamAttendanceHistory(
      employeeId: employeeId,
      startDate: start,
      endDate: end,
      pageNumber: 1,
      pageSize: 100,
    );
    final records = page.items.map(_toAttendance).toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));
    return records;
  }

  Future<AttendanceTodayModel?> fetchAttendanceToday() {
    return _repository.getAttendanceToday();
  }

  Future<AttendanceTodayModel> checkIn({
    required double latitude,
    required double longitude,
  }) {
    return _repository.checkIn(latitude: latitude, longitude: longitude);
  }

  Future<AttendanceTodayModel> checkOut({
    required double latitude,
    required double longitude,
  }) {
    return _repository.checkOut(latitude: latitude, longitude: longitude);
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
    final list =
        state.items
            .where((item) {
              if (item.employeeName.trim().toLowerCase() != name) return false;
              return item.date.year == month.year &&
                  item.date.month == month.month;
            })
            .toList(growable: false)
          ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> _fetchPage({
    required int pageNumber,
    required bool replace,
    required DateTime? fromDate,
    required DateTime? toDate,
    required int? departmentId,
    required String? employeeId,
  }) async {
    try {
      final page = await _repository.getTeamAttendanceHistory(
        startDate: fromDate,
        endDate: toDate,
        departmentId: departmentId,
        employeeId: employeeId,
        pageNumber: pageNumber,
        pageSize: _pageSize,
      );
      if (isClosed) return;

      final mapped = page.items.map(_toAttendance).toList(growable: false);
      final items = replace ? mapped : _append(mapped);
      items.sort((a, b) => b.date.compareTo(a.date));

      final hasNext =
          page.hasNextPage ||
          (page.totalPages > 0 && page.pageNumber < page.totalPages) ||
          mapped.length >= _pageSize;

      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          pageNumber: page.pageNumber,
          hasNextPage: hasNext && mapped.isNotEmpty,
          loadingMore: false,
          errorMessage: const Optional(null),
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: replace ? ListStatus.failure : state.status,
          errorMessage: replace ? Optional(e.message) : null,
          loadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: replace ? ListStatus.failure : state.status,
          errorMessage: replace
              ? const Optional('Failed to load attendance')
              : null,
          loadingMore: false,
        ),
      );
    }
  }

  List<Attendance> _append(List<Attendance> incoming) {
    final ids = {for (final item in state.items) item.id};
    final next = List<Attendance>.of(state.items);
    for (final item in incoming) {
      if (item.id.isNotEmpty && !ids.add(item.id)) continue;
      next.add(item);
    }
    return next;
  }

  static Attendance mapTeamItem(TeamAttendanceHistoryItem m) =>
      _toAttendance(m);

  static Attendance _toAttendance(TeamAttendanceHistoryItem m) {
    final date = _parseDate(m.date) ?? DateTime.now();
    final checkIn = (m.signIn ?? '').trim();
    final checkOut = (m.signOut ?? '').trim();
    final onLeave = m.isOnLeave == true;
    final status = onLeave ? 'On Leave' : (m.status ?? '').trim();
    return Attendance(
      id: '${m.id ?? '${m.employeeId ?? ''}_$date'}',
      employeeId: (m.employeeId ?? '').trim().isEmpty
          ? null
          : m.employeeId!.trim(),
      employeeName: (m.employeeName ?? '').trim().isEmpty
          ? '—'
          : m.employeeName!.trim(),
      department: (m.departmentName ?? '').trim(),
      date: date,
      checkIn: checkIn.isEmpty ? '-' : _normalizeTime(checkIn),
      checkOut: checkOut.isEmpty ? null : _normalizeTime(checkOut),
      signInStatus: (m.signInStatus ?? '').trim().isEmpty
          ? null
          : m.signInStatus!.trim(),
      signOutStatus: (m.signOutStatus ?? '').trim().isEmpty
          ? null
          : m.signOutStatus!.trim(),
      workingHours: (m.workingHours ?? '').trim().isEmpty
          ? null
          : _normalizeTime(m.workingHours!.trim()),
      expectedHours: (m.expectedHours ?? '').trim().isEmpty
          ? null
          : _normalizeTime(m.expectedHours!.trim()),
      lateMinutes: m.lateMinutes,
      isOnLeave: onLeave,
      status: status.isEmpty ? (m.signInStatus ?? '').trim() : status,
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
    final clean = raw.split('.').first.trim();
    final parts = clean.split(':');
    if (parts.length >= 2) {
      final hour = parts[0].padLeft(2, '0');
      final minute = parts[1].padLeft(2, '0');
      final second = parts.length >= 3 ? parts[2].padLeft(2, '0') : '00';
      return '$hour:$minute:$second';
    }
    return clean;
  }
}
