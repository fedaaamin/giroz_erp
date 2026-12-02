import 'package:flutter/material.dart';
import 'package:giroz_erp/features/auth/data/models/user.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/profile_info_row.dart';

/// Account details of the signed-in supervisor.
class ProfileInfoCard extends StatelessWidget {
  const ProfileInfoCard({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return ManagerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profile,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: TrackerColors.text,
            ),
          ),
          const SizedBox(height: 4),
          ProfileInfoRow(
            icon: Icons.person_outline,
            label: l10n.username,
            value: user.identifier,
          ),
          ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: user.primaryEmail,
          ),
          ProfileInfoRow(
            icon: Icons.business_outlined,
            label: l10n.companyCode,
            value: user.companyId,
          ),
        ],
      ),
    );
  }
}
