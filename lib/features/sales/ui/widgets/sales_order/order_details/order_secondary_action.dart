import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class OrderSecondaryAction extends StatelessWidget {
  const OrderSecondaryAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 48,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: isDark
              ? AppColors.secondary.withValues(alpha: 0.2)
              : const Color(0xFFDCE9FF),
          foregroundColor: AppColors.secondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
