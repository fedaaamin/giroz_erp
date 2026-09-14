import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_state.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_attendance_view.dart';


class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: const ValueKey('hr-attendance-cubit'),
      create: (_) => sl<AttendanceCubit>()..load(),
      child: const HrAttendanceView(),
    );
  }
}

/// Hub tab shell: app bar filter + attendance list.


/// Hub tab shell: app bar filter + attendance list.
class AttendanceTabView extends StatelessWidget {
  const AttendanceTabView({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: const ValueKey('hr-attendance-cubit'),
      create: (_) => sl<AttendanceCubit>()..load(),
      child: Column(
        children: [
          BlocBuilder<AttendanceCubit, AttendanceState>(
            buildWhen: (p, n) => p.filtersActive != n.filtersActive,
            builder: (context, state) {
              return HrModuleAppBar(
                onHome: onHome,
                title: AppLocalizations.of(context).attendance,
                searchActive: state.filtersActive,
                onSearch: () => HrAttendanceView.openFilters(context),
                onAvatar: onAvatar,
              );
            },
          ),
          const Expanded(child: HrAttendanceView(showAppBar: false)),
        ],
      ),
    );
  }
}
