import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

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
    this.avatarUrl,
    this.managerName,
    this.isDirectReport,
    this.contractExpiryDate,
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
  final String? avatarUrl;
  final String? managerName;
  final bool? isDirectReport;
  final DateTime? contractExpiryDate;

  factory Employee.fromTeamJson(Map<String, dynamic> json) {
    final department = _firstText(json, const [
      'Department',
      'DepartmentName',
      'department',
      'departmentName',
    ]);
    final jobTitle = _firstText(json, const ['JobTitle', 'jobTitle']);
    final position = jobTitle.isNotEmpty
        ? jobTitle
        : _firstText(json, const ['Position', 'position']);
    final status = _firstText(json, const [
      'TodayAttendanceStatus',
      'todayAttendanceStatus',
      'Status',
      'status',
    ]);
    final statusLower = status.toLowerCase();
    final terminated = statusLower.contains('terminat') ||
        statusLower == 'inactive';

    return Employee(
      id: _firstText(json, const [
        'EmployeeId',
        'employeeId',
        'Id',
        'id',
      ]),
      name: _firstText(json, const ['Name', 'name']),
      department: department,
      departmentLabel: department,
      position: position.isEmpty ? '—' : position,
      email: _firstText(json, const ['Email', 'email']),
      phone: () {
        final p = _firstText(json, const ['PhoneNumber', 'phoneNumber', 'Phone']);
        return p.isEmpty ? null : p;
      }(),
      status: status.isEmpty ? '—' : status,
      hireDate: jsonDate(jsonAt(json, 'HireDate')) ??
          jsonDate(jsonAt(json, 'hireDate')) ??
          DateTime.now(),
      terminated: terminated,
      avatarUrl: () {
        final a = _firstText(json, const ['AvatarUrl', 'avatarUrl', 'ProfilePictureUrl']);
        return a.isEmpty ? null : a;
      }(),
      managerName: () {
        final m = _firstText(json, const ['ManagerName', 'managerName']);
        return m.isEmpty ? null : m;
      }(),
      isDirectReport: _asBool(
        jsonAt(json, 'IsDirectReport') ?? jsonAt(json, 'isDirectReport'),
      ),
      contractExpiryDate: jsonDate(jsonAt(json, 'ContractExpiryDate')) ??
          jsonDate(jsonAt(json, 'contractExpiryDate')),
    );
  }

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
    String? avatarUrl,
    String? managerName,
    bool? isDirectReport,
    DateTime? contractExpiryDate,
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
      avatarUrl: avatarUrl ?? this.avatarUrl,
      managerName: managerName ?? this.managerName,
      isDirectReport: isDirectReport ?? this.isDirectReport,
      contractExpiryDate: contractExpiryDate ?? this.contractExpiryDate,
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
        avatarUrl,
        managerName,
        isDirectReport,
        contractExpiryDate,
      ];
}

String _firstText(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = jsonText(jsonAt(json, key));
    if (value.isNotEmpty) return value;
  }
  return '';
}

bool? _asBool(Object? raw) {
  if (raw == null) return null;
  if (raw is bool) return raw;
  final s = raw.toString().trim().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return null;
}
