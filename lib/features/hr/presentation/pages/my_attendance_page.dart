import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/my_attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/my_attendance_state.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_my_attendance_view.dart';


/// Employee "My Attendance" — same card design as manager, API-backed.
class MyAttendanceTabView extends StatelessWidget {
  const MyAttendanceTabView({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final name = auth is AuthSuccess ? auth.user.displayName : '';

    return BlocProvider(
      key: const ValueKey('hr-my-attendance-cubit'),
      create: (_) {
        final cubit = sl<MyAttendanceCubit>()..setEmployeeName(name);
        cubit.load();
        return cubit;
      },
      child: Column(
        children: [
          BlocBuilder<MyAttendanceCubit, MyAttendanceState>(
            buildWhen: (p, n) => p.filtersActive != n.filtersActive,
            builder: (context, state) {
              return HrModuleAppBar(
                onHome: onHome,
                title: AppLocalizations.of(context).myAttendance,
                searchActive: state.filtersActive,
                onSearch: () => HrMyAttendanceView.openFilters(context),
                onAvatar: onAvatar,
              );
            },
          ),
          const Expanded(child: HrMyAttendanceView()),
        ],
      ),
    );
  }
}
