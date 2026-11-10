import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_body.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheets.dart';

export 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_favorite_card.dart';
export 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheets.dart'
    show showHrSearchFilterModal;

class HrDashboardPage extends StatelessWidget {
  const HrDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HrDashboardCubit>()..load(),
      child: const _HrDashboardView(),
    );
  }
}

class _HrDashboardView extends StatefulWidget {
  const _HrDashboardView();

  @override
  State<_HrDashboardView> createState() => _HrDashboardViewState();
}

class _HrDashboardViewState extends State<_HrDashboardView> {
  bool _showPieDistribution = false;
  String _selectedEmployee = '';

  String? _payrollDateRangeTypeId;
  DateTime? _payrollFrom;
  DateTime? _payrollTo;

  String? _payslipDateRangeTypeId;
  DateTime? _payslipFrom;
  DateTime? _payslipTo;
  String? _employeeId;

  int? _attendancePayrollId;
  int? _attendanceDepartmentId;

  HrDashboardCubit get _cubit => context.read<HrDashboardCubit>();

  Future<void> _reloadAll() {
    return _cubit.load(
      dateRangeType: _payrollDateRangeTypeId,
      from: _payrollFrom,
      to: _payrollTo,
      payrollId: _attendancePayrollId,
      departmentId: _attendanceDepartmentId,
      employeeId: _employeeId,
    );
  }

  Future<void> _openDateRangeFilter() async {
    final result = await showModalBottomSheet<HrDateRangeFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => HrDateRangeFilterSheet(
        initialDateRangeTypeId: _payrollDateRangeTypeId,
        initialFromDate: _payrollFrom,
        initialToDate: _payrollTo,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _payrollDateRangeTypeId = result.id;
      _payrollFrom = result.fromDate;
      _payrollTo = result.toDate;
    });
    await _cubit.loadDepartmentPayrolls(
      dateRangeType: _payrollDateRangeTypeId,
      from: _payrollFrom,
      to: _payrollTo,
    );
  }

  Future<void> _openAttendanceFilter() async {
    final result = await showModalBottomSheet<HrAttendanceFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => HrAttendanceFilterSheet(
        initialPayrollId: _attendancePayrollId,
        initialDepartmentId: _attendanceDepartmentId,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _attendancePayrollId = result.payrollId;
      _attendanceDepartmentId = result.departmentId;
    });
    await _cubit.loadAttendance(
      payrollId: _attendancePayrollId,
      departmentId: _attendanceDepartmentId,
    );
  }

  Future<void> _openPayslipFilter() async {
    final result = await showModalBottomSheet<HrPayslipFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => HrPayslipFilterSheet(
        initialDateRangeTypeId: _payslipDateRangeTypeId,
        initialEmployeeId: _employeeId,
        initialFromDate: _payslipFrom,
        initialToDate: _payslipTo,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _payslipDateRangeTypeId = result.dateRangeTypeId;
      _payslipFrom = result.fromDate;
      _payslipTo = result.toDate;
      _employeeId = result.employeeId;
      if (result.employeeName != null &&
          result.employeeName!.trim().isNotEmpty) {
        _selectedEmployee = result.employeeName!.trim();
      }
    });
    await _cubit.loadPayslips(
      employeeId: _employeeId,
      dateRangeType: _payslipDateRangeTypeId,
      from: _payslipFrom,
      to: _payslipTo,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HrDashboardCubit, HrDashboardState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null &&
          current.status == HrDashboardStatus.ready,
      listener: (context, state) {
        final message = state.errorMessage;
        if (message == null || message.isEmpty) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (context, state) {
        final employeeFromApi =
            state.overview.payslipsAnalysis.employeeName.trim();
        final selectedEmployee = _selectedEmployee.isNotEmpty
            ? _selectedEmployee
            : employeeFromApi;

        return HrDashboardBody(
          overview: state.overview,
          isLoading: state.isLoading,
          hasError: state.hasError,
          errorMessage: state.errorMessage,
          isUpdatingPayroll: state.isUpdatingPayroll,
          isUpdatingAttendance: state.isUpdatingAttendance,
          isUpdatingPayslip: state.isUpdatingPayslip,
          showPieDistribution: _showPieDistribution,
          selectedEmployee: selectedEmployee,
          onToggleDistribution: () =>
              setState(() => _showPieDistribution = !_showPieDistribution),
          onOpenDateRangeFilter: _openDateRangeFilter,
          onOpenAttendanceFilter: _openAttendanceFilter,
          onOpenPayslipFilter: _openPayslipFilter,
          onRetry: _reloadAll,
          onRefresh: _reloadAll,
        );
      },
    );
  }
}
