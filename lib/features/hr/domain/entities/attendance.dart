import 'package:equatable/equatable.dart';

class Attendance extends Equatable {
  const Attendance({
    required this.id,
    required this.employeeName,
    required this.date,
    required this.checkIn,
    required this.status,
    this.checkOut,
  });

  final String id;
  final String employeeName;
  final DateTime date;
  final String checkIn;
  final String? checkOut;
  final String status;

  Attendance copyWith({
    String? id,
    String? employeeName,
    DateTime? date,
    String? checkIn,
    String? checkOut,
    String? status,
  }) {
    return Attendance(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      date: date ?? this.date,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props =>
      [id, employeeName, date, checkIn, checkOut, status];
}
