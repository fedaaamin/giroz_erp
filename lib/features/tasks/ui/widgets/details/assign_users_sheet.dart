import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AssignUsersSheet extends StatefulWidget {
  const AssignUsersSheet({
    super.key,
    required this.initial,
    this.users = const [],
    this.readOnly = false,
  });

  /// Selected values: user IDs when [users] provided, else display names.
  final List<String> initial;
  final List<TaskProjectLookupOption> users;
  final bool readOnly;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> initial,
    List<TaskProjectLookupOption> users = const [],
    bool readOnly = false,
  }) {
    return showDialog<List<String>>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AssignUsersSheet(
        initial: initial,
        users: users,
        readOnly: readOnly,
      ),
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

  bool get _usesLookup => widget.users.isNotEmpty;

  List<({String value, String label})> get _pool {
    if (widget.readOnly) return _assignedOnlyPool;

    final items = !_usesLookup
        ? [
            for (final name in TaskAssignees.names)
              (value: name, label: name),
          ]
        : [
            for (final user in widget.users)
              if (user.value.trim().isNotEmpty)
                (
                  value: user.value.trim(),
                  label: user.text.trim().isEmpty
                      ? user.value.trim()
                      : user.text.trim(),
                ),
          ];

    // Assigned / selected users stay at top.
    final assigned = <({String value, String label})>[];
    final others = <({String value, String label})>[];
    for (final user in items) {
      if (_selected.contains(user.value)) {
        assigned.add(user);
      } else {
        others.add(user);
      }
    }
    return [...assigned, ...others];
  }

  /// View mode: only people currently assigned.
  List<({String value, String label})> get _assignedOnlyPool {
    if (widget.initial.isEmpty) return const [];

    if (!_usesLookup) {
      return [
        for (final name in widget.initial)
          if (name.trim().isNotEmpty) (value: name, label: name),
      ];
    }

    final labelById = <String, String>{
      for (final user in widget.users)
        if (user.value.trim().isNotEmpty)
          user.value.trim(): user.text.trim().isEmpty
              ? user.value.trim()
              : user.text.trim(),
    };

    return [
      for (final id in widget.initial)
        if (id.trim().isNotEmpty)
          (value: id, label: labelById[id] ?? id),
    ];
  }

  String _labelFor(({String value, String label}) user) {
    if (_usesLookup) return user.label;
    return TaskAssignees.label(context, user.label);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pool = _pool;

    return Dialog(
      backgroundColor: isDark ? scheme.surfaceContainerHigh : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.readOnly ? l10n.assignedTo : l10n.assignUsers,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: pool.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: Text(l10n.noResults)),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: pool.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          color: scheme.outlineVariant.withValues(alpha: 0.35),
                        ),
                        itemBuilder: (context, index) {
                          final user = pool[index];
                          final selected = _selected.contains(user.value);
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: selected
                                  ? AppColors.secondary
                                  : AppColors.secondary.withValues(
                                      alpha: isDark ? 0.25 : 0.12,
                                    ),
                              child: Text(
                                TaskAssignees.initials(_labelFor(user)),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.secondary,
                                ),
                              ),
                            ),
                            title: Text(
                              _labelFor(user),
                              style: TextStyle(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            trailing: widget.readOnly
                                ? (selected
                                      ? const Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.secondary,
                                        )
                                      : null)
                                : Icon(
                                    selected
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    color: selected
                                        ? AppColors.secondary
                                        : scheme.onSurfaceVariant,
                                  ),
                            onTap: widget.readOnly
                                ? null
                                : () {
                                    setState(() {
                                      if (selected) {
                                        _selected.remove(user.value);
                                      } else {
                                        _selected.add(user.value);
                                      }
                                    });
                                  },
                          );
                        },
                      ),
              ),
              const SizedBox(height: 16),
              if (widget.readOnly)
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(l10n.close),
                )
              else
                FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    _selected.toList(growable: false),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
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
