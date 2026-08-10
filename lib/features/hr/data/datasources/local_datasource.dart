import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/domain/entities/leave_request.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';

class HrLocalDataSource {
  HrLocalDataSource() {
    _seed();
  }

  final List<Employee> _employees = [];
  final List<Attendance> _attendance = [];
  final List<LeaveRequest> _leaveRequests = [];
  final List<PayrollRecord> _payroll = [];

  void _seed() {
    final now = DateTime.now();
    _employees.addAll([
      Employee(
        id: 'e1',
        name: 'Sara Al Hassani',
        department: 'Finance',
        position: 'Accountant',
        email: 'sara@giroz.com',
        status: 'Active',
        hireDate: DateTime(2022, 3, 14),
      ),
      Employee(
        id: 'e2',
        name: 'Omar Khaled',
        department: 'Sales',
        position: 'Account Manager',
        email: 'omar@giroz.com',
        status: 'Active',
        hireDate: DateTime(2021, 7, 1),
      ),
      Employee(
        id: 'e3',
        name: 'Lina Farouk',
        department: 'HR',
        position: 'HR Specialist',
        email: 'lina@giroz.com',
        status: 'On Leave',
        hireDate: DateTime(2023, 1, 9),
      ),
      Employee(
        id: 'e4',
        name: 'Yousef Nabil',
        department: 'IT',
        position: 'Developer',
        email: 'yousef@giroz.com',
        status: 'Active',
        hireDate: DateTime(2020, 11, 20),
      ),
    ]);

    _attendance.addAll([
      Attendance(
        id: 'a1',
        employeeName: 'Sara Al Hassani',
        date: now,
        checkIn: '08:55',
        checkOut: '17:05',
        status: 'Present',
      ),
      Attendance(
        id: 'a2',
        employeeName: 'Omar Khaled',
        date: now,
        checkIn: '09:20',
        status: 'Late',
      ),
      Attendance(
        id: 'a3',
        employeeName: 'Lina Farouk',
        date: now,
        checkIn: '-',
        status: 'Absent',
      ),
    ]);

    _leaveRequests.addAll([
      LeaveRequest(
        id: 'l1',
        employeeName: 'Lina Farouk',
        type: 'Annual',
        fromDate: now.subtract(const Duration(days: 2)),
        toDate: now.add(const Duration(days: 3)),
        status: 'Approved',
        reason: 'Family travel',
      ),
      LeaveRequest(
        id: 'l2',
        employeeName: 'Omar Khaled',
        type: 'Sick',
        fromDate: now.add(const Duration(days: 1)),
        toDate: now.add(const Duration(days: 2)),
        status: 'Pending',
        reason: 'Medical appointment',
      ),
      LeaveRequest(
        id: 'l3',
        employeeName: 'Yousef Nabil',
        type: 'Unpaid',
        fromDate: now.add(const Duration(days: 10)),
        toDate: now.add(const Duration(days: 12)),
        status: 'Rejected',
      ),
    ]);

    _payroll.addAll([
      const PayrollRecord(
        id: 'p1',
        employeeName: 'Sara Al Hassani',
        period: '2026-07',
        grossPay: 8200,
        netPay: 7100,
        status: 'Paid',
      ),
      const PayrollRecord(
        id: 'p2',
        employeeName: 'Omar Khaled',
        period: '2026-07',
        grossPay: 9500,
        netPay: 8200,
        status: 'Paid',
      ),
      const PayrollRecord(
        id: 'p3',
        employeeName: 'Yousef Nabil',
        period: '2026-07',
        grossPay: 11000,
        netPay: 9400,
        status: 'Pending',
      ),
    ]);
  }

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockLatency);

  Future<List<Employee>> getEmployees() async {
    await _delay();
    return List.unmodifiable(_employees);
  }

  Future<Employee> addEmployee(Employee employee) async {
    await _delay();
    _employees.insert(0, employee);
    return employee;
  }

  Future<Employee> updateEmployee(Employee employee) async {
    await _delay();
    final index = _employees.indexWhere((e) => e.id == employee.id);
    if (index == -1) throw StateError('Employee not found');
    _employees[index] = employee;
    return employee;
  }

  Future<List<Attendance>> getAttendance() async {
    await _delay();
    return List.unmodifiable(_attendance);
  }

  Future<Attendance> addAttendance(Attendance attendance) async {
    await _delay();
    _attendance.insert(0, attendance);
    return attendance;
  }

  Future<Attendance> updateAttendance(Attendance attendance) async {
    await _delay();
    final index = _attendance.indexWhere((e) => e.id == attendance.id);
    if (index == -1) throw StateError('Attendance not found');
    _attendance[index] = attendance;
    return attendance;
  }

  Future<List<LeaveRequest>> getLeaveRequests() async {
    await _delay();
    return List.unmodifiable(_leaveRequests);
  }

  Future<LeaveRequest> addLeaveRequest(LeaveRequest request) async {
    await _delay();
    _leaveRequests.insert(0, request);
    return request;
  }

  Future<LeaveRequest> updateLeaveRequest(LeaveRequest request) async {
    await _delay();
    final index = _leaveRequests.indexWhere((e) => e.id == request.id);
    if (index == -1) throw StateError('Leave request not found');
    _leaveRequests[index] = request;
    return request;
  }

  Future<List<PayrollRecord>> getPayroll() async {
    await _delay();
    return List.unmodifiable(_payroll);
  }

  Future<PayrollRecord> addPayroll(PayrollRecord record) async {
    await _delay();
    _payroll.insert(0, record);
    return record;
  }

  Future<PayrollRecord> updatePayroll(PayrollRecord record) async {
    await _delay();
    final index = _payroll.indexWhere((e) => e.id == record.id);
    if (index == -1) throw StateError('Payroll record not found');
    _payroll[index] = record;
    return record;
  }
}
