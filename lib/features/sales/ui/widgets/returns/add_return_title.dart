import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class AddReturnTitle extends StatelessWidget {
  const AddReturnTitle({
    super.key,
    required this.title,
    required this.onClose,
    required this.closeIcon,
  });

  final String title;
  final VoidCallback onClose;
  final IconData closeIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
        ),
        IconButton(onPressed: onClose, icon: Icon(closeIcon)),
      ],
    );
  }
}
