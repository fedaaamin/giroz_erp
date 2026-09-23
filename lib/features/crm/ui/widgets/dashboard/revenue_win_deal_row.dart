import 'package:flutter/material.dart';

class RevenueWinDealRow extends StatelessWidget {
  const RevenueWinDealRow({
    super.key,
    required this.label,
    required this.value,
    required this.dotColor,
    required this.muted,
  });

  final String label;
  final String value;
  final Color dotColor;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = muted ? scheme.onSurfaceVariant : scheme.onSurface;

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
            boxShadow: muted
                ? null
                : [
                    BoxShadow(
                      color: dotColor.withValues(alpha: 0.25),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
