import 'package:flutter/material.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesModuleAppBar extends StatelessWidget {
  const SalesModuleAppBar({
    super.key,
    this.onHome,
    this.title,
    this.onAvatar,
    this.onSearch,
    this.searchActive = false,
  });

  final VoidCallback? onHome;
  final String? title;
  final VoidCallback? onAvatar;
  final VoidCallback? onSearch;
  final bool searchActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark
          ? scheme.surface.withValues(alpha: 0.85)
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
                    ? scheme.outlineVariant.withValues(alpha: 0.3)
                    : AppColors.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onHome,
                tooltip: l10n.home,
                icon: Icon(
                  Icons.home_outlined,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
              Expanded(
                child: Text(
                  title ?? l10n.salesDashboard,
                  style: TextStyle(
                    fontSize: 20,
                    height: 28 / 20,
                    letterSpacing: -0.4,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              if (onSearch != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Tooltip(
                    message: l10n.filterOptions,
                    child: Material(
                      color: searchActive
                          ? AppColors.secondary.withValues(alpha: 0.14)
                          : (isDark
                                ? scheme.surfaceContainerHighest.withValues(
                                    alpha: 0.55,
                                  )
                                : const Color(0xFFF1F4F8)),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: onSearch,
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Center(
                            child: Badge(
                              isLabelVisible: searchActive,
                              smallSize: 8,
                              backgroundColor: AppColors.accentGreen,
                              child: Icon(
                                Icons.manage_search_rounded,
                                size: 22,
                                color: searchActive
                                    ? AppColors.secondary
                                    : (isDark
                                          ? scheme.onSurface
                                          : AppColors.onSurface),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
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
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
