import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_meta_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskTimeTrackingRow extends StatelessWidget {
  const TaskTimeTrackingRow({
    super.key,
    required this.timerLabel,
    required this.tracking,
    required this.onToggleTimer,
    required this.estimateController,
    this.isEditing = false,
  });

  final String timerLabel;
  final bool tracking;
  final VoidCallback onToggleTimer;
  final TextEditingController estimateController;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TaskDetailsMetaTile(
            icon: tracking ? Icons.timer_rounded : Icons.timer_outlined,
            label: l10n.trackTime,
            value: timerLabel,
            accent: tracking ? AppColors.accentGreen : AppColors.secondary,
            enabled: isEditing,
            onTap: onToggleTimer,
            trailing: isEditing
                ? Text(
                    tracking ? l10n.stop : l10n.start,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tracking ? AppColors.danger : AppColors.secondary,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Material(
            color: isDark ? const Color(0xFF1E2632) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 98),
              padding: const EdgeInsets.fromLTRB(14, 14, 8, 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.07)
                      : const Color(0xFFEBEEF5),
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withValues(
                            alpha: isDark ? 0.2 : 0.1,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.hourglass_empty_rounded,
                          size: 16,
                          color: AppColors.accentAmber,
                        ),
                      ),
                      const Spacer(),
                      if (isEditing)
                        IconButton(
                          onPressed: () => estimateController.clear(),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: isDark
                                ? Colors.white30
                                : const Color(0xFFB7BFC9),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.timeEstimate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? Colors.white54
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                  TextField(
                    controller: estimateController,
                    readOnly: !isEditing,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.emptyHint,
                      hintStyle: TextStyle(
                        color: isDark
                            ? Colors.white38
                            : AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
