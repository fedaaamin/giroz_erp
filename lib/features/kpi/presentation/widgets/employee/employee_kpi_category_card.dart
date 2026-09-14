import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/employee/employee_kpi_attribute_block.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EmployeeKpiCategoryCard extends StatelessWidget {
  const EmployeeKpiCategoryCard({
    super.key,
    required this.category,
    required this.expanded,
    required this.isAr,
    required this.isDark,
    required this.scheme,
    required this.l10n,
    required this.onToggle,
  });

  final KpiScoreCategoryModel category;
  final bool expanded;
  final bool isAr;
  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh
            : AppColors.backgroundDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.displayName(isAr),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.weight}: ${category.totalWeight ?? '—'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Divider(
              height: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Column(
                children: [
                  for (var i = 0; i < category.attributes.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    EmployeeKpiAttributeBlock(
                      attribute: category.attributes[i],
                      isAr: isAr,
                      scheme: scheme,
                      l10n: l10n,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
