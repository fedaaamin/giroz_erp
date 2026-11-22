import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class TaskProjectRoundIconButton extends StatelessWidget {
  const TaskProjectRoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.onLightSurface = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool onLightSurface;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: Icon(icon, size: 18, color: AppColors.secondary),
    );
  }
}
