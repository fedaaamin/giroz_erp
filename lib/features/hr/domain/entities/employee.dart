import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  const Employee({
    required this.id,
    required this.name,
    required this.department,
    required this.position,
    required this.email,
    required this.status,
    required this.hireDate,
  });

  final String id;
  final String name;
  final String department;
  final String position;
  final String email;
  final String status;
  final DateTime hireDate;

  Employee copyWith({
    String? id,
    String? name,
    String? department,
    String? position,
    String? email,
    String? status,
    DateTime? hireDate,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      position: position ?? this.position,
      email: email ?? this.email,
      status: status ?? this.status,
      hireDate: hireDate ?? this.hireDate,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, department, position, email, status, hireDate];
}
