import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class CreateTaskFieldLabel extends StatelessWidget {
  const CreateTaskFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: isDark
            ? Theme.of(context).colorScheme.onSurfaceVariant
            : AppColors.onSurfaceVariant,
      ),
    );
  }
}
