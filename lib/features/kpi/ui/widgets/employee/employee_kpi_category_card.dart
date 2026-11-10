import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_attribute_block.dart';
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
    this.canEditManagerScores = false,
    this.onManagerScoreChanged,
    this.onManagerCommentChanged,
  });

  final KpiScoreCategoryModel category;
  final bool expanded;
  final bool isAr;
  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;
  final VoidCallback onToggle;
  final bool canEditManagerScores;
  final void Function(String attributeId, String value)? onManagerScoreChanged;
  final void Function(String attributeId, String value)?
      onManagerCommentChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onToggle,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 5,
                    color: expanded
                        ? AppColors.secondary
                        : AppColors.secondary.withValues(alpha: 0.25),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.displayName(isAr),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? scheme.onSurface
                                        : AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${l10n.weight}: ${category.totalWeight ?? l10n.notAvailable}',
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
                                ? Icons.remove_rounded
                                : Icons.add_rounded,
                            size: 20,
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                    ),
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
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                children: [
                  for (var i = 0; i < category.attributes.length; i++) ...[
                    if (i > 0) ...[
                      const SizedBox(height: 8),
                      Divider(
                        height: 1,
                        color: scheme.outlineVariant.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 8),
                    ],
                    EmployeeKpiAttributeBlock(
                      attribute: category.attributes[i],
                      isAr: isAr,
                      scheme: scheme,
                      l10n: l10n,
                      canEditManagerScores: canEditManagerScores,
                      onManagerScoreChanged: onManagerScoreChanged == null
                          ? null
                          : (value) => onManagerScoreChanged!(
                                category.attributes[i].id,
                                value,
                              ),
                      onManagerCommentChanged: onManagerCommentChanged == null
                          ? null
                          : (value) => onManagerCommentChanged!(
                                category.attributes[i].id,
                                value,
                              ),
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
