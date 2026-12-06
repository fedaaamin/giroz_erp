import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_deco.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateTaskAssigneesField extends StatefulWidget {
  const CreateTaskAssigneesField({
    super.key,
    required this.label,
    required this.assignees,
    required this.onAssignee,
    this.userOptions = const [],
  });

  final String label;
  final Set<String> assignees;
  final void Function(String user, bool selected) onAssignee;
  final List<TaskProjectLookupOption> userOptions;

  @override
  State<CreateTaskAssigneesField> createState() =>
      _CreateTaskAssigneesFieldState();
}

class _CreateTaskAssigneesFieldState extends State<CreateTaskAssigneesField> {
  bool _open = false;

  List<({String value, String label})> _options() {
    return [
      for (final user in widget.userOptions)
        (
          value: user.value,
          label: user.text.isEmpty ? user.value : user.text,
        ),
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
    final options = _options();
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
            onTap: options.isEmpty ? null : _toggleOpen,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: createTaskFieldDeco(context).copyWith(
                suffixIcon: Icon(
                  _open ? Icons.expand_less : Icons.expand_more,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              child: Text(
                display,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textStyle?.copyWith(
                  color: selectedLabelsColor(options, scheme),
                ),
              ),
            ),
          ),
        ),
        if (_open && options.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: isDark ? scheme.surfaceContainerHighest : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final selected = widget.assignees.contains(option.value);
                return CheckboxListTile(
                  dense: true,
                  value: selected,
                  title: Text(option.label),
                  activeColor: AppColors.secondary,
                  onChanged: (value) {
                    widget.onAssignee(option.value, value ?? false);
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Color? selectedLabelsColor(
    List<({String value, String label})> options,
    ColorScheme scheme,
  ) {
    final hasSelection = options.any(
      (option) => widget.assignees.contains(option.value),
    );
    return hasSelection ? null : scheme.onSurfaceVariant;
  }
}
