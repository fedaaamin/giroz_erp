import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_card.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_icon_box.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_theme_colors.dart';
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
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: profileBlue.withValues(alpha: 0.12),
                      foregroundColor: profileBlue,
                    ),
                    child: Text(l10n.change),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  ProfileIconBox(
                    icon: Icons.verified_user_outlined,
                    bg: profileTeal.withValues(alpha: 0.12),
                    color: profileTeal,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.twoFactorAuth.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          profile.twoFactorEnabled
                              ? l10n.twoFactorEnabled
                              : l10n.twoFactorDisabled,
                          style: TextStyle(
                            color: profile.twoFactorEnabled
                                ? profileTeal
                                : scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: profile.twoFactorEnabled,
                    activeThumbColor: profileBlue,
                    onChanged: (value) =>
                        context.read<ProfileCubit>().setTwoFactor(value),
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
