import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_header_section.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_logout.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_personal_section.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_security_section.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfileBody extends StatelessWidget {
  const ProfileBody({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final profile = this.profile.localized(context);
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ProfileHeaderSection(profile: profile),
        const SizedBox(height: 24),
        ProfilePersonalSection(profile: profile),
        const SizedBox(height: 20),
        ProfileSecuritySection(profile: profile),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => confirmProfileLogout(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red.shade700,
            side: BorderSide(color: Colors.red.shade200),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.logout),
          label: Text(l10n.logout),
        ),
      ],
    );
  }
}
