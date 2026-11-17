import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_attendance_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_attendance_filter_sheet.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_body.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_date_range_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_date_range_filter_sheet.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payslip_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payslip_filter_sheet.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';

class HrDashboardView extends StatelessWidget {
  const HrDashboardView({super.key});

  Future<void> _openDateRangeFilter(BuildContext context) async {
    final cubit = context.read<HrDashboardCubit>();
    final state = cubit.state;
    final result = await showHrFilterSheet<HrDateRangeFilterResult>(
      context: context,
      builder: (ctx) => HrDateRangeFilterSheet(
        initialDateRangeTypeId: state.payrollDateRangeTypeId,
        initialFromDate: state.payrollFrom,
        initialToDate: state.payrollTo,
      ),
    );
    if (result == null || !context.mounted) return;
    await cubit.applyPayrollDateRange(
      dateRangeTypeId: result.id,
      from: result.fromDate,
      to: result.toDate,
    );
  }

  Future<void> _openAttendanceFilter(BuildContext context) async {
    final cubit = context.read<HrDashboardCubit>();
    final state = cubit.state;
    final result =
        await showHrFilterSheet<HrDashboardAttendanceFilterResult>(
      context: context,
      builder: (ctx) => HrDashboardAttendanceFilterSheet(
        initialPayrollId: state.attendancePayrollId,
        initialDepartmentId: state.attendanceDepartmentId,
      ),
    );
    if (result == null || !context.mounted) return;
    await cubit.applyAttendanceFilter(
      payrollId: result.payrollId,
      departmentId: result.departmentId,
    );
  }

  Future<void> _openPayslipFilter(BuildContext context) async {
    final cubit = context.read<HrDashboardCubit>();
    final state = cubit.state;
    final result = await showHrFilterSheet<HrPayslipFilterResult>(
      context: context,
      builder: (ctx) => HrPayslipFilterSheet(
        initialDateRangeTypeId: state.payslipDateRangeTypeId,
        initialEmployeeId: state.employeeId,
        initialFromDate: state.payslipFrom,
        initialToDate: state.payslipTo,
      ),
    );
    if (result == null || !context.mounted) return;
    await cubit.applyPayslipFilter(
      dateRangeTypeId: result.dateRangeTypeId,
      from: result.fromDate,
      to: result.toDate,
      employeeId: result.employeeId,
      employeeName: result.employeeName,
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
        final cubit = context.read<HrDashboardCubit>();
        return HrDashboardBody(
          overview: state.overview,
          isLoading: state.isLoading,
          hasError: state.hasError,
          errorMessage: state.errorMessage,
          isUpdatingPayroll: state.isUpdatingPayroll,
          isUpdatingAttendance: state.isUpdatingAttendance,
          isUpdatingPayslip: state.isUpdatingPayslip,
          showPieDistribution: state.showPieDistribution,
          selectedEmployee: state.displayEmployeeName,
          onToggleDistribution: cubit.toggleDistribution,
          onOpenDateRangeFilter: () => _openDateRangeFilter(context),
          onOpenAttendanceFilter: () => _openAttendanceFilter(context),
          onOpenPayslipFilter: () => _openPayslipFilter(context),
          onRetry: cubit.reloadAll,
          onRefresh: cubit.reloadAll,
        );
      },
    );
  }
}
