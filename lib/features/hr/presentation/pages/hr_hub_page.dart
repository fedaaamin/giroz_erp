import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/employees_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/leave_requests_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/payroll_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/pages/attendance_page.dart';
import 'package:giroz_erp/features/hr/presentation/pages/employees_page.dart';
import 'package:giroz_erp/features/hr/presentation/pages/leave_requests_page.dart';
import 'package:giroz_erp/features/hr/presentation/pages/payroll_page.dart';
import 'package:giroz_erp/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrHubPage extends StatelessWidget {
  const HrHubPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          leading: onBack == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: onBack,
                ),
          title: Text(l10n.hr),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.employees),
              Tab(text: l10n.attendance),
              Tab(text: l10n.leaveRequests),
              Tab(text: l10n.payroll),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocProvider(
              create: (_) => sl<EmployeesCubit>()..load(),
              child: const EmployeesPage(),
            ),
            BlocProvider(
              create: (_) => sl<AttendanceCubit>()..load(),
              child: const AttendancePage(),
            ),
            BlocProvider(
              create: (_) => sl<LeaveRequestsCubit>()..load(),
              child: const LeaveRequestsPage(),
            ),
            BlocProvider(
              create: (_) => sl<PayrollCubit>()..load(),
              child: const PayrollPage(),
            ),
          ],
        ),
      ),
    );
  }
}
