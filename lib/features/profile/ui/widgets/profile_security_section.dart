import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_card.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_change_password_dialog.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_icon_box.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_theme_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProfileSecuritySection extends StatelessWidget {
  const ProfileSecuritySection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.security,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        ProfileCard(
          child: Column(
            children: [
              Row(
                children: [
                  ProfileIconBox(
                    icon: Icons.lock_outline,
                    bg: Colors.red.withValues(alpha: 0.12),
                    color: Colors.red.shade700,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.passwordLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Text(
                          '••••••••',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: () => showProfileChangePasswordDialog(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: profileBlue.withValues(alpha: 0.12),
                      foregroundColor: profileBlue,
                    ),
                    child: Text(l10n.change),
                  ),
                ],
              ),

            ],
          ),
        ),
      ],
    );
  }
}
