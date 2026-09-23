import 'package:flutter/material.dart';

class SalesOrderMetaDivider extends StatelessWidget {
  const SalesOrderMetaDivider({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : const Color(0xFFD5DEEA),
    );
  }
}

class SalesOrderMetaCell extends StatelessWidget {
  const SalesOrderMetaCell({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.alignEnd = false,
    this.emphasize = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? trailing;
  final bool alignEnd;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cross =
        alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: cross,
      children: [
        Row(
          mainAxisAlignment:
              alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Icon(icon, size: 12, color: scheme.outline),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9,
                  height: 1.2,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w700,
                  color: scheme.outline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (trailing == null)
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: TextStyle(
              fontSize: emphasize ? 14 : 12,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
              color: scheme.onSurface,
            ),
          )
        else
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                TextSpan(
                  text: ' $trailing',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: scheme.outline,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
      ],
    );
  }
}
