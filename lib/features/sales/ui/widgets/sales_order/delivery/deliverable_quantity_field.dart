import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class DeliverableQuantityField extends StatelessWidget {
  const DeliverableQuantityField({
    super.key,
    required this.controller,
    required this.unitName,
  });

  final TextEditingController controller;
  final String unitName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = scheme.outlineVariant.withValues(alpha: 0.55);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLowest : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
              ),
            ),
          ),
          Container(width: 1, height: 28, color: borderColor),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              unitName.isEmpty ? '—' : unitName,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
