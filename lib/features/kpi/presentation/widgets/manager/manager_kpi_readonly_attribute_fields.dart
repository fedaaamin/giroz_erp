import 'package:flutter/material.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_readonly_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiReadonlyAttributeFields extends StatelessWidget {
  const ManagerKpiReadonlyAttributeFields({
    super.key,
    required this.attribute,
    required this.l10n,
  });

  final ManagerKpiAttribute attribute;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final a = attribute;
    return Column(
      children: [
        ManagerKpiReadonlyField(
          label: l10n.descriptionLabel,
          value: a.description,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(label: l10n.weight, value: '${a.weight ?? ''}'),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.minLabel,
          value: '${a.minAcceptedScore ?? ''}',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeScore,
          value: '${a.employeeScore ?? ''}',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeScorePercent,
          value: a.employeeScorePercent?.toStringAsFixed(3) ?? '',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.employeeComment,
          value: a.employeeComment,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.managerScore,
          value: '${a.managerScore ?? ''}',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.managerScorePercent,
          value: a.managerScorePercent?.toStringAsFixed(3) ?? '',
        ),
        const SizedBox(height: 10),
        ManagerKpiReadonlyField(
          label: l10n.managerComment,
          value: a.managerComment,
          maxLines: 3,
        ),
      ],
    );
  }
}
