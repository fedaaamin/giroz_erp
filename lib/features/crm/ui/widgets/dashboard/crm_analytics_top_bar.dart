import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAnalyticsTopBar extends StatelessWidget {
  const CrmAnalyticsTopBar({
    super.key,
    required this.onHome,
    required this.onNotifications,
    required this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback onNotifications;
  final VoidCallback onAvatar;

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
                icon: Icon(
                  Icons.home_outlined,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
              Text(
                l10n.crm,
                style: TextStyle(
                  fontSize: 22,
                  height: 30 / 22,
                  letterSpacing: -0.44,
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: l10n.notifications,
                onPressed: onNotifications,
                icon: Icon(
                  Icons.notifications_outlined,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: onAvatar,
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
