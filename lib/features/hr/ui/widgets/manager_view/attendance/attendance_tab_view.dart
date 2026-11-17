import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/attendance_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_view.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Hub tab shell: app bar filter + my check-in + team list (`/attendance/team/history`).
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
      key: const ValueKey('hr-attendance-cubit-paged'),
      create: (_) => sl<AttendanceCubit>()..load(),
      child: Column(
        children: [
          BlocBuilder<AttendanceCubit, AttendanceState>(
            buildWhen: (previous, next) =>
                previous.filtersActive != next.filtersActive,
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
