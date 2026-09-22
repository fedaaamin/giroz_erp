import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_card_shell.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MiniTaskStatusCard extends StatelessWidget {
  const MiniTaskStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = [
      (l10n.statusDone, 0.62, AppColors.accentGreen),
      (l10n.inProgress, 0.28, AppColors.secondary),
      (l10n.blocked, 0.10, const Color(0xFFBA1A1A)),
    ];

    return MiniCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dashboardWidgetLabel(context, DashboardWidgetType.taskStatus),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.$1, style: const TextStyle(fontSize: 10)),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item.$2,
                      minHeight: 5,
                      color: item.$3,
                      backgroundColor:
                          scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
