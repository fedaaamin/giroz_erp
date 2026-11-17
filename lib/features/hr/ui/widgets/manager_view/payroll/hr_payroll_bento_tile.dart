import 'package:flutter/material.dart';

class HrPayrollBentoTile extends StatelessWidget {
  const HrPayrollBentoTile({
    super.key,
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    this.large = false,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 12,
        vertical: large ? 14 : 11,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(large ? 20 : 16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: large ? 12 : 11,
              fontWeight: FontWeight.w500,
              color: foreground.withValues(alpha: 0.65),
            ),
          ),
          SizedBox(height: large ? 7 : 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: large ? 22 : 14,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
