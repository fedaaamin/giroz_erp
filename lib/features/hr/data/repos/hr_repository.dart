import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_filter_lookups.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_tracking_model.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/data/models/employee_filter_lookups.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_overview.dart';
import 'package:giroz_erp/features/hr/data/models/payslip_models.dart';
import 'package:giroz_erp/features/hr/data/models/attendance.dart';
import 'package:giroz_erp/features/hr/data/models/employee.dart';
import 'package:giroz_erp/features/hr/data/models/payroll.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';

class HrRepository {
  HrRepository(this._client) {
    _seed();
  }

  final ApiClient _client;

  final List<Employee> _employees = [];
  final List<Attendance> _attendance = [];
  final List<PayrollRecord> _payroll = [];
  final List<PayrollPeriod> _payrollPeriods = [];

  void _seed() {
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

    _payrollPeriods.addAll([
      PayrollPeriod(
        id: 'pp-sep',
        name: '01-September_30-September_2026',
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 9, 30),
        totalGrossSalary: 140444.935,
        totalTaxes: 37732.568,
        totalBonuses: 1612,
        totalDeduction: -3,
        totalNetSalary: 102709.367,
        cycleType: 'Monthly',
        lines: const [
          PayrollEmployeeLine(
            id: 'pp-sep-1',
            employeeName: 'ahmed',
            grossSalary: 72000,
            taxes: 18800,
            bonus: 800,
            deduction: 0,
            insurance: 1200,
            benefit: 400,
            netSalary: 53200,
            totalLoans: 0,
          ),
          PayrollEmployeeLine(
            id: 'pp-sep-2',
            employeeName: 'khaled',
            grossSalary: 68444.935,
            taxes: 18932.568,
            bonus: 812,
            deduction: -3,
            insurance: 1100,
            benefit: 350,
            netSalary: 49509.367,
            totalLoans: 500,
          ),
        ],
      ),
      PayrollPeriod(
        id: 'pp-aug',
        name: '01-August_31-August_2026',
        startDate: DateTime(2026, 8, 1),
        endDate: DateTime(2026, 8, 31),
        totalGrossSalary: 132100.5,
        totalTaxes: 34100.2,
        totalBonuses: 900,
        totalDeduction: 120,
        totalNetSalary: 98780.3,
        cycleType: 'Monthly',
        lines: const [
          PayrollEmployeeLine(
            id: 'pp-aug-1',
            employeeName: 'ahmed',
            grossSalary: 70000,
            taxes: 18000,
            bonus: 500,
            deduction: 50,
            insurance: 1200,
            benefit: 400,
            netSalary: 50750,
            totalLoans: 0,
            paymentStatus: 'Paid',
            confirmed: true,
          ),
          PayrollEmployeeLine(
            id: 'pp-aug-2',
            employeeName: 'khaled',
            grossSalary: 62100.5,
            taxes: 16100.2,
            bonus: 400,
            deduction: 70,
            insurance: 1100,
            benefit: 350,
            netSalary: 48030.3,
            totalLoans: 500,
            paymentStatus: 'Paid',
            confirmed: true,
          ),
        ],
      ),
      PayrollPeriod(
        id: 'pp-jul',
        name: '01-July_31-July_2026',
        startDate: DateTime(2026, 7, 1),
        endDate: DateTime(2026, 7, 31),
        totalGrossSalary: 128500,
        totalTaxes: 32000,
        totalBonuses: 700,
        totalDeduction: 0,
        totalNetSalary: 97200,
        cycleType: 'Monthly',
        lines: const [
          PayrollEmployeeLine(
            id: 'pp-jul-1',
            employeeName: 'ahmed',
            grossSalary: 68000,
            taxes: 17000,
            bonus: 400,
            deduction: 0,
            insurance: 1200,
            benefit: 400,
            netSalary: 50800,
            totalLoans: 0,
            paymentStatus: 'Paid',
            confirmed: true,
          ),
        ],
      ),
      PayrollPeriod(
        id: 'pp-jun-w1',
        name: '01-June_07-June_2026',
        startDate: DateTime(2026, 6, 1),
        endDate: DateTime(2026, 6, 7),
        totalGrossSalary: 70909.41,
        totalTaxes: 10917.24,
        totalBonuses: 44,
        totalDeduction: -676,
        totalNetSalary: 59316.17,
        cycleType: 'Weekly',
        lines: const [
          PayrollEmployeeLine(
            id: 'pp-jun-1',
            employeeName: 'ahmed',
            grossSalary: 35500,
            taxes: 5500,
            bonus: 22,
            deduction: -300,
            insurance: 600,
            benefit: 200,
            netSalary: 29922,
            totalLoans: 0,
            paymentStatus: 'Paid',
            confirmed: true,
          ),
          PayrollEmployeeLine(
            id: 'pp-jun-2',
            employeeName: 'khaled',
            grossSalary: 35409.41,
            taxes: 5417.24,
            bonus: 22,
            deduction: -376,
            insurance: 550,
            benefit: 150,
            netSalary: 29394.17,
            totalLoans: 0,
            paymentStatus: 'Paid',
            confirmed: true,
          ),
        ],
      ),
    ]);
  }

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockLatency);

  Future<List<Employee>> getEmployees({
    int? departmentId,
    int? positionId,
    String? search,
  }) async {
    final trimmedSearch = search?.trim();
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileTeam,
      queryParameters: {
        'DepartmentId': ?departmentId,
        'PositionId': ?positionId,
        if (trimmedSearch != null && trimmedSearch.isNotEmpty)
          'Search': trimmedSearch,
      },
    );
    final body = res.data;
    if (body == null) return const [];

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw is! List) return const <Employee>[];
      return [
        for (final item in raw)
          if (item is Map)
            Employee.fromTeamJson(Map<String, dynamic>.from(item)),
      ];
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return List.unmodifiable(parsed.data ?? const <Employee>[]);
  }

  Future<EmployeeFilterLookups> getEmployeeFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileFiltersLookup,
    );
    return _requireData(
      res.data,
      EmployeeFilterLookups.fromJson,
      empty: const EmployeeFilterLookups(),
    );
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

  Future<List<PayrollPeriod>> getPayrollPeriods() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipsTeam,
      queryParameters: {
        'PageNumber': 1,
        'PageSize': 50,
      },
    );
    final page = _requireData(
      res.data,
      PagedPayrollPeriodsModel.fromJson,
      empty: const PagedPayrollPeriodsModel(),
    );
    return List.unmodifiable(page.items);
  }

  Future<PayrollPeriod?> getPayrollPeriodById(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipsTeamById(id),
    );
    final period = _requireData(
      res.data,
      PayrollPeriod.fromJson,
      empty: PayrollPeriod(
        id: '',
        name: '',
        startDate: DateTime(1970),
        endDate: DateTime(1970),
        totalGrossSalary: 0,
        totalTaxes: 0,
        totalBonuses: 0,
        totalDeduction: 0,
        totalNetSalary: 0,
      ),
    );
    if (period.id.isEmpty) return null;
    return period;
  }

  Future<PayrollPeriod> updatePayrollEmployeeLine({
    required String periodId,
    required PayrollEmployeeLine line,
  }) async {
    await _delay();
    final pi = _payrollPeriods.indexWhere((e) => e.id == periodId);
    if (pi == -1) throw StateError('Payroll period not found');
    final period = _payrollPeriods[pi];
    final lines = period.lines
        .map((e) => e.id == line.id ? line : e)
        .toList(growable: false);
    final updated = _recalcPeriod(period.copyWith(lines: lines));
    _payrollPeriods[pi] = updated;
    return updated;
  }

  Future<PayrollPeriod> confirmPayrollLines({
    required String periodId,
    required Set<String> lineIds,
  }) async {
    await _delay();
    final pi = _payrollPeriods.indexWhere((e) => e.id == periodId);
    if (pi == -1) throw StateError('Payroll period not found');
    final period = _payrollPeriods[pi];
    final lines = period.lines
        .map(
          (e) => lineIds.contains(e.id)
              ? e.copyWith(confirmed: true, paymentStatus: 'Confirmed')
              : e,
        )
        .toList(growable: false);
    final updated = period.copyWith(lines: lines);
    _payrollPeriods[pi] = updated;
    return updated;
  }

  PayrollPeriod _recalcPeriod(PayrollPeriod period) {
    double gross = 0, taxes = 0, bonus = 0, ded = 0, net = 0;
    for (final l in period.lines) {
      gross += l.grossSalary;
      taxes += l.taxes;
      bonus += l.bonus;
      ded += l.deduction;
      net += l.netSalary;
    }
    return period.copyWith(
      totalGrossSalary: gross,
      totalTaxes: taxes,
      totalBonuses: bonus,
      totalDeduction: ded,
      totalNetSalary: net,
    );
  }

  Future<DashboardSummaryModel> getProfileDashboard() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileDashboard,
    );
    return _requireData(
      res.data,
      DashboardSummaryModel.fromJson,
      empty: const DashboardSummaryModel(),
    );
  }

  Future<AttendanceTodayModel?> getAttendanceToday() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceToday,
    );
    final body = res.data;
    if (body == null) return null;
    final parsed = ApiResponse.fromJson(body, (raw) {
      if (raw == null) return null;
      return AttendanceTodayModel.fromJson(
        Map<String, dynamic>.from(raw as Map),
      );
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data;
  }

  Future<HrDashboardFilterLookups> getDashboardFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.hrDashboardFiltersLookup,
    );
    return _requireData(
      res.data,
      HrDashboardFilterLookups.fromJson,
      empty: const HrDashboardFilterLookups(),
    );
  }

  Future<HrDashboardOverview> getDashboard({
    String? dateRangeType,
    DateTime? from,
    DateTime? to,
    int? payrollId,
    int? departmentId,
    String? employeeId,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.hrDashboard,
      queryParameters: {
        if (dateRangeType != null && dateRangeType.trim().isNotEmpty)
          'DateRangeType': dateRangeType.trim(),
        if (from != null) 'From': _formatDate(from),
        if (to != null) 'To': _formatDate(to),
        'PayrollId': ?payrollId,
        'DepartmentId': ?departmentId,
        if (employeeId != null && employeeId.trim().isNotEmpty)
          'EmployeeId': employeeId.trim(),
      },
    );
    return _requireData(
      res.data,
      HrDashboardOverview.fromJson,
      empty: const HrDashboardOverview(),
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<AttendanceTrackingModel> getAttendanceTracking({
    int? payrollId,
    int? departmentId,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceTracking,
      queryParameters: {
        'PayrollId': ?payrollId,
        'DepartmentId': ?departmentId,
      },
    );
    return _requireData(
      res.data,
      AttendanceTrackingModel.fromJson,
      empty: const AttendanceTrackingModel(),
    );
  }

  Future<AttendanceSummaryModel> getAttendanceSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceSummary,
      queryParameters: {
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      },
    );
    return _requireData(
      res.data,
      AttendanceSummaryModel.fromJson,
      empty: const AttendanceSummaryModel(),
    );
  }

  Future<PagedAttendanceHistory> getAttendanceHistory({
    DateTime? startDate,
    DateTime? endDate,
    int pageNumber = 1,
    int pageSize = 100,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceHistory,
      queryParameters: {
        if (startDate != null) 'StartDate': startDate.toIso8601String(),
        if (endDate != null) 'EndDate': endDate.toIso8601String(),
        'PageNumber': pageNumber,
        'PageSize': pageSize,
      },
    );
    return _requireData(
      res.data,
      PagedAttendanceHistory.fromJson,
      empty: const PagedAttendanceHistory(),
    );
  }

  Future<AttendanceFilterLookups> getAttendanceFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceFiltersLookup,
    );
    return _requireData(
      res.data,
      AttendanceFilterLookups.fromJson,
      empty: const AttendanceFilterLookups(),
    );
  }

  Future<PagedTeamAttendanceHistory> getTeamAttendanceHistory({
    DateTime? startDate,
    DateTime? endDate,
    String? employeeId,
    int? departmentId,
    String? status,
    int pageNumber = 1,
    int pageSize = 100,
  }) async {
    String? ymd(DateTime? d) {
      if (d == null) return null;
      final y = d.year.toString().padLeft(4, '0');
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '$y-$m-$day';
    }

    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceTeamHistory,
      queryParameters: {
        if (startDate != null) 'startDate': ymd(startDate),
        if (endDate != null) 'endDate': ymd(endDate),
        if (employeeId != null && employeeId.trim().isNotEmpty)
          'employeeId': employeeId.trim(),
        'departmentId': ?departmentId,
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
    );
    return _requireData(
      res.data,
      PagedTeamAttendanceHistory.fromJson,
      empty: const PagedTeamAttendanceHistory(),
    );
  }

  Future<GeofenceStatusModel> validateLocation({
    required double latitude,
    required double longitude,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceValidateLocation,
      queryParameters: {'latitude': latitude, 'longitude': longitude},
    );
    return _requireData(
      res.data,
      GeofenceStatusModel.fromJson,
      empty: const GeofenceStatusModel(isWithinGeofence: false),
    );
  }

  Future<AttendanceTodayModel> checkIn({
    required double latitude,
    required double longitude,
    String? deviceId,
    String? notes,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.attendanceCheckIn,
      data: {
        'Latitude': latitude,
        'Longitude': longitude,
        'DeviceTimestamp': DateTime.now().toUtc().toIso8601String(),
        'DeviceId': ?deviceId,
        'Notes': ?notes,
      },
    );
    return _requireData(
      res.data,
      AttendanceTodayModel.fromJson,
      empty: const AttendanceTodayModel(),
    );
  }

  Future<AttendanceTodayModel> checkOut({
    required double latitude,
    required double longitude,
    String? deviceId,
    String? notes,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.attendanceCheckOut,
      data: {
        'Latitude': latitude,
        'Longitude': longitude,
        'DeviceTimestamp': DateTime.now().toUtc().toIso8601String(),
        'DeviceId': ?deviceId,
        'Notes': ?notes,
      },
    );
    return _requireData(
      res.data,
      AttendanceTodayModel.fromJson,
      empty: const AttendanceTodayModel(),
    );
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final res = await _client.get<Map<String, dynamic>>(ApiConfig.profile);
    final body = res.data;
    if (body == null) return null;
    final parsed = ApiResponse.fromJson(
      body,
      (raw) => Map<String, dynamic>.from(raw as Map),
    );
    return parsed.data;
  }

  Future<UserProfile> getTeamEmployeeProfile(String employeeId) async {
    final id = employeeId.trim();
    if (id.isEmpty) {
      throw const ApiException(message: 'Employee id is required');
    }
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileTeamById(id),
    );
    return _requireData(
      res.data,
      UserProfile.fromJson,
      empty: UserProfile.fromJson(const {}),
    );
  }

  Future<PagedPayslipsModel> getPayslips({
    int? year,
    int? month,
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslips,
      queryParameters: {
        'Year': ?year,
        'Month': ?month,
        'PageNumber': pageNumber,
        'PageSize': pageSize,
      },
    );
    return _requireData(
      res.data,
      PagedPayslipsModel.fromJson,
      empty: const PagedPayslipsModel(),
    );
  }

  Future<PayslipDetailModel> getPayslipById(int id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipById(id),
    );
    return _requireData(
      res.data,
      PayslipDetailModel.fromJson,
      empty: const PayslipDetailModel(id: 0),
    );
  }

  Future<YearlyPayslipSummaryModel> getPayslipsYearlySummary({
    int? year,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipsYearlySummary,
      queryParameters: year == null ? null : {'year': year},
    );
    return _requireData(
      res.data,
      YearlyPayslipSummaryModel.fromJson,
      empty: const YearlyPayslipSummaryModel(),
    );
  }

  T _requireData<T>(
    Map<String, dynamic>? body,
    T Function(Map<String, dynamic> json) parse, {
    required T empty,
  }) {
    if (body == null) return empty;

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw == null) return null;
      if (raw is! Map) return null;
      return parse(Map<String, dynamic>.from(raw));
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data ?? empty;
  }

}
