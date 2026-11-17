import 'package:equatable/equatable.dart';

class Attendance extends Equatable {
  const Attendance({
    required this.id,
    required this.employeeName,
    required this.department,
    required this.date,
    required this.checkIn,
    required this.status,
    this.checkOut,
    this.employeeId,
    this.signInStatus,
    this.signOutStatus,
    this.workingHours,
    this.expectedHours,
    this.lateMinutes,
    this.isOnLeave = false,
  });

  final String id;
  final String employeeName;
  final String department;
  final DateTime date;
  final String checkIn;
  final String? checkOut;
  final String status;
  final String? employeeId;
  final String? signInStatus;
  final String? signOutStatus;
  final String? workingHours;
  final String? expectedHours;
  final int? lateMinutes;
  final bool isOnLeave;

  bool get hasCheckedOut =>
      checkOut != null && checkOut!.trim().isNotEmpty && checkOut != '-';

  Attendance copyWith({
    String? id,
    String? employeeName,
    String? department,
    DateTime? date,
    String? checkIn,
    String? checkOut,
    String? status,
    String? employeeId,
    String? signInStatus,
    String? signOutStatus,
    String? workingHours,
    String? expectedHours,
    int? lateMinutes,
    bool? isOnLeave,
  }) {
    return Attendance(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      department: department ?? this.department,
      date: date ?? this.date,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      status: status ?? this.status,
      employeeId: employeeId ?? this.employeeId,
      signInStatus: signInStatus ?? this.signInStatus,
      signOutStatus: signOutStatus ?? this.signOutStatus,
      workingHours: workingHours ?? this.workingHours,
      expectedHours: expectedHours ?? this.expectedHours,
      lateMinutes: lateMinutes ?? this.lateMinutes,
      isOnLeave: isOnLeave ?? this.isOnLeave,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeName,
        department,
        date,
        checkIn,
        checkOut,
        status,
        employeeId,
        signInStatus,
        signOutStatus,
        workingHours,
        expectedHours,
        lateMinutes,
        isOnLeave,
      ];
}
