import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_edit_field.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_readonly_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiAttributeDialogFields extends StatelessWidget {
  const ManagerKpiAttributeDialogFields({
    super.key,
    required this.attribute,
    required this.editable,
    required this.mgrScore,
    required this.mgrPercent,
    required this.mgrComment,
    this.fillColor,
  });

  final ManagerKpiAttribute attribute;
  final bool editable;
  final TextEditingController mgrScore;
  final TextEditingController mgrPercent;
  final TextEditingController mgrComment;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = attribute;
    final bg = fillColor ?? AppColors.onSurface;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  a.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${a.weight ?? '—'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ManagerKpiReadonlyField(
          label: l10n.descriptionLabel,
          value: a.description,
          fillColor: bg,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.weight,
          value: '${a.weight ?? ''}',
          fillColor: bg,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.minLabel,
          value: '${a.minAcceptedScore ?? ''}',
          fillColor: bg,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeScore,
          value: '${a.employeeScore ?? ''}',
          fillColor: bg,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeScorePercent,
          value: a.employeeScorePercent?.toStringAsFixed(3) ?? '',
          fillColor: bg,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeComment,
          value: a.employeeComment,
          fillColor: bg,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        if (editable) ...[
          ManagerKpiEditField(
            label: l10n.managerScore,
            controller: mgrScore,
            fillColor: bg,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 10),
          ManagerKpiEditField(
            label: l10n.managerScorePercent,
            controller: mgrPercent,
            fillColor: bg,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 10),
          ManagerKpiEditField(
            label: l10n.managerComment,
            controller: mgrComment,
            fillColor: bg,
            maxLines: 3,
          ),
        ] else ...[
          ManagerKpiReadonlyField(
            label: l10n.managerScore,
            value: '${a.managerScore ?? ''}',
            fillColor: bg,
          ),
          const SizedBox(height: 10),
          ManagerKpiReadonlyField(
            label: l10n.managerScorePercent,
            value: a.managerScorePercent?.toStringAsFixed(3) ?? '',
            fillColor: bg,
          ),
          const SizedBox(height: 10),
          ManagerKpiReadonlyField(
            label: l10n.managerComment,
            value: a.managerComment,
            fillColor: bg,
            maxLines: 3,
          ),
        ],
      ],
    );
  }
}
