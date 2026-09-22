import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_details_section_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_info_mini_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_role_history_table.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsEmploymentSection extends StatelessWidget {
  const HrEmployeeDetailsEmploymentSection({
    super.key,
    required this.profile,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final HrEmployeeProfileView profile;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return HrDetailsSectionCard(
      title: l10n.employmentInfo,
      isDark: isDark,
      scheme: scheme,
      child: Column(
        children: [
          HrInfoMiniCard(
            icon: Icons.work_outline_rounded,
            label: l10n.employmentType,
            isDark: isDark,
            scheme: scheme,
            child: Text(
              profile.employmentType.mock(context),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 12),
          HrInfoMiniCard(
            icon: Icons.event_available_outlined,
            label: l10n.probationStatus,
            isDark: isDark,
            scheme: scheme,
            child: Text(
              profile.probationStatus.mock(context),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 12),
          HrInfoMiniCard(
            icon: Icons.supervisor_account_outlined,
            label: l10n.reportingManager,
            isDark: isDark,
            scheme: scheme,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor:
                      AppColors.secondary.withValues(alpha: 0.15),
                  child: Text(
                    profile.managerName
                        .split(' ')
                        .take(2)
                        .map((e) => e.isEmpty ? '' : e[0])
                        .join(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    profile.managerName.mock(context),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? scheme.onSurface : AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          HrRoleHistoryTable(
            rows: profile.roleHistory,
            isDark: isDark,
            scheme: scheme,
          ),
        ],
      ),
    );
  }
}
