import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_deco.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateTaskAssigneesField extends StatefulWidget {
  const CreateTaskAssigneesField({
    super.key,
    required this.label,
    required this.assignees,
    required this.onAssignee,
    this.userOptions = const [],
    this.assigneePool = const [],
  });

  final String label;
  final Set<String> assignees;
  final void Function(String user, bool selected) onAssignee;
  final List<TaskProjectLookupOption> userOptions;
  final List<String> assigneePool;

  @override
  State<CreateTaskAssigneesField> createState() =>
      _CreateTaskAssigneesFieldState();
}

class _CreateTaskAssigneesFieldState extends State<CreateTaskAssigneesField> {
  bool _open = false;

  List<({String value, String label})> _options(BuildContext context) {
    if (widget.userOptions.isNotEmpty) {
      return [
        for (final user in widget.userOptions)
          (
            value: user.value,
            label: user.text.isEmpty ? user.value : user.text,
          ),
      ];
    }
    return [
      for (final user in widget.assigneePool)
        (value: user, label: TaskAssignees.label(context, user)),
    ];
  }

  String _displayText(
    BuildContext context,
    List<({String value, String label})> options,
  ) {
    final selectedLabels = [
      for (final option in options)
        if (widget.assignees.contains(option.value)) option.label,
    ];
    if (selectedLabels.isEmpty) {
      return AppLocalizations.of(context).selectAssignees;
    }
    return selectedLabels.join(', ');
  }

  void _toggleOpen() => setState(() => _open = !_open);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final options = _options(context);
    final display = _displayText(context, options);
    final textStyle = Theme.of(context).textTheme.bodyLarge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CreateTaskFieldLabel(widget.label),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _toggleOpen,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              isFocused: _open,
              decoration: createTaskFieldDeco(
                context,
                prefixIcon: Icon(
                  Icons.group_outlined,
                  size: 20,
                  color: isDark
                      ? Colors.white70
                      : AppColors.secondary.withValues(alpha: 0.85),
                ),
                suffixIcon: Icon(
                  _open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: isDark ? Colors.white54 : AppColors.onSurfaceVariant,
                ),
              ),
              child: Text(
                display,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textStyle?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: widget.assignees.isEmpty
                      ? (isDark ? Colors.white54 : AppColors.onSurfaceVariant)
                      : (isDark ? Colors.white : AppColors.onSurface),
                ),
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
              borderRadius: BorderRadius.circular(14),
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
                itemCount: options.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.35),
                ),
                itemBuilder: (context, index) {
                  final option = options[index];
                  final selected = widget.assignees.contains(option.value);
                  return InkWell(
                    onTap: () =>
                        widget.onAssignee(option.value, !selected),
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
