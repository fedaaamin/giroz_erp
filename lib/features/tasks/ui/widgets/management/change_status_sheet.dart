import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ChangeStatusSheet extends StatelessWidget {
  const ChangeStatusSheet({super.key, required this.current});

  final TaskBoardStatus current;

  static Future<TaskBoardStatus?> show(
    BuildContext context, {
    required TaskBoardStatus current,
  }) {
    return showModalBottomSheet<TaskBoardStatus>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeStatusSheet(current: current),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statuses = TaskBoardStatus.values;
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
              for (final status in statuses)
                ListTile(
                  leading: Icon(
                    TaskBoardCard.statusIcon(status),
                    color: TaskBoardCard.statusColor(status),
                  ),
                  title: Text(TaskBoardCard.statusLabel(status, context)),
                  trailing: current == status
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
