import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_deco.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_field_label.dart';

class CreateTaskDateField extends StatelessWidget {
  const CreateTaskDateField({
    super.key,
    required this.label,
    required this.dateText,
    required this.timeText,
    required this.onTap,
  });

  final String label;
  final String dateText;
  final String timeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CreateTaskFieldLabel(label),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: createTaskFieldDeco(
                context,
                prefixIcon: Icon(
                  Icons.event_rounded,
                  size: 20,
                  color: isDark
                      ? Colors.white70
                      : AppColors.secondary.withValues(alpha: 0.85),
                ),
                suffixIcon: Icon(
                  Icons.edit_calendar_rounded,
                  size: 20,
                  color: isDark ? Colors.white54 : AppColors.onSurfaceVariant,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateText,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timeText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? Colors.white70
                          : AppColors.onSurfaceVariant,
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
