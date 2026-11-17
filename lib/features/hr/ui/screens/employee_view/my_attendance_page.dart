import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/my_attendance_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/my_attendance_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/attendance/hr_my_attendance_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Full-screen "My Attendance" history (pushed from manager check-in card).
class MyAttendancePage extends StatelessWidget {
  const MyAttendancePage({
    super.key,
    this.employeeName,
  });

  final String? employeeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthCubit>().state;
    final name = (employeeName ??
            (auth is AuthSuccess ? auth.user.displayName : ''))
        .trim();

    return BlocProvider(
      create: (_) =>
          sl<MyAttendanceCubit>()
            ..setEmployeeName(name)
            ..load(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.myAttendance),
          actions: [
            BlocBuilder<MyAttendanceCubit, MyAttendanceState>(
              buildWhen: (previous, next) =>
                  previous.filtersActive != next.filtersActive,
              builder: (context, state) {
                return IconButton(
                  tooltip: l10n.filterOptions,
                  onPressed: () => HrMyAttendanceView.openFilters(context),
                  icon: Icon(
                    Icons.tune_rounded,
                    color: state.filtersActive
                        ? AppColors.secondary
                        : null,
                  ),
                );
              },
            ),
          ],
        ),
        body: const HrMyAttendanceView(),
      ),
    );
  }
}
