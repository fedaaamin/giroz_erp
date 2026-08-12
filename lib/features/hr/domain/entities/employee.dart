import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  const Employee({
    required this.id,
    required this.name,
    required this.department,
    required this.departmentLabel,
    required this.position,
    required this.email,
    required this.status,
    required this.hireDate,
    this.phone,
    this.contractType = 'Full-time',
    this.terminated = false,
    this.leaveTaken = 0,
    this.leaveBalance = 18,
  });

  final String id;
  final String name;
  final String department;
  final String departmentLabel;
  final String position;
  final String email;
  final String? phone;
  final String status;
  final DateTime hireDate;
  final String contractType;
  final bool terminated;
  final int leaveTaken;
  final int leaveBalance;

  Employee copyWith({
    String? id,
    String? name,
    String? department,
    String? departmentLabel,
    String? position,
    String? email,
    String? phone,
    String? status,
    DateTime? hireDate,
    String? contractType,
    bool? terminated,
    int? leaveTaken,
    int? leaveBalance,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      departmentLabel: departmentLabel ?? this.departmentLabel,
      position: position ?? this.position,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      hireDate: hireDate ?? this.hireDate,
      contractType: contractType ?? this.contractType,
      terminated: terminated ?? this.terminated,
      leaveTaken: leaveTaken ?? this.leaveTaken,
      leaveBalance: leaveBalance ?? this.leaveBalance,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        department,
        departmentLabel,
        position,
        email,
        phone,
        status,
        hireDate,
        contractType,
        terminated,
        leaveTaken,
        leaveBalance,
      ];
}
