import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_detail_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_details_section_card.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsEmploymentSection extends StatelessWidget {
  const HrEmployeeDetailsEmploymentSection({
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
    final status = profile.isTerminated
        ? l10n.terminated
        : (profile.isActive ? l10n.active : l10n.inactive);

    return HrDetailsSectionCard(
      title: l10n.employmentInfo,
      isDark: isDark,
      scheme: scheme,
      child: Column(
        children: [
          HrDetailField(
            label: l10n.jobTitle,
            value: profileText(profile.jobTitle),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.department,
            value: profileText(profile.department),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.position,
            value: profileText(profile.position),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.reportingManager,
            value: profileText(profile.managerName),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.contractType,
            value: profileText(profile.contractType),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.hiringDate,
            value: profileDate(profile.hiringDate),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.startingDate,
            value: profileDate(profile.startingDate),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.contractExpiryDate,
            value: profileDate(profile.contractExpiryDate),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.status,
            value: status,
            scheme: scheme,
          ),
          // HrDetailField(
          //   label: l10n.sociallyInsured,
          //   value: profileFlag(profile.isSociallyInsured, l10n),
          //   scheme: scheme,
          // ),
          // HrDetailField(
          //   label: l10n.applyTaxes,
          //   value: profileFlag(profile.applyTaxes, l10n),
          //   scheme: scheme,
          //   isLast: true,
          // ),
        ],
      ),
    );
  }
}
