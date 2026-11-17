import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_employee_details_employment_section.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_employee_details_leave_stats.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_employee_details_personal_section.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_employee_details_salary_section.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_profile_header_card.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsBody extends StatelessWidget {
  const HrEmployeeDetailsBody({
    super.key,
    required this.profile,

  });

  final UserProfile profile;


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        HrProfileHeaderCard(
          profile: profile,
          joinLabel: profileDate(profile.hiringDate),
          isDark: isDark,
          scheme: scheme,
        ),
        const SizedBox(height: 16),
        HrEmployeeDetailsLeaveStats(
          profile: profile,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
        ),
        const SizedBox(height: 16),
        HrEmployeeDetailsPersonalSection(
          profile: profile,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,

        ),
        const SizedBox(height: 16),
        HrEmployeeDetailsEmploymentSection(
          profile: profile,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
        ),
        const SizedBox(height: 16),
        HrEmployeeDetailsSalarySection(
          profile: profile,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
        ),
      ],
    );
  }
}
