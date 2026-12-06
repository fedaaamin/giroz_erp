import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ChangeStatusSheet extends StatelessWidget {
  const ChangeStatusSheet({
    super.key,
    required this.statuses,
    required this.currentStatusId,
  });

  final List<TaskStatusSummary> statuses;
  final int currentStatusId;

  static Future<TaskStatusSummary?> show(
    BuildContext context, {
    required List<TaskStatusSummary> statuses,
    required int currentStatusId,
  }) {
    return showModalBottomSheet<TaskStatusSummary>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeStatusSheet(
        statuses: statuses,
        currentStatusId: currentStatusId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.changeStatus,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (statuses.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.noResults,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                for (final status in statuses)
                  ListTile(
                    leading: CircleAvatar(
                      radius: 10,
                      backgroundColor: parseTaskApiColor(
                        status.backGroundColor,
                        fallback: TaskBoardCard.statusColor(
                          TaskDashboardWidgetItem.mapStatus(status.name),
                        ),
                      ),
                    ),
                    title: Text(
                      status.name.trim().isEmpty ? '—' : status.name.trim(),
                    ),
                    trailing: currentStatusId == status.id
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.secondary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, status),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
