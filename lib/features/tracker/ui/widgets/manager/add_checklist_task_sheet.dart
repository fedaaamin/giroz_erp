import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/task_templates.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_primary_button.dart';
import 'package:uuid/uuid.dart';

/// Form to add one checklist task (from a template or custom). Pops the item.
class AddChecklistTaskSheet extends StatefulWidget {
  const AddChecklistTaskSheet({super.key, required this.templates});

  final List<TaskTemplateItem> templates;

  /// Opens the sheet; templates already used in [usedIds] are hidden.
  static Future<TaskChecklistItem?> show(
    BuildContext context, {
    required Set<String> usedIds,
  }) {
    final available = TaskTemplates.sales
        .where((template) => !usedIds.contains(template.id))
        .toList();
    return showModalBottomSheet<TaskChecklistItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      builder: (_) => AddChecklistTaskSheet(templates: available),
    );
  }

  @override
  State<AddChecklistTaskSheet> createState() => _AddChecklistTaskSheetState();
}

class _AddChecklistTaskSheetState extends State<AddChecklistTaskSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _detailController = TextEditingController();
  VisitTaskKind _kind = VisitTaskKind.check;
  String? _templateId;
  bool _showTitleError = false;

  @override
  void dispose() {
    _titleController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  void _applyTemplate(TaskTemplateItem template, bool isAr) {
    final isCustom = template.id == 'custom';
    setState(() {
      _templateId = isCustom ? null : template.id;
      _titleController.text = isCustom ? '' : template.title(isAr);
      _detailController.text = isCustom ? '' : template.detail(isAr);
      _kind = template.kind;
      _showTitleError = false;
    });
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _showTitleError = true);
      return;
    }
    Navigator.pop(
      context,
      TaskChecklistItem(
        id: _templateId ?? const Uuid().v4(),
        title: title,
        detail: _detailController.text.trim(),
        kind: _kind,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.addChecklistTask,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.customTask,
              style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.taskTitle,
                errorText: _showTitleError ? l10n.taskTitleRequired : null,
              ),
              onChanged: (_) {
                if (_templateId != null) setState(() => _templateId = null);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _detailController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.taskItemDetail,
                hintText: l10n.taskDetailsHint,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.taskRequirementLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final kind in VisitTaskKind.values)
                  ChoiceChip(
                    avatar: Icon(taskKindIcon(kind), size: 16),
                    label: Text(taskKindLabel(l10n, kind)),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            if (widget.templates.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                l10n.taskQuickSuggestions,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final template in widget.templates)
                    ActionChip(
                      label: Text(template.title(l10n.isAr)),
                      onPressed: () => _applyTemplate(template, l10n.isAr),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            ManagerPrimaryButton(
              label: l10n.addTaskItem,
              icon: Icons.add,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
