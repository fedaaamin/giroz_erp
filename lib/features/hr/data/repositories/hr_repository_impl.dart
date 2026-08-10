import 'package:giroz_erp/features/hr/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/domain/entities/leave_request.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/domain/repositories/hr_repository.dart';

class HrRepositoryImpl implements HrRepository {
  HrRepositoryImpl(this._local);

  final HrLocalDataSource _local;

  @override
  Future<List<Employee>> getEmployees() => _local.getEmployees();

  @override
  Future<Employee> addEmployee(Employee employee) =>
      _local.addEmployee(employee);

  @override
  Future<Employee> updateEmployee(Employee employee) =>
      _local.updateEmployee(employee);

  @override
  Future<List<Attendance>> getAttendance() => _local.getAttendance();

  @override
  Future<Attendance> addAttendance(Attendance attendance) =>
      _local.addAttendance(attendance);

  @override
  Future<Attendance> updateAttendance(Attendance attendance) =>
      _local.updateAttendance(attendance);

  @override
  Future<List<LeaveRequest>> getLeaveRequests() => _local.getLeaveRequests();

  @override
  Future<LeaveRequest> addLeaveRequest(LeaveRequest request) =>
      _local.addLeaveRequest(request);

  @override
  Future<LeaveRequest> updateLeaveRequest(LeaveRequest request) =>
      _local.updateLeaveRequest(request);

  @override
  Future<List<PayrollRecord>> getPayroll() => _local.getPayroll();

  @override
  Future<PayrollRecord> addPayroll(PayrollRecord record) =>
      _local.addPayroll(record);

  @override
  Future<PayrollRecord> updatePayroll(PayrollRecord record) =>
      _local.updatePayroll(record);
}
