import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';
import 'package:intl/intl.dart';

class LeadMoveGroupHeader extends StatelessWidget {
  const LeadMoveGroupHeader({super.key, required this.entry});

  final LeadStageTimeLine entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        '${entry.fromDisplay} → ${entry.toDisplay}  •  ${DateFormat('dd MMM yyyy').format(entry.movedAt)}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
