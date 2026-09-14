import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';

class ManagerKpiEmployeeCard extends StatelessWidget {
  const ManagerKpiEmployeeCard({
    super.key,
    required this.employee,
    required this.isDark,
    required this.scheme,
    required this.addLabel,
    required this.onTap,
    required this.onAdd,
  });

  final ManagerKpiEmployee employee;
  final bool isDark;
  final ColorScheme scheme;
  final String addLabel;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHigh
                : AppColors.backgroundDeep,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                child: Text(
                  employee.name.isEmpty
                      ? '?'
                      : employee.name.trim()[0].toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: isDark ? scheme.onSurface : AppColors.secondary,
                      ),
                    ),
                    if (employee.department.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        employee.department,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              FilledButton(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(addLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
