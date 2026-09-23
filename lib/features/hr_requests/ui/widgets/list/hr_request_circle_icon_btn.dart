import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrRequestCircleIconBtn extends StatelessWidget {
  const HrRequestCircleIconBtn({super.key, required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Icon(icon, size: 20, color: AppColors.secondary),
        ),
      ),
    );
  }
}
