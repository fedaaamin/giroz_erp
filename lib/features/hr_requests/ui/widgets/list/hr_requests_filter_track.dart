import 'package:flutter/material.dart';

class HrRequestsFilterTrack extends StatelessWidget {
  const HrRequestsFilterTrack({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 4),
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: padding,
      child: Container(
        height: 40,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isDark
              ? scheme.surfaceContainerHighest.withValues(alpha: 0.55)
              : const Color(0xFFEEF2F8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: children),
      ),
    );
  }
}
