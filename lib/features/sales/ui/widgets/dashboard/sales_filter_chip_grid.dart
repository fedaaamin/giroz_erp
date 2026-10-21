import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class SalesFilterChipGrid extends StatelessWidget {
  const SalesFilterChipGrid({
    super.key,
    required this.options,
    required this.selected,
    required this.emptyLabel,
    required this.onToggle,
  });

  final List<String> options;
  final Set<String> selected;
  final String emptyLabel;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (options.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          emptyLabel,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 13,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((name) {
        final isOn = selected.contains(name);
        return FilterChip(
          selected: isOn,
          showCheckmark: false,
          label: Text(name),
          avatar: Icon(
            isOn ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 18,
            color: isOn ? Colors.white : scheme.onSurfaceVariant,
          ),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: isOn ? Colors.white : scheme.onSurface,
          ),
          selectedColor: AppColors.secondary,
          backgroundColor:
              scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(99),
          ),
          onSelected: (_) => onToggle(name),
        );
      }).toList(),
    );
  }
}
