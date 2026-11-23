import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_dashboard_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/hr_employee_dash_hero_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_status_pill.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/hr_employee_dash_summary_card.dart';

class HrEmployeeHrDashboardView extends StatelessWidget {
  const HrEmployeeHrDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthCubit>().state;
    final userName = auth is AuthSuccess
        ? auth.user.displayName
        : l10n.employee;
    final initial = userName.trim().isEmpty
        ? 'E'
        : userName.trim()[0].toUpperCase();

    return BlocConsumer<EmployeeDashboardCubit, EmployeeDashboardState>(
      listenWhen: (previous, next) =>
          previous.actionMessage != next.actionMessage ||
          previous.errorMessage != next.errorMessage,
      listener: (context, state) {
        final message = state.actionMessage ?? state.errorMessage;
        if (message == null || message.isEmpty) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (context, state) {
        final loading = state.status == EmployeeDashboardStatus.loading;
        final busy =
            state.status == EmployeeDashboardStatus.actionLoading ||
            state.status == EmployeeDashboardStatus.loading;
        final checkedIn = state.isCheckedIn;
        final presentDays = state.attendanceSummary.presentDays > 0
            ? state.attendanceSummary.presentDays
            : state.summary.totalWorkedDays;
        final workHours = state.summary.workingHoursCurrentMonth > 0
            ? state.summary.workingHoursCurrentMonth
            : state.summary.todayWorkingHours;

        return AppPullRefresh(
          onRefresh: () => context.read<EmployeeDashboardCubit>().load(),
          refreshing: loading,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              HrEmployeeDashHeroCard(
                initial: initial,
                greeting: l10n.hiUser(userName),
                roleLabel: l10n.employee,
                locationLabel: state.locationLabel ?? l10n.hrEnableLocation,
                withinZone: state.withinOfficeZone,
              ),
              const SizedBox(height: 14),
              HrStatusPill(
                checkedIn: checkedIn,
                label: checkedIn ? l10n.hrCheckedIn : l10n.hrCheckedOut,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 56,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: busy
                      ? null
                      : () => context
                            .read<EmployeeDashboardCubit>()
                            .toggleCheckInOut(
                              biometricReason: checkedIn
                                  ? l10n.hrBiometricReasonCheckOut
                                  : l10n.hrBiometricReasonCheckIn,
                              biometricUnavailableMessage:
                                  l10n.hrBiometricUnavailable,
                              biometricCanceledMessage:
                                  l10n.hrBiometricCanceled,
                              biometricFailedMessage: l10n.hrBiometricRequired,
                            ),
                  style: FilledButton.styleFrom(
                    backgroundColor: checkedIn
                        ? AppColors.accentAmber
                        : AppColors.accentGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.accentGreen.withValues(
                      alpha: 0.55,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  icon: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          checkedIn
                              ? Icons.logout_rounded
                              : Icons.fingerprint_rounded,
                          size: 22,
                        ),
                  label: Text(
                    checkedIn ? l10n.hrCheckOut : l10n.hrCheckIn,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (checkedIn) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => context
                            .read<EmployeeDashboardCubit>()
                            .forceCheckOut(),
                  child: Text(l10n.hrForceCheckOut),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                l10n.hrCheckInHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                l10n.hrSummary,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
                children: [
                  HrEmployeeDashSummaryCard(
                    icon: Icons.calendar_month_rounded,
                    unit: l10n.hrUnitDays,
                    value: '$presentDays',
                    label: l10n.attendance,
                  ),
                  HrEmployeeDashSummaryCard(
                    icon: Icons.schedule_rounded,
                    unit: l10n.hrUnitHours,
                    value: workHours.toStringAsFixed(
                      workHours == workHours.roundToDouble() ? 0 : 1,
                    ),
                    label: l10n.hrWorkHours,
                  ),
                  HrEmployeeDashSummaryCard(
                    icon: Icons.beach_access_rounded,
                    unit: l10n.hrUnitDaysLeft,
                    value: '${state.summary.remainingVacationDays}',
                    label: l10n.hrVacationBalance,
                  ),
                  HrEmployeeDashSummaryCard(
                    icon: Icons.pending_actions_rounded,
                    unit: '',
                    value: '${state.summary.pendingRequestsCount}',
                    label: l10n.hrPendingRequests,
                  ),
                  HrEmployeeDashSummaryCard(
                    icon: Icons.check_circle_outline_rounded,
                    unit: '',
                    value: '${state.summary.approvedRequestsCount}',
                    label: l10n.hrApproved,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
