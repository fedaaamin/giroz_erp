import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_status_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeStatusGrid extends StatelessWidget {
  const ProjectHomeStatusGrid({
    super.key,
    required this.items,
    required this.isLoading,
  });

  final List<TaskStatusDataItem> items;
  final bool isLoading;

  int get _totalCount {
    var total = 0;
    for (final item in items) {
      total += item.count;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          l10n.noResults,
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
        ),
      );
    }

    final totalCount = _totalCount;
    return Column(
      children: [
        for (final item in items)
          ProjectHomeStatusCard(item: item, totalCount: totalCount),
      ],
    );
  }
}
