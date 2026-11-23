import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_edit_personal_dialog.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_row.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_section.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_theme_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfilePersonalSection extends StatelessWidget {
  const ProfilePersonalSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProfileDetailSection(
      title: l10n.personalDetails,
      trailing: TextButton(
        onPressed: () => showProfileEditPersonalDialog(context, profile),
        child: Text(l10n.edit),
      ),
      rows: [
        _row(Icons.phone_outlined, l10n.phone, profile.phoneNumber),
        _row(Icons.mail_outline, l10n.emailAddress, profile.email),
        _row(Icons.person_outline, l10n.profileName, profile.name),
        _row(
          Icons.location_on_outlined,
          l10n.residentialAddress,
          profile.address,
        ),
        _row(Icons.badge_outlined, l10n.nationalId, profile.nationalId),
      ],
    );
  }

  ProfileDetailRow _row(IconData icon, String label, String value) {
    return ProfileDetailRow(
      icon: icon,
      iconBg: profileBlue.withValues(alpha: 0.12),
      iconColor: profileBlue,
      label: label,
      value: profileText(value),
    );
  }
}
