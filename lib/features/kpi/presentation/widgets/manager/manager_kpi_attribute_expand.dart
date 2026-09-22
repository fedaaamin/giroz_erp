import 'package:flutter/material.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_editable_attribute_fields.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_readonly_attribute_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiAttributeExpand extends StatelessWidget {
  const ManagerKpiAttributeExpand({
    super.key,
    required this.attribute,
    required this.expanded,
    required this.canEdit,
    required this.l10n,
    required this.scheme,
    required this.onToggle,
  });

  final ManagerKpiAttribute attribute;
  final bool expanded;
  final bool canEdit;
  final AppLocalizations l10n;
  final ColorScheme scheme;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onToggle,
          title: Text(
            attribute.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('${l10n.weight}: ${attribute.weight ?? '—'}'),
          trailing: Icon(
            expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: canEdit
                ? ManagerKpiEditableAttributeFields(attribute: attribute)
                : ManagerKpiReadonlyAttributeFields(
                    attribute: attribute,
                    l10n: l10n,
                  ),
          ),
      ],
    );
  }
}
