import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_row.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_section.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_theme_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfileLeaveSection extends StatelessWidget {
  const ProfileLeaveSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProfileDetailSection(
      title: l10n.leaveDetails,
      rows: [
        _row(
          l10n.remainingVacationDays,
          profileCount(profile.remainingVacationDays),
        ),
        _row(l10n.annualVacationDays, profileCount(profile.annualVacationDays)),
        _row(l10n.sickLeaveDaysTaken, profileCount(profile.sickLeaveDaysTaken)),
      ],
    );
  }

  ProfileDetailRow _row(String label, String value) {
    return ProfileDetailRow(
      icon: Icons.beach_access_outlined,
      iconBg: profileBlue.withValues(alpha: 0.12),
      iconColor: profileBlue,
      label: label,
      value: value,
    );
  }
}
