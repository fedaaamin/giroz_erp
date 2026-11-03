import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/employee.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrEmployeeCard extends StatelessWidget {
  const HrEmployeeCard({
    super.key,
    required this.employee,
    required this.isDark,
    required this.scheme,
    required this.onCall,
    required this.onMail,
    required this.onTap,
  });

  final Employee employee;
  final bool isDark;
  final ColorScheme scheme;
  final VoidCallback onCall;
  final VoidCallback onMail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final employee = this.employee.localized(context);
    final avatar = (this.employee.avatarUrl ?? '').trim();
    final initials = employee.name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final dateLabel = DateFormat('d/M/ yyyy').format(employee.hireDate);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [scheme.surfaceContainerHigh, scheme.surface]
                : [Colors.white, const Color(0xFFF7FAFF)],
          ),
          color: isDark
              ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? scheme.outline.withValues(alpha: 0.28)
                : Colors.white,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF004AC6).withValues(alpha: 0.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.secondary.withValues(alpha: 0.2),
                        AppColors.secondaryBright.withValues(alpha: 0.08),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.12),
                    ),
                    image: avatar.isEmpty
                        ? null
                        : DecorationImage(
                            image: NetworkImage(avatar),
                            fit: BoxFit.cover,
                            onError: (_, _) {},
                          ),
                  ),
                  alignment: Alignment.center,
                  child: avatar.isEmpty
                      ? Text(
                          initials,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          height: 24 / 18,
                          letterSpacing: -0.2,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? scheme.onSurface
                              : AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        employee.position,
                        style: TextStyle(
                          fontSize: 13,
                          height: 18 / 13,
                          color: scheme.onSurfaceVariant.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.domain_rounded,
                            size: 14,
                            color: AppColors.secondary.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              employee.departmentLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: scheme.onSurfaceVariant.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                HrEmployeeActionIcon(icon: Icons.call_rounded, onTap: onCall),
                const SizedBox(width: 8),
                HrEmployeeActionIcon(
                  icon: Icons.mail_outline_rounded,
                  onTap: onMail,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(
              height: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.secondary.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 6),
                Text(
                 " ${l10n.hiringDate}:",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  dateLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
                  ),
                ),

               const SizedBox(
                 width: 35,
               ),
                Expanded(
                  child: Row(

                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: AppColors.secondary.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          (this.employee.managerName ?? '').trim().isEmpty
                              ? '—'
                              : this.employee.managerName!.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.65,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HrEmployeeActionIcon extends StatelessWidget {
  const HrEmployeeActionIcon({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark
          ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : const Color(0xFFEFF4FF).withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(icon, size: 20, color: AppColors.secondary),
        ),
      ),
    );
  }
}
