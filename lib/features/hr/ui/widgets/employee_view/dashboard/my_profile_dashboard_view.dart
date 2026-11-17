import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr/logic/cubit/profile/profile_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/profile/profile_dashboard_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_activity_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_charts_block.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_highlight_row.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_hours_progress_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_status_hero.dart';

class MyProfileDashboardView extends StatelessWidget {
  const MyProfileDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<ProfileDashboardCubit, ProfileDashboardState>(
      builder: (context, state) {
        final loading = state.status == ProfileDashboardStatus.loading;
        final failed = state.status == ProfileDashboardStatus.failure;
        final summary = state.summary;

        return AppPullRefresh(
          onRefresh: () => context.read<ProfileDashboardCubit>().load(),
          refreshing: loading,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              if (failed && state.errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    state.errorMessage!,
                    style: TextStyle(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              MyProfileDashboardStatusHero(summary: summary),
              const SizedBox(height: 14),
              MyProfileDashboardHighlightRow(summary: summary),
              const SizedBox(height: 14),
              MyProfileDashboardHoursProgressCard(summary: summary),
              const SizedBox(height: 14),
              MyProfileDashboardActivityCard(summary: summary),
              const SizedBox(height: 14),
              MyProfileDashboardChartsBlock(summary: summary),
            ],
          ),
        );
      },
    );
  }
}
