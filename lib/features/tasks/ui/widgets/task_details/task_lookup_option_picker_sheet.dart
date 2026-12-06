import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<TaskProjectLookupOption?> showTaskLookupOptionPickerSheet({
  required BuildContext context,
  required String title,
  required List<TaskProjectLookupOption> options,
  String? selectedValue,
  String? selectedText,
}) {
  return showModalBottomSheet<TaskProjectLookupOption>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => TaskLookupOptionPickerSheet(
      title: title,
      options: options,
      selectedValue: selectedValue,
      selectedText: selectedText,
    ),
  );
}

class TaskLookupOptionPickerSheet extends StatelessWidget {
  const TaskLookupOptionPickerSheet({
    super.key,
    required this.title,
    required this.options,
    this.selectedValue,
    this.selectedText,
  });

  final String title;
  final List<TaskProjectLookupOption> options;
  final String? selectedValue;
  final String? selectedText;

  bool _isSelected(TaskProjectLookupOption option) {
    final value = selectedValue?.trim() ?? '';
    final text = selectedText?.trim() ?? '';
    if (value.isNotEmpty && option.value == value) return true;
    if (text.isNotEmpty) {
      final label = option.text.isEmpty ? option.value : option.text;
      return label == text;
    }
    return false;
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
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (options.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l10n.noResults, textAlign: TextAlign.center),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: options.length,
                    // ignore: unnecessary_underscores
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final option = options[index];
                      final label = option.text.isEmpty
                          ? option.value
                          : option.text;
                      final selected = _isSelected(option);
                      return ListTile(
                        title: Text(label),
                        trailing: selected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.secondary,
                              )
                            : null,
                        onTap: () => Navigator.pop(context, option),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
