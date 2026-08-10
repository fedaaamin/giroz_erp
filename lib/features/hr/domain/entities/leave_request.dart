import 'package:equatable/equatable.dart';

class LeaveRequest extends Equatable {
  const LeaveRequest({
    required this.id,
    required this.employeeName,
    required this.type,
    required this.fromDate,
    required this.toDate,
    required this.status,
    this.reason,
  });

  final String id;
  final String employeeName;
  final String type;
  final DateTime fromDate;
  final DateTime toDate;
  final String status;
  final String? reason;

  LeaveRequest copyWith({
    String? id,
    String? employeeName,
    String? type,
    DateTime? fromDate,
    DateTime? toDate,
    String? status,
    String? reason,
  }) {
    return LeaveRequest(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      type: type ?? this.type,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      status: status ?? this.status,
      reason: reason ?? this.reason,
    );
  }

  @override
  List<Object?> get props =>
      [id, employeeName, type, fromDate, toDate, status, reason];
}
