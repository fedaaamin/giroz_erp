import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_leave_stat_card.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsLeaveStats extends StatelessWidget {
  const HrEmployeeDetailsLeaveStats({
    super.key,
    required this.profile,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final UserProfile profile;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HrLeaveStatCard(
          icon: Icons.event_available_rounded,
          iconBg: const Color(0xFF2563EB),
          iconColor: Colors.white,
          label: l10n.remainingVacationDays,
          value: l10n.daysCount(profile.remainingVacationDays),
          valueColor: AppColors.secondary,
          isDark: isDark,
          scheme: scheme,
        ),
        const SizedBox(height: 12),
        HrLeaveStatCard(
          icon: Icons.calendar_today_rounded,
          iconBg: const Color(0xFFD5E3FC),
          iconColor: const Color(0xFF57657A),
          label: l10n.annualVacationDays,
          value: l10n.daysCount(profile.annualVacationDays),
          valueColor: isDark ? scheme.onSurface : AppColors.onSurface,
          isDark: isDark,
          scheme: scheme,
        ),
        const SizedBox(height: 12),
        HrLeaveStatCard(
          icon: Icons.healing_outlined,
          iconBg: const Color(0xFFFFE4E6),
          iconColor: const Color(0xFFBE123C),
          label: l10n.sickLeaveDaysTaken,
          value: profileCount(profile.sickLeaveDaysTaken),
          valueColor: isDark ? scheme.onSurface : AppColors.onSurface,
          isDark: isDark,
          scheme: scheme,
        ),
      ],
    );
  }
}
