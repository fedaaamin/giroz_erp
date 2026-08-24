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
        id: 'NX-8902',
        name: 'Alex Thompson',
        department: 'Engineering',
        departmentLabel: 'Engineering Dept.',
        position: 'Senior Cloud Architect',
        email: 'alex.thompson@giroz.com',
        phone: '+1 (555) 010-8902',
        status: 'Active',
        hireDate: DateTime(2021, 3, 14),
        leaveTaken: 12,
        leaveBalance: 18,
      ),
      Employee(
        id: 'NX-4456',
        name: 'David Kim',
        department: 'Engineering',
        departmentLabel: 'Engineering Dept.',
        position: 'Systems Engineer',
        email: 'david.kim@giroz.com',
        phone: '+1 (555) 010-4456',
        status: 'Active',
        hireDate: DateTime(2022, 6, 1),
        leaveTaken: 12,
        leaveBalance: 18,
      ),
      Employee(
        id: 'NX-7721',
        name: 'Sarah Jenkins',
        department: 'Sales',
        departmentLabel: 'Sales & Growth',
        position: 'Lead Sales Executive',
        email: 'sarah.jenkins@giroz.com',
        phone: '+1 (555) 010-7721',
        status: 'On Leave',
        hireDate: DateTime(2020, 9, 12),
        leaveTaken: 12,
        leaveBalance: 18,
      ),
      Employee(
        id: 'NX-3345',
        name: 'Michael Chen',
        department: 'Operations',
        departmentLabel: 'Global Operations',
        position: 'Operations Manager',
        email: 'michael.chen@giroz.com',
        phone: '+1 (555) 010-3345',
        status: 'Active',
        hireDate: DateTime(2019, 11, 20),
        contractType: 'Full-time',
        leaveTaken: 12,
        leaveBalance: 18,
      ),
      Employee(
        id: 'NX-1102',
        name: 'Elena Rodriguez',
        department: 'HR',
        departmentLabel: 'People & Culture',
        position: 'HR Business Partner',
        email: 'elena.rodriguez@giroz.com',
        phone: '+1 (555) 010-1102',
        status: 'Active',
        hireDate: DateTime(2023, 1, 9),
        leaveTaken: 12,
        leaveBalance: 18,
      ),
    ]);

    _attendance.addAll([
      // Khaled — Aug 2026
      Attendance(
        id: 'a1',
        employeeName: 'Khaled',
        department: 'Administration',
        date: DateTime(2026, 8, 24),
        checkIn: '09:05:00',
        checkOut: '17:10:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a1b',
        employeeName: 'Khaled',
        department: 'Administration',
        date: DateTime(2026, 8, 21),
        checkIn: '08:55:00',
        checkOut: '17:00:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a1c',
        employeeName: 'Khaled',
        department: 'Administration',
        date: DateTime(2026, 8, 18),
        checkIn: '09:20:00',
        checkOut: '16:45:00',
        status: 'Late',
      ),
      Attendance(
        id: 'a1d',
        employeeName: 'Khaled',
        department: 'Administration',
        date: DateTime(2026, 8, 12),
        checkIn: '08:50:00',
        checkOut: '17:05:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a1e',
        employeeName: 'Khaled',
        department: 'Administration',
        date: DateTime(2026, 8, 5),
        checkIn: '09:00:00',
        checkOut: '17:00:00',
        status: 'Present',
      ),
      // Admin — Aug 2026
      Attendance(
        id: 'a2',
        employeeName: 'Admin',
        department: 'Administration',
        date: DateTime(2026, 8, 24),
        checkIn: '14:08:01',
        status: 'Present',
      ),
      Attendance(
        id: 'a2b',
        employeeName: 'Admin',
        department: 'Administration',
        date: DateTime(2026, 8, 20),
        checkIn: '09:10:00',
        checkOut: '17:30:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a2c',
        employeeName: 'Admin',
        department: 'Administration',
        date: DateTime(2026, 8, 15),
        checkIn: '16:48:50',
        checkOut: '16:52:22',
        status: 'Late',
      ),
      Attendance(
        id: 'a2d',
        employeeName: 'Admin',
        department: 'Administration',
        date: DateTime(2026, 8, 8),
        checkIn: '08:45:00',
        checkOut: '17:15:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a2e',
        employeeName: 'Admin',
        department: 'Administration',
        date: DateTime(2026, 8, 3),
        checkIn: '09:00:00',
        checkOut: '17:00:00',
        status: 'Present',
      ),
      // Sarah — Aug 2026
      Attendance(
        id: 'a4',
        employeeName: 'Sarah Jenkins',
        department: 'HR & Recruitment',
        date: DateTime(2026, 8, 23),
        checkIn: '08:30:00',
        checkOut: '17:15:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a4b',
        employeeName: 'Sarah Jenkins',
        department: 'HR & Recruitment',
        date: DateTime(2026, 8, 19),
        checkIn: '08:35:00',
        checkOut: '17:10:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a4c',
        employeeName: 'Sarah Jenkins',
        department: 'HR & Recruitment',
        date: DateTime(2026, 8, 14),
        checkIn: '08:28:00',
        checkOut: '17:05:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a4d',
        employeeName: 'Sarah Jenkins',
        department: 'HR & Recruitment',
        date: DateTime(2026, 8, 7),
        checkIn: '09:15:00',
        checkOut: '17:20:00',
        status: 'Late',
      ),
      // Michael — Aug 2026
      Attendance(
        id: 'a5',
        employeeName: 'Michael Chen',
        department: 'Engineering',
        date: DateTime(2026, 8, 24),
        checkIn: '09:00:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a5b',
        employeeName: 'Michael Chen',
        department: 'Engineering',
        date: DateTime(2026, 8, 22),
        checkIn: '08:50:00',
        checkOut: '18:00:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a5c',
        employeeName: 'Michael Chen',
        department: 'Engineering',
        date: DateTime(2026, 8, 17),
        checkIn: '09:05:00',
        checkOut: '17:45:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a5d',
        employeeName: 'Michael Chen',
        department: 'Engineering',
        date: DateTime(2026, 8, 11),
        checkIn: '08:55:00',
        checkOut: '17:30:00',
        status: 'Present',
      ),
      Attendance(
        id: 'a5e',
        employeeName: 'Michael Chen',
        department: 'Engineering',
        date: DateTime(2026, 8, 4),
        checkIn: '10:00:00',
        checkOut: '17:00:00',
        status: 'Late',
      ),
    ]);

    _leaveRequests.addAll([
      LeaveRequest(
        id: 'l1',
        employeeName: 'Sarah Jenkins',
        type: 'Annual',
        fromDate: now.subtract(const Duration(days: 2)),
        toDate: now.add(const Duration(days: 3)),
        status: 'Approved',
        reason: 'Family travel',
      ),
      LeaveRequest(
        id: 'l2',
        employeeName: 'David Kim',
        type: 'Sick',
        fromDate: now.add(const Duration(days: 1)),
        toDate: now.add(const Duration(days: 2)),
        status: 'Pending',
        reason: 'Medical appointment',
      ),
      LeaveRequest(
        id: 'l3',
        employeeName: 'Michael Chen',
        type: 'Unpaid',
        fromDate: now.add(const Duration(days: 10)),
        toDate: now.add(const Duration(days: 12)),
        status: 'Rejected',
      ),
    ]);

    _payroll.addAll([
      const PayrollRecord(
        id: 'p1',
        employeeName: 'Alex Thompson',
        period: '2026-07',
        grossPay: 8200,
        netPay: 7100,
        status: 'Paid',
      ),
      const PayrollRecord(
        id: 'p2',
        employeeName: 'Sarah Jenkins',
        period: '2026-07',
        grossPay: 9500,
        netPay: 8200,
        status: 'Paid',
      ),
      const PayrollRecord(
        id: 'p3',
        employeeName: 'Michael Chen',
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
