import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesModuleAppBar extends StatelessWidget {
  const SalesModuleAppBar({
    super.key,
    this.onHome,
    this.title,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final String? title;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark
          ? scheme.surface.withValues(alpha: 0.85)
          : Colors.white.withValues(alpha: 0.6),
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
                    : Colors.white.withValues(alpha: 0.2),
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
