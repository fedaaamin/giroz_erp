import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/domain/entities/leave_request.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/domain/repositories/hr_repository.dart';

class GetEmployees {
  const GetEmployees(this._repository);
  final HrRepository _repository;
  Future<List<Employee>> call() => _repository.getEmployees();
}

class AddEmployee {
  const AddEmployee(this._repository);
  final HrRepository _repository;
  Future<Employee> call(Employee employee) =>
      _repository.addEmployee(employee);
}

class UpdateEmployee {
  const UpdateEmployee(this._repository);
  final HrRepository _repository;
  Future<Employee> call(Employee employee) =>
      _repository.updateEmployee(employee);
}

class GetAttendance {
  const GetAttendance(this._repository);
  final HrRepository _repository;
  Future<List<Attendance>> call() => _repository.getAttendance();
}

class AddAttendance {
  const AddAttendance(this._repository);
  final HrRepository _repository;
  Future<Attendance> call(Attendance attendance) =>
      _repository.addAttendance(attendance);
}

class UpdateAttendance {
  const UpdateAttendance(this._repository);
  final HrRepository _repository;
  Future<Attendance> call(Attendance attendance) =>
      _repository.updateAttendance(attendance);
}

class GetLeaveRequests {
  const GetLeaveRequests(this._repository);
  final HrRepository _repository;
  Future<List<LeaveRequest>> call() => _repository.getLeaveRequests();
}

class AddLeaveRequest {
  const AddLeaveRequest(this._repository);
  final HrRepository _repository;
  Future<LeaveRequest> call(LeaveRequest request) =>
      _repository.addLeaveRequest(request);
}

class UpdateLeaveRequest {
  const UpdateLeaveRequest(this._repository);
  final HrRepository _repository;
  Future<LeaveRequest> call(LeaveRequest request) =>
      _repository.updateLeaveRequest(request);
}

class GetPayroll {
  const GetPayroll(this._repository);
  final HrRepository _repository;
  Future<List<PayrollRecord>> call() => _repository.getPayroll();
}

class AddPayroll {
  const AddPayroll(this._repository);
  final HrRepository _repository;
  Future<PayrollRecord> call(PayrollRecord record) =>
      _repository.addPayroll(record);
}

class UpdatePayroll {
  const UpdatePayroll(this._repository);
  final HrRepository _repository;
  Future<PayrollRecord> call(PayrollRecord record) =>
      _repository.updatePayroll(record);
}

class GetPayrollPeriods {
  const GetPayrollPeriods(this._repository);
  final HrRepository _repository;
  Future<List<PayrollPeriod>> call() => _repository.getPayrollPeriods();
}

class GetPayrollPeriodById {
  const GetPayrollPeriodById(this._repository);
  final HrRepository _repository;
  Future<PayrollPeriod?> call(String id) =>
      _repository.getPayrollPeriodById(id);
}

class UpdatePayrollEmployeeLine {
  const UpdatePayrollEmployeeLine(this._repository);
  final HrRepository _repository;
  Future<PayrollPeriod> call({
    required String periodId,
    required PayrollEmployeeLine line,
  }) =>
      _repository.updatePayrollEmployeeLine(periodId: periodId, line: line);
}

class ConfirmPayrollLines {
  const ConfirmPayrollLines(this._repository);
  final HrRepository _repository;
  Future<PayrollPeriod> call({
    required String periodId,
    required Set<String> lineIds,
  }) =>
      _repository.confirmPayrollLines(periodId: periodId, lineIds: lineIds);
}
