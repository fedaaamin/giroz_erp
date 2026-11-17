import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_detail_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_details_section_card.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsPersonalSection extends StatelessWidget {
  const HrEmployeeDetailsPersonalSection({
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
      title: l10n.personalDetails,
      isDark: isDark,
      scheme: scheme,

      child: Column(
        children: [
          HrDetailField(
            label: l10n.fullName,
            value: profileText(profile.name),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.emailAddress,
            value: profileText(profile.email),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.phoneNumber,
            value: profileText(profile.phoneNumber),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.residentialAddress,
            value: profileText(profile.address),
            scheme: scheme,
          ),
          HrDetailField(
            label: l10n.nationalId,
            value: profileText(profile.nationalId),
            scheme: scheme,
            isLast: true,
          ),
        ],
      ),
    );
  }
}
