import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Shared CRM shell AppBar: home + "CRM" title (+ optional actions / avatar).
class CrmModuleAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CrmModuleAppBar({
    super.key,
    this.onHome,
    this.actions,
    this.showAvatar = true,
  });

  final VoidCallback? onHome;
  final List<Widget>? actions;
  final bool showAvatar;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: onHome == null
          ? null
          : IconButton(
              tooltip: l10n.home,
              onPressed: onHome,
              icon: Icon(
                Icons.home_outlined,
                color: scheme.onSurface,
              ),
            ),
      title: Text(
        l10n.crm,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      actions: [
        ...?actions,
        if (showAvatar)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                Navigator.of(context).push(
                  AppPageRoute<void>(builder: (_) => const ProfilePage()),
                );
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person,
                  size: 20,
                  color: AppColors.secondary,
                ),
              ),
            ),
          )
        else
          const SizedBox(width: 4),
      ],
    );
  }
}
