import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';

/// Card matching HR / app surfaces.
///
/// Default = white glass (HR list / section cards).
/// [soft] true → soft secondary wash (HR metric tiles only).
class TrackerCard extends StatelessWidget {
  const TrackerCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.soft = false,
    this.accent = AppColors.secondary,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final bool soft;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final body = Padding(
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
    final decoration = color != null
        ? TrackerUi.glassCard(
            isDark: isDark,
            scheme: scheme,
            color: color,
            accent: accent,
          )
        : soft
        ? TrackerUi.softMetricCard(
            isDark: isDark,
            scheme: scheme,
            accent: AppColors.secondary,
          )
        : TrackerUi.glassCard(
            isDark: isDark,
            scheme: scheme,
            accent: accent,
          );
    return DecoratedBox(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(TrackerUi.radiusLg),
        child: onTap == null ? body : InkWell(onTap: onTap, child: body),
      ),
    );
  }
}
