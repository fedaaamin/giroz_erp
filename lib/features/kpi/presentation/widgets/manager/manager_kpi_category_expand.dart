import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_attribute_expand.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiCategoryExpand extends StatelessWidget {
  const ManagerKpiCategoryExpand({
    super.key,
    required this.category,
    required this.expanded,
    required this.openAttrs,
    required this.canEdit,
    required this.isDark,
    required this.scheme,
    required this.l10n,
    required this.onToggleCat,
    required this.onToggleAttr,
  });

  final ManagerKpiCategory category;
  final bool expanded;
  final Set<String> openAttrs;
  final bool canEdit;
  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;
  final VoidCallback onToggleCat;
  final void Function(String id) onToggleAttr;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : AppColors.backgroundDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleCat,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      category.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: isDark ? scheme.onSurface : AppColors.secondary,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${category.totalWeight ?? '—'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Divider(
              height: 1,
              thickness: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
            for (final attr in category.attributes)
              ManagerKpiAttributeExpand(
                attribute: attr,
                expanded: openAttrs.contains(attr.id),
                canEdit: canEdit,
                l10n: l10n,
                scheme: scheme,
                onToggle: () => onToggleAttr(attr.id),
              ),
          ],
        ],
      ),
    );
  }
}
