import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_row.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_section.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_theme_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfileJobSection extends StatelessWidget {
  const ProfileJobSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = profile.isActive ? l10n.active : l10n.inactive;
    return ProfileDetailSection(
      title: l10n.employmentDetails,
      rows: [
        _row(Icons.work_outline, l10n.jobTitle, profileText(profile.jobTitle)),
        _row(
          Icons.apartment_outlined,
          l10n.department,
          profileText(profile.department),
        ),
        _row(Icons.check_circle_outline, l10n.status, status),
        _row(
          Icons.badge_outlined,
          l10n.position,
          profileText(profile.position),
        ),
        _row(
          Icons.person_outline,
          l10n.manager,
          profileText(profile.managerName),
        ),
        _row(
          Icons.description_outlined,
          l10n.contractType,
          profileText(profile.contractType),
        ),
        _row(
          Icons.event_outlined,
          l10n.hiringDate,
          profileDate(profile.hiringDate),
        ),
        _row(
          Icons.event_available_outlined,
          l10n.startingDate,
          profileDate(profile.startingDate),
        ),
        _row(
          Icons.event_busy_outlined,
          l10n.contractExpiryDate,
          profileDate(profile.contractExpiryDate),
        ),
      ],
    );
  }

  ProfileDetailRow _row(IconData icon, String label, String value) {
    return ProfileDetailRow(
      icon: icon,
      iconBg: profileBlue.withValues(alpha: 0.12),
      iconColor: profileBlue,
      label: label,
      value: value,
    );
  }
}
