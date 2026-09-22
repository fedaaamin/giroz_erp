import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_leave_stat_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsLeaveStats extends StatelessWidget {
  const HrEmployeeDetailsLeaveStats({
    super.key,
    required this.profile,
    required this.l10n,
    required this.isDark,
    required this.scheme,
    required this.onOpenLeave,
  });

  final HrEmployeeProfileView profile;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;
  final void Function({required bool remaining}) onOpenLeave;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HrLeaveStatCard(
          icon: Icons.calendar_today_rounded,
          iconBg: const Color(0xFFD5E3FC),
          iconColor: const Color(0xFF57657A),
          label: l10n.totalLeaveTaken,
          value: l10n.daysCount(profile.leaveTaken),
          valueColor: isDark ? scheme.onSurface : AppColors.onSurface,
          isDark: isDark,
          scheme: scheme,
          onTap: () => onOpenLeave(remaining: false),
        ),
        const SizedBox(height: 12),
        HrLeaveStatCard(
          icon: Icons.event_available_rounded,
          iconBg: const Color(0xFF2563EB),
          iconColor: Colors.white,
          label: l10n.remainingBalance,
          value: l10n.daysCount(profile.leaveBalance),
          valueColor: AppColors.secondary,
          isDark: isDark,
          scheme: scheme,
          onTap: () => onOpenLeave(remaining: true),
        ),
      ],
    );
  }
}
