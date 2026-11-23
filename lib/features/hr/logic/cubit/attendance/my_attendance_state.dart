import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';

enum MyAttendanceStatus { initial, loading, ready, failure }

class MyAttendanceState extends Equatable {
  const MyAttendanceState({
    this.status = MyAttendanceStatus.initial,
    this.items = const [],
    this.startDate,
    this.endDate,
    this.errorMessage,
  });

  final MyAttendanceStatus status;
  final List<Attendance> items;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? errorMessage;

  bool get isLoading => status == MyAttendanceStatus.loading;
  bool get hasError => status == MyAttendanceStatus.failure;
  bool get filtersActive => startDate != null || endDate != null;

  MyAttendanceState copyWith({
    MyAttendanceStatus? status,
    List<Attendance>? items,
    Optional<DateTime>? startDate,
    Optional<DateTime>? endDate,
    Optional<String>? errorMessage,
  }) {
    return MyAttendanceState(
      status: status ?? this.status,
      items: items ?? this.items,
      startDate: startDate != null ? startDate.value : this.startDate,
      endDate: endDate != null ? endDate.value : this.endDate,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, startDate, endDate, errorMessage];
}
