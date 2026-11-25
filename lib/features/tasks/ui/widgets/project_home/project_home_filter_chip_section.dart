import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_details/project_details_section_label.dart';

class ProjectHomeFilterChipSection extends StatelessWidget {
  const ProjectHomeFilterChipSection({
    super.key,
    required this.label,
    required this.options,
    required this.selectedValues,
    required this.onToggle,
  });

  final String label;
  final List<TaskProjectLookupOption> options;
  final Set<String> selectedValues;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectDetailsSectionLabel(label: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              FilterChip(
                label: Text(
                  option.text.isEmpty ? option.value : option.text,
                ),
                selected: selectedValues.contains(option.value),
                onSelected: (_) => onToggle(option.value),
                showCheckmark: true,
                selectedColor: AppColors.secondary,
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.white,
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: selectedValues.contains(option.value)
                      ? AppColors.secondary
                      : (isDark
                            ? Colors.white24
                            : AppColors.onSurfaceVariant.withValues(
                                alpha: 0.28,
                              )),
                ),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selectedValues.contains(option.value)
                      ? Colors.white
                      : (isDark ? scheme.onSurface : AppColors.onSurface),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
