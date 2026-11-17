import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_profile_avatar_section.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_profile_employee_badges.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_profile_meta_cell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/details/hr_profile_status_cell.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_format.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrProfileHeaderCard extends StatelessWidget {
  const HrProfileHeaderCard({
    super.key,
    required this.profile,
    required this.joinLabel,
    required this.isDark,
    required this.scheme,
  });

  final UserProfile profile;
  final String joinLabel;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initials = profile.name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final title = profile.jobTitle.trim().isNotEmpty
        ? profile.jobTitle
        : profile.position;
    final active = profile.isActive && !profile.isTerminated;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [scheme.surfaceContainerHigh, scheme.surface]
              : [Colors.white, const Color(0xFFF7FAFF)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          HrProfileAvatarSection(
            initials: initials,
            imageUrl: profile.imageUrl,
          ),
          const SizedBox(height: 20),
          Text(
            profileText(profile.name),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              height: 36 / 28,
              fontWeight: FontWeight.w700,
              color: isDark ? scheme.onSurface : const Color(0xFF111C2D),
            ),
          ),
          const SizedBox(height: 10),
          HrProfileEmployeeBadges(
            employeeId: profile.id,
            position: title,
            scheme: scheme,
          ),
          const SizedBox(height: 20),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.45)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: HrProfileMetaCell(
                  label: l10n.department,
                  value: profileText(profile.department),
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: HrProfileMetaCell(
                  label: l10n.location,
                  value: profileText(profile.address),
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: HrProfileMetaCell(
                  label: l10n.joinDate,
                  value: joinLabel,
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: HrProfileStatusCell(
                  active: active,
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
