import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';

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
    DateTime? startDate,
    DateTime? endDate,
    String? errorMessage,
    bool clearError = false,
    bool clearStart = false,
    bool clearEnd = false,
  }) {
    return MyAttendanceState(
      status: status ?? this.status,
      items: items ?? this.items,
      startDate: clearStart ? null : (startDate ?? this.startDate),
      endDate: clearEnd ? null : (endDate ?? this.endDate),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, items, startDate, endDate, errorMessage];
}
