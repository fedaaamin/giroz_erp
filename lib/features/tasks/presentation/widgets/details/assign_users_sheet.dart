import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AssignUsersSheet extends StatefulWidget {
  const AssignUsersSheet({super.key, required this.initial});

  final List<String> initial;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> initial,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => AssignUsersSheet(initial: initial),
    );
  }

  @override
  State<AssignUsersSheet> createState() => _AssignUsersSheetState();
}

class _AssignUsersSheetState extends State<AssignUsersSheet> {
  late final Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initial);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const pool = TaskAssignees.names;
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
                l10n.assignUsers,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final user in pool)
                    FilterChip(
                      label: Text(TaskAssignees.label(context, user)),
                      selected: _selected.contains(user),
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _selected.add(user);
                          } else {
                            _selected.remove(user);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, _selected.toList(growable: false)),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                ),
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
