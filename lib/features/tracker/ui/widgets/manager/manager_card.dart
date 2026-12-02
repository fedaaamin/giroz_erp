import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

/// Manager card — same HR glass / soft surfaces as [TrackerCard].
class ManagerCard extends StatelessWidget {
  const ManagerCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.soft = false,
    this.accent = AppColors.secondary,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final bool soft;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return TrackerCard(
      padding: padding,
      onTap: onTap,
      color: color,
      soft: soft,
      accent: accent,
      child: child,
    );
  }
}
