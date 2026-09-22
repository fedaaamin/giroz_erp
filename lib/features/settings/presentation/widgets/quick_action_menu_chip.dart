import 'package:flutter/material.dart';

class QuickActionMenuChip extends StatelessWidget {
  const QuickActionMenuChip({
    super.key,
    required this.label,
    required this.selected,
    required this.chipBlue,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color chipBlue;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? chipBlue
          : (isDark ? scheme.surfaceContainerHigh : Colors.white),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minWidth: 140),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? chipBlue
                  : scheme.outlineVariant.withValues(alpha: 0.85),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
