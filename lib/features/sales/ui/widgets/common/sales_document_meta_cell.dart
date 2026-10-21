import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class SalesDocumentMetaCell extends StatelessWidget {
  const SalesDocumentMetaCell({
    super.key,
    required this.label,
    required this.value,
    this.muted = false,
    this.emphasize = false,
    this.danger = false,
  });

  final String label;
  final String value;
  final bool muted;
  final bool emphasize;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = danger
        ? AppColors.danger
        : (muted
            ? scheme.onSurfaceVariant
            : (emphasize ? scheme.onSurface : scheme.onSurfaceVariant));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,

            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: scheme.onSurfaceVariant,
          ),

        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight:
                emphasize || danger ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
