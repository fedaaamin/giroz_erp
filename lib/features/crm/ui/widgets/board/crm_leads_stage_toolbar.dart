import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmLeadsStageToolbar extends StatelessWidget {
  const CrmLeadsStageToolbar({
    super.key,
    required this.stageTitle,
    required this.onClearStage,
  });

  final String? stageTitle;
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
              backgroundColor: stageTitle == null
                  ? AppColors.secondaryBright
                  : scheme.surfaceContainerHigh,
              foregroundColor: stageTitle == null
                  ? Colors.white
                  : scheme.onSurface,
            ),
            icon: const Icon(Icons.apps_rounded, size: 18),
            label: Text(l10n.crmAllLeads),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              stageTitle == null
                  ? l10n.crmShowingAllStages
                  : l10n.crmShowingStage(stageTitle!),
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
