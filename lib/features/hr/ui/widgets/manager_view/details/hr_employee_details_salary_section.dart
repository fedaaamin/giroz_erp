import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_detail_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_details_section_card.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsSalarySection extends StatelessWidget {
  const HrEmployeeDetailsSalarySection({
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
    return HrDetailsSectionCard(
      title: l10n.salaryDetails,
      isDark: isDark,
      scheme: scheme,
      child: Column(
        children: [
          HrDetailField(
            label: l10n.basicSalary,
            value: profileMoney(profile.basicSalary),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.grossSalary,
            value: profileMoney(profile.grossSalary),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.netSalary,
            value: profileMoney(profile.netSalary),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.bankName,
            value: profileText(profile.bankName),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.accountNumber,
            value: profileText(profile.accountNumber),
            scheme: scheme,
            isLast: true,
          ),
        ],
      ),
    );
  }
}
