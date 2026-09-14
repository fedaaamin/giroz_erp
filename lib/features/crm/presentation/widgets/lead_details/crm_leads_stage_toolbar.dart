import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmLeadsStageToolbar extends StatelessWidget {
  const CrmLeadsStageToolbar({
    super.key,
    required this.stageFilter,
    required this.onClearStage,
  });

  final LeadStage? stageFilter;
  final VoidCallback onClearStage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          FilledButton.icon(
            onPressed: onClearStage,
            style: FilledButton.styleFrom(
              backgroundColor: stageFilter == null
                  ? AppColors.secondaryBright
                  : scheme.surfaceContainerHigh,
              foregroundColor:
                  stageFilter == null ? Colors.white : scheme.onSurface,
            ),
            icon: const Icon(Icons.apps_rounded, size: 18),
            label: Text(l10n.crmAllLeads),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              stageFilter == null
                  ? l10n.crmShowingAllStages
                  : l10n.crmShowingStage(stageFilter!.badgeLabel),
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
