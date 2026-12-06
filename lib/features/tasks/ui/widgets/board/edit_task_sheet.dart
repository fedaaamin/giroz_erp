import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EditTaskSheet extends StatelessWidget {
  const EditTaskSheet({
    super.key,
    required this.task,
    required this.titleController,
    required this.descController,
  });

  final BoardTask task;
  final TextEditingController titleController;
  final TextEditingController descController;

  static Future<BoardTask?> show(BuildContext context, BoardTask task) async {
    final title = TextEditingController(text: task.title);
    final desc = TextEditingController(text: task.description);
    final updated = await showModalBottomSheet<BoardTask>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditTaskSheet(
        task: task,
        titleController: title,
        descController: desc,
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      title.dispose();
      desc.dispose();
    });
    return updated;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.editTask,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: l10n.titleLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: InputDecoration(
                  labelText: l10n.descriptionLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final t = titleController.text.trim();
                    if (t.isEmpty) return;
                    Navigator.pop(
                      context,
                      task.copyWith(
                        title: t,
                        description: descController.text.trim().isEmpty
                            ? task.description
                            : descController.text.trim(),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                  ),
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
