import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskTimeTrackingRow extends StatelessWidget {
  const TaskTimeTrackingRow({
    super.key,
    required this.timerLabel,
    required this.tracking,
    required this.onToggleTimer,
    required this.estimateController,
  });

  final String timerLabel;
  final bool tracking;
  final VoidCallback onToggleTimer;
  final TextEditingController estimateController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TaskFieldLabel(l10n.trackTime),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    const Icon(Icons.timer_outlined, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        timerLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    FilledButton(
                      onPressed: onToggleTimer,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(tracking ? l10n.stop : l10n.start),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TaskFieldLabel(l10n.timeEstimate),
              const SizedBox(height: 6),
              TextField(
                controller: estimateController,
                decoration: taskFieldDecoration(
                  context,
                  hint: l10n.emptyHint,
                  suffix: IconButton(
                    onPressed: () => estimateController.clear(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
