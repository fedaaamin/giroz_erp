import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_highlight_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyProfileDashboardHighlightRow extends StatelessWidget {
  const MyProfileDashboardHighlightRow({
    super.key,
    required this.summary,
  });

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      height: 134,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          MyProfileDashboardHighlightChip(
            icon: Icons.beach_access_rounded,
            value: '${summary.remainingVacationDays}',
            label: l10n.hrVacationBalance,
            accent: AppColors.secondary,
          ),
          const SizedBox(width: 10),
          MyProfileDashboardHighlightChip(
            icon: Icons.pending_actions_rounded,
            value: '${summary.pendingRequestsCount}',
            label: l10n.hrPendingRequests,
            accent: AppColors.accentAmber,
          ),
          const SizedBox(width: 10),
          MyProfileDashboardHighlightChip(
            icon: Icons.check_circle_rounded,
            value: '${summary.approvedRequestsCount}',
            label: l10n.hrApproved,
            accent: AppColors.accentGreen,
          ),
          const SizedBox(width: 10),
          MyProfileDashboardHighlightChip(
            icon: Icons.notifications_active_rounded,
            value: '${summary.unreadNotificationsCount}',
            label: l10n.notifications,
            accent: AppColors.danger,
          ),
          if (summary.currentMonthSalary != null) ...[
            const SizedBox(width: 10),
            MyProfileDashboardHighlightChip(
              icon: Icons.payments_rounded,
              value: summary.currentMonthSalary!.toStringAsFixed(0),
              label: l10n.payroll,
              accent: AppColors.secondaryBright,
            ),
          ],
        ],
      ),
    );
  }
}
