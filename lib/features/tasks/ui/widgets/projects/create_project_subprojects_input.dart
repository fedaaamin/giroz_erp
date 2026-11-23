import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_details/project_details_section_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_field_deco.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateProjectSubprojectsInput extends StatefulWidget {
  const CreateProjectSubprojectsInput({
    super.key,
    required this.names,
    required this.onChanged,
  });

  final List<String> names;
  final ValueChanged<List<String>> onChanged;

  @override
  State<CreateProjectSubprojectsInput> createState() =>
      _CreateProjectSubprojectsInputState();
}

class _CreateProjectSubprojectsInputState
    extends State<CreateProjectSubprojectsInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addName() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    if (widget.names.contains(name)) {
      _controller.clear();
      return;
    }
    widget.onChanged([...widget.names, name]);
    _controller.clear();
  }

  void _removeName(String name) {
    widget.onChanged([
      for (final item in widget.names)
        if (item != name) item,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectDetailsSectionLabel(label: l10n.subprojects),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addName(),
                decoration: createProjectFieldDeco(scheme, isDark),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: l10n.add,
              onPressed: _addName,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                foregroundColor: AppColors.secondary,
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        if (widget.names.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in widget.names)
                InputChip(
                  label: Text(name),
                  onDeleted: () => _removeName(name),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
