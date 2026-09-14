import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddLeadAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AddLeadAppBar({
    super.key,
    required this.isEditing,
    this.onHome,
  });

  final bool isEditing;
  final VoidCallback? onHome;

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
      centerTitle: false,
      leading: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
      ),
      title: Text(
        isEditing ? l10n.crmEditLead : l10n.crmAddNewLead,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      actions: [
        if (onHome != null)
          IconButton(
            tooltip: l10n.home,
            onPressed: () {
              Navigator.of(context).pop();
              onHome!();
            },
            icon: Icon(Icons.home_outlined, color: scheme.onSurfaceVariant),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                AppPageRoute<void>(builder: (_) => const ProfilePage()),
              );
            },
            customBorder: const CircleBorder(),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
              child: const Icon(
                Icons.person,
                size: 18,
                color: AppColors.secondary,
              ),
            ),
          ),
        ),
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
