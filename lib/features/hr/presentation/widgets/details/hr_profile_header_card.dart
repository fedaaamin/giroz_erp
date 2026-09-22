import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_profile_avatar_section.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_profile_employee_badges.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_profile_header_actions.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_profile_meta_cell.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_profile_status_cell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrProfileHeaderCard extends StatelessWidget {
  const HrProfileHeaderCard({
    super.key,
    required this.employee,
    required this.location,
    required this.joinLabel,
    required this.isDark,
    required this.scheme,
    required this.onEditPhoto,
    required this.onMessage,
    required this.onExportCv,
    this.avatarBytes,
  });

  final Employee employee;
  final String location;
  final String joinLabel;
  final bool isDark;
  final ColorScheme scheme;
  final Uint8List? avatarBytes;
  final VoidCallback onEditPhoto;
  final VoidCallback onMessage;
  final VoidCallback? onExportCv;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initials = employee.name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final active = employee.status.toLowerCase() == 'active';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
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
            avatarBytes: avatarBytes,
            onEditPhoto: onEditPhoto,
          ),
          const SizedBox(height: 20),
          Text(
            employee.name,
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
            employeeId: employee.id,
            position: employee.position,
            scheme: scheme,
          ),
          const SizedBox(height: 16),
          HrProfileHeaderActions(
            onMessage: onMessage,
            onExportCv: onExportCv,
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
                  value: employee.departmentLabel,
                  scheme: scheme,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: HrProfileMetaCell(
                  label: l10n.location,
                  value: location,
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
