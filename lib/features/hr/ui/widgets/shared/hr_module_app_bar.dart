import 'package:flutter/material.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_bar_action.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_ui.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrModuleAppBar extends StatelessWidget {
  const HrModuleAppBar({
    super.key,
    this.onHome,
    this.title,
    this.center,
    this.onAvatar,
    this.onDashboard,
    this.onSearch,
    this.searchActive = false,
    this.onFilter,
    this.filterActive = false,
    this.onAdd,
  });

  final VoidCallback? onHome;
  final String? title;

  /// Replaces the title text when set (e.g. inline search field).
  final Widget? center;
  final VoidCallback? onAvatar;
  final VoidCallback? onDashboard;
  final VoidCallback? onSearch;
  final bool searchActive;
  final VoidCallback? onFilter;
  final bool filterActive;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark
          ? scheme.surface.withValues(alpha: 0.94)
          : AppColors.glassLight,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isDark
                    ? scheme.outlineVariant.withValues(alpha: 0.25)
                    : AppColors.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: Row(
            children: [
              Material(
                color: isDark
                    ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
                    : const Color(0xFFEFF4FF),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onHome,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.home_rounded,
                      color: isDark ? scheme.onSurface : AppColors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child:
                    center ??
                    Text(
                      title ?? l10n.hrOverview,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        height: 28 / 20,
                        letterSpacing: -0.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.secondary,
                      ),
                    ),
              ),
              if (onSearch != null)
                HrBarAction(
                  active: searchActive,
                  tooltip: l10n.search,
                  onTap: onSearch!,
                  icon: Icons.search_rounded,
                  showBadge: searchActive,
                ),
              if (onFilter != null)
                HrBarAction(
                  active: filterActive,
                  tooltip: l10n.filters,
                  onTap: onFilter!,
                  icon: Icons.tune_rounded,
                  showBadge: filterActive,
                ),
              if (onAdd != null)
                HrBarAction(
                  active: false,
                  tooltip: l10n.add,
                  onTap: onAdd!,
                  icon: Icons.add_rounded,
                ),
              if (onDashboard != null)
                HrBarAction(
                  active: false,
                  tooltip: l10n.dashboard,
                  onTap: onDashboard!,
                  icon: Icons.dashboard_customize_rounded,
                ),
              InkWell(
                onTap:
                    onAvatar ??
                    () {
                      Navigator.of(context).push(
                        AppPageRoute<void>(builder: (_) => const ProfilePage()),
                      );
                    },
                customBorder: const CircleBorder(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.secondary.withValues(alpha: 0.2),
                        AppColors.secondaryBright.withValues(alpha: 0.12),
                      ],
                    ),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: HrUi.softShadow,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 18,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
