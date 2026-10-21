import 'package:flutter/material.dart';

class SalesOrderMetaDivider extends StatelessWidget {
  const SalesOrderMetaDivider({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      child: Container(
        width: 1,
        height: 36,

        margin: const EdgeInsets.symmetric(horizontal: 6),
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : const Color(0xFFD5DEEA),
      ),
    );
  }
}
