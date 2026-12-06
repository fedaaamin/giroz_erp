import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_hero_action_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeHeroActions extends StatelessWidget {
  const ProjectHomeHeroActions({
    super.key,
    this.onEdit,
    this.onDelete,
  });

  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    if (onEdit == null && onDelete == null) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (onEdit != null)
          ProjectHomeHeroActionChip(
            icon: Icons.edit_rounded,
            label: l10n.edit,
            onTap: onEdit!,
          ),
        if (onDelete != null)
          ProjectHomeHeroActionChip(
            icon: Icons.delete_outline_rounded,
            label: l10n.delete,
            onTap: onDelete!,
            isDestructive: true,
          ),
      ],
    );
  }
}
