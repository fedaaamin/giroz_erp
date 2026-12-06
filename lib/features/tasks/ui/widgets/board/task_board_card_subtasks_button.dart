import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskBoardCardSubtasksButton extends StatelessWidget {
  const TaskBoardCardSubtasksButton({
    super.key,
    required this.count,
    required this.enabled,
    this.onTap,
  });

  final int count;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tone = isDark ? Colors.white70 : AppColors.secondary;

    return Material(
      color: tone.withValues(alpha: isDark ? 0.12 : 0.08),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.checklist_rounded, size: 16, color: tone),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(context).subtasksLabel(count),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: tone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
