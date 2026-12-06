import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_section_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_field_deco.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_select_field.dart';

/// Dropdown-style field; options stay open so multiple values can be toggled.
class CreateProjectMultiSelectField extends StatefulWidget {
  const CreateProjectMultiSelectField({
    super.key,
    required this.label,
    required this.selectedValues,
    required this.displayText,
    required this.options,
    required this.onToggle,
  });

  final String label;
  final Set<String> selectedValues;
  final String displayText;
  final List<CreateProjectSelectOption> options;
  final ValueChanged<String> onToggle;

  @override
  State<CreateProjectMultiSelectField> createState() =>
      _CreateProjectMultiSelectFieldState();
}

class _CreateProjectMultiSelectFieldState
    extends State<CreateProjectMultiSelectField> {
  bool _open = false;

  void _toggleOpen() => setState(() => _open = !_open);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final deco = createProjectFieldDeco(scheme, isDark);
    final textStyle = Theme.of(context).textTheme.bodyLarge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectDetailsSectionLabel(label: widget.label),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _toggleOpen,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              isFocused: _open,
              decoration: deco.copyWith(
                suffixIcon: Icon(
                  _open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              child: Text(
                widget.displayText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textStyle,
              ),
            ),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: 6),
          Material(
            color: isDark
                ? scheme.surfaceContainerHigh
                : const Color(0xFFF5F8FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: widget.options.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.35),
                ),
                itemBuilder: (context, index) {
                  final option = widget.options[index];
                  final selected =
                      widget.selectedValues.contains(option.value);
                  return InkWell(
                    onTap: () => widget.onToggle(option.value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            size: 22,
                            color: selected
                                ? AppColors.secondary
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option.label,
                              style: textStyle?.copyWith(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected ? AppColors.secondary : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}
