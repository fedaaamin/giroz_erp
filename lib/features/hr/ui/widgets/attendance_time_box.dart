import 'package:flutter/material.dart';

class HrAttendanceTimeBox extends StatelessWidget {
  const HrAttendanceTimeBox({
    super.key,
    required this.label,
    required this.time,
    required this.background,
    required this.border,
    required this.labelColor,
    required this.timeColor,
    this.status,
    this.dashed = false,
    this.muted = false,
  });

  final String label;
  final String time;
  final Color background;
  final Color border;
  final Color labelColor;
  final Color timeColor;
  final String? status;
  final bool dashed;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final statusText = (status ?? '').trim();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
              color: labelColor.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                color: timeColor,
              ),
            ),
          ),
          if (statusText.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              statusText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: muted ? labelColor.withValues(alpha: 0.55) : labelColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
