import 'package:flutter/material.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Tracker shell AppBar — same glass chrome as HR/Sales (home + title + actions + avatar).
class TrackerModuleAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const TrackerModuleAppBar({
    super.key,
    this.onHome,
    this.title,
    this.actions,
    this.onAvatar,
    this.showBack = false,
  });

  final VoidCallback? onHome;
  final String? title;
  final List<Widget>? actions;
  final VoidCallback? onAvatar;

  /// When true, leading shows back instead of home (nested pushes).
  final bool showBack;

  static const double barHeight = 64;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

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
          height: barHeight,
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
                  onTap: showBack
                      ? () => Navigator.of(context).maybePop()
                      : onHome,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      showBack ? Icons.arrow_back_rounded : Icons.home_rounded,
                      color: isDark ? scheme.onSurface : AppColors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title ?? l10n.tracker,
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
              ...?actions,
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
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 4,
                      ),
                    ],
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
