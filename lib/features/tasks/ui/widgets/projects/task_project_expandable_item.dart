import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_child_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_children_panel.dart';

/// Project row; arrow expands inline subprojects (`ParentId` load).
class TaskProjectExpandableItem extends StatefulWidget {
  const TaskProjectExpandableItem({
    super.key,
    required this.project,
    required this.onOpenProject,
    this.depth = 0,
  });

  final TaskProject project;
  final ValueChanged<TaskProject> onOpenProject;
  final int depth;

  @override
  State<TaskProjectExpandableItem> createState() =>
      _TaskProjectExpandableItemState();
}

class _TaskProjectExpandableItemState extends State<TaskProjectExpandableItem> {
  bool _expanded = false;
  bool _loadingChildren = false;

  Future<void> _toggleExpand() async {
    if (!widget.project.hasSubprojects) return;

    final next = !_expanded;
    setState(() {
      _expanded = next;
      _loadingChildren = next;
    });

    if (!next) return;

    await context
        .read<TasksProjectsCubit>()
        .ensureChildrenLoaded(widget.project.id);
    if (!mounted) return;
    setState(() => _loadingChildren = false);
  }

  @override
  Widget build(BuildContext context) {
    final isRootLevel = widget.depth == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isRootLevel)
          TaskProjectCard(
            project: widget.project,
            onOpen: () => widget.onOpenProject(widget.project),
            isExpanded: _expanded,
            onToggleExpand:
                widget.project.hasSubprojects ? _toggleExpand : null,
          )
        else
          TaskProjectChildRow(
            project: widget.project,
            onOpen: () => widget.onOpenProject(widget.project),
            isExpanded: _expanded,
            onToggleExpand:
                widget.project.hasSubprojects ? _toggleExpand : null,
          ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !_expanded
              ? const SizedBox(width: double.infinity)
              : _loadingChildren
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  : BlocBuilder<TasksProjectsCubit, TasksProjectsState>(
                      builder: (context, state) {
                        final children =
                            state.childrenOf(widget.project.id);
                        if (children.isEmpty) {
                          return const SizedBox(width: double.infinity);
                        }
                        return TaskProjectChildrenPanel(
                          child: Column(
                            children: [
                              for (var index = 0;
                                  index < children.length;
                                  index++) ...[
                                if (index > 0) const SizedBox(height: 6),
                                TaskProjectExpandableItem(
                                  project: children[index],
                                  onOpenProject: widget.onOpenProject,
                                  depth: widget.depth + 1,
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
