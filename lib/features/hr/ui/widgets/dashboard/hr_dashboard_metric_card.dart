import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';


// ─── Cards / charts ─────────────────────────────────────────────────────────

class HrMetricCard extends StatelessWidget {
  const HrMetricCard({super.key, 
    required this.icon,
    required this.title,
    required this.value,
    required this.isDark,
    required this.scheme,
    this.badge,
    this.favoriteType,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? badge;
  final bool isDark;
  final ColorScheme scheme;
  final DashboardWidgetType? favoriteType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      decoration: BoxDecoration(
        gradient: AppColors.softCardGradient(
          AppColors.secondary,
          dark: isDark,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.secondary.withValues(alpha: 0.12),
                    ),
                    child: Icon(icon, size: 18, color: AppColors.secondary),
                  ),
                  const Spacer(),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.trending_up_rounded,
                            size: 12,
                            color: Color(0xFF16A34A),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            badge!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24,
                  height: 1.1,
                  letterSpacing: -0.4,
                  fontWeight: FontWeight.w800,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ],
          ),
          if (favoriteType != null)
            Positioned(
              top: -2,
              right: -2,
              child: WidgetFavoriteButton(type: favoriteType!, size: 18),
            ),
        ],
      ),
    );
  }
}
