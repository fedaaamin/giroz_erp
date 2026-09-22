import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_card.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_detail_row.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_theme_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfilePersonalSection extends StatelessWidget {
  const ProfilePersonalSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.personalDetails,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(l10n.edit),
            ),
          ],
        ),
        ProfileCard(
          child: Column(
            children: [
              ProfileDetailRow(
                icon: Icons.person_outline,
                iconBg: profileBlue.withValues(alpha: 0.12),
                iconColor: profileBlue,
                label: l10n.fullName,
                value: profile.fullName,
              ),
              const Divider(height: 20),
              ProfileDetailRow(
                icon: Icons.mail_outline,
                iconBg: profileBlue.withValues(alpha: 0.12),
                iconColor: profileBlue,
                label: l10n.emailAddress,
                value: profile.email,
              ),
              const Divider(height: 20),
              ProfileDetailRow(
                icon: Icons.phone_outlined,
                iconBg: profileBlue.withValues(alpha: 0.12),
                iconColor: profileBlue,
                label: l10n.phone,
                value: profile.phone,
              ),
              const Divider(height: 20),
              ProfileDetailRow(
                icon: Icons.location_on_outlined,
                iconBg: profileBlue.withValues(alpha: 0.12),
                iconColor: profileBlue,
                label: l10n.residentialAddress,
                value: profile.address,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
