import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_by_user.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_by_users_stacked_chart.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_section_title.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_user_breakdown_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeByUsersSection extends StatefulWidget {
  const ProjectHomeByUsersSection({
    super.key,
    required this.users,
    required this.onOpenFilter,
    this.isLoading = false,
  });

  final List<TaskStatusDataByUser> users;
  final VoidCallback onOpenFilter;
  final bool isLoading;

  @override
  State<ProjectHomeByUsersSection> createState() =>
      _ProjectHomeByUsersSectionState();
}

class _ProjectHomeByUsersSectionState extends State<ProjectHomeByUsersSection> {
  int? _selectedUserIndex;

  Future<void> _onUserSelected(int index) async {
    if (index < 0 || index >= widget.users.length) return;
    setState(() => _selectedUserIndex = index);
    await showProjectHomeUserBreakdownSheet(
      context: context,
      user: widget.users[index],
    );
    if (!mounted) return;
    setState(() => _selectedUserIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? scheme.onSurface : AppColors.secondary;

    return ProjectHomePanel(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProjectHomeSectionTitle(
            title: l10n.statusByUsers,
            trailing: IconButton(
              tooltip: l10n.filter,
              onPressed: widget.onOpenFilter,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.secondary.withValues(
                  alpha: isDark ? 0.16 : 0.08,
                ),
                foregroundColor: accent,
              ),
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(height: 14),
          if (widget.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            ProjectHomeByUsersStackedChart(
              users: widget.users,
              selectedUserIndex: _selectedUserIndex,
              onUserSelected: _onUserSelected,
            ),
        ],
      ),
    );
  }
}
