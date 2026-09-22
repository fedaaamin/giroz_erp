 import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_attribute_dialog.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiCategoryList extends StatelessWidget {
  const ManagerKpiCategoryList({
    super.key,
    required this.score,
    required this.canEdit,
    required this.isDark,
    required this.scheme,
  });

  final ManagerKpiScore score;
  final bool canEdit;
  final bool isDark;
  final ColorScheme scheme;

  Future<void> _openCategory(
    BuildContext context,
    ManagerKpiCategory category,
  ) async {
    final attrs = category.attributes;
    if (attrs.isEmpty) return;
    final cubit = context.read<ManagerKpiDetailCubit>();
    await showManagerKpiAttributeDialog(
      context: context,
      attribute: attrs.first,
      canEdit: canEdit,
      onSave: cubit.saveAttribute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(
          height: 1,
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            l10n.details,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
        ),
        for (final cat in score.categories)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            child: Material(
              color: isDark
                  ? scheme.surfaceContainerHighest.withValues(alpha: 0.4)
                  : AppColors.backgroundDeep,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _openCategory(context, cat),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          cat.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.secondary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${cat.totalWeight ?? '—'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.secondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (canEdit)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              child: FilledButton(
                onPressed: () =>
                    context.read<ManagerKpiDetailCubit>().confirm(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                ),
                child: Text(l10n.confirm),
              ),
            ),
          )
        else
          const SizedBox(height: 8),
      ],
    );
  }
}
