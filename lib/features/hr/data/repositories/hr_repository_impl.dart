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

  @override
  Future<List<PayrollPeriod>> getPayrollPeriods() =>
      _local.getPayrollPeriods();

  @override
  Future<PayrollPeriod?> getPayrollPeriodById(String id) =>
      _local.getPayrollPeriodById(id);

  @override
  Future<PayrollPeriod> updatePayrollEmployeeLine({
    required String periodId,
    required PayrollEmployeeLine line,
  }) =>
      _local.updatePayrollEmployeeLine(periodId: periodId, line: line);

  @override
  Future<PayrollPeriod> confirmPayrollLines({
    required String periodId,
    required Set<String> lineIds,
  }) =>
      _local.confirmPayrollLines(periodId: periodId, lineIds: lineIds);
}
