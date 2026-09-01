import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_card.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_detail_row.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_icon_box.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

const _blue = Color(0xFF0058BE);
const _teal = Color(0xFF009668);

class ProfileBody extends StatelessWidget {
  const ProfileBody({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final profile = this.profile.localized(context);
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Center(
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _blue, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: _blue.withValues(alpha: 0.12),
                      child: const Icon(
                        Icons.person,
                        size: 48,
                        color: _blue,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: _blue,
                      child: const Icon(Icons.edit, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                profile.displayName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                profile.email,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l10n.administrator,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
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
                iconBg: _blue.withValues(alpha: 0.12),
                iconColor: _blue,
                label: l10n.fullName,
                value: profile.fullName,
              ),
              const Divider(height: 20),
              ProfileDetailRow(
                icon: Icons.mail_outline,
                iconBg: _blue.withValues(alpha: 0.12),
                iconColor: _blue,
                label: l10n.emailAddress,
                value: profile.email,
              ),
              const Divider(height: 20),
              ProfileDetailRow(
                icon: Icons.phone_outlined,
                iconBg: _blue.withValues(alpha: 0.12),
                iconColor: _blue,
                label: l10n.phone,
                value: profile.phone,
              ),
              const Divider(height: 20),
              ProfileDetailRow(
                icon: Icons.location_on_outlined,
                iconBg: _blue.withValues(alpha: 0.12),
                iconColor: _blue,
                label: l10n.residentialAddress,
                value: profile.address,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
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
                      backgroundColor: _blue.withValues(alpha: 0.12),
                      foregroundColor: _blue,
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
                    bg: _teal.withValues(alpha: 0.12),
                    color: _teal,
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
                                ? _teal
                                : scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: profile.twoFactorEnabled,
                    activeThumbColor: _blue,
                    onChanged: (value) =>
                        context.read<ProfileCubit>().setTwoFactor(value),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context),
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

Future<void> _confirmLogout(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(l10n.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: Text(l10n.logout),
          ),
        ],
      );
    },
  );
  if (confirmed == true && context.mounted) {
    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;
    // Clear any pushed routes so LoginPage (auth home) is visible.
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
  }
}
