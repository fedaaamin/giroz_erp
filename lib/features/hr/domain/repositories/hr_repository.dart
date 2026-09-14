import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/domain/entities/leave_request.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';

abstract class HrRepository {
  Future<List<Employee>> getEmployees();
  Future<Employee> addEmployee(Employee employee);
  Future<Employee> updateEmployee(Employee employee);

  Future<List<Attendance>> getAttendance();
  Future<Attendance> addAttendance(Attendance attendance);
  Future<Attendance> updateAttendance(Attendance attendance);

  Future<List<LeaveRequest>> getLeaveRequests();
  Future<LeaveRequest> addLeaveRequest(LeaveRequest request);
  Future<LeaveRequest> updateLeaveRequest(LeaveRequest request);

  Future<List<PayrollRecord>> getPayroll();
  Future<PayrollRecord> addPayroll(PayrollRecord record);
  Future<PayrollRecord> updatePayroll(PayrollRecord record);

  Future<List<PayrollPeriod>> getPayrollPeriods();
  Future<PayrollPeriod?> getPayrollPeriodById(String id);
  Future<PayrollPeriod> updatePayrollEmployeeLine({
    required String periodId,
    required PayrollEmployeeLine line,
  });
  Future<PayrollPeriod> confirmPayrollLines({
    required String periodId,
    required Set<String> lineIds,
  });
}
