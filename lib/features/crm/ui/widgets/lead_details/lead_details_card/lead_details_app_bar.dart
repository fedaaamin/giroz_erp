import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadDetailsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LeadDetailsAppBar({
    super.key,
    required this.title,
    required this.canEditOrDelete,
    this.onHome,
    this.onEdit,
    this.onDelete,
  });

  final String title;
  final bool canEditOrDelete;
  final VoidCallback? onHome;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: isDark
          ? scheme.surface.withValues(alpha: 0.92)
          : Colors.white.withValues(alpha: 0.95),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 96,
      leading: Row(
        children: [
          if (onHome != null)
            IconButton(
              tooltip: l10n.home,
              onPressed: () {
                Navigator.of(context).pop();
                onHome!();
              },
              icon: Icon(Icons.home_outlined, color: scheme.onSurface),
            ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
          ),
        ],
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.secondary,
        ),
      ),
      actions: [
        if (canEditOrDelete) ...[
          IconButton(
            tooltip: l10n.crmEditLead,
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
          ),
          IconButton(
            tooltip: l10n.crmDeleteLead,
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          ),
        ],
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
