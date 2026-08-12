import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_ui.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrModuleAppBar extends StatelessWidget {
  const HrModuleAppBar({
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

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: isDark
              ? scheme.surface.withValues(alpha: 0.72)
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
                    child: Text(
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
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: Tooltip(
                        message: l10n.filterOptions,
                        child: Material(
                          color: searchActive
                              ? AppColors.secondary.withValues(alpha: 0.14)
                              : (isDark
                                  ? scheme.surfaceContainerHighest
                                      .withValues(alpha: 0.45)
                                  : const Color(0xFFEFF4FF)),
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
                                    Icons.search_rounded,
                                    size: 22,
                                    color: searchActive
                                        ? AppColors.secondary
                                        : (isDark
                                            ? scheme.onSurface
                                            : AppColors.secondary),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  InkWell(
                    onTap: onAvatar ??
                        () {
                          Navigator.of(context).push(
                            AppPageRoute<void>(
                              builder: (_) => const ProfilePage(),
                            ),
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
        ),
      ),
    );
  }
}
