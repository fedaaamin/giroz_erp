import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiCycleMetric extends StatelessWidget {
  const ManagerKpiCycleMetric({
    super.key,
    required this.label,
    required this.value,
    required this.background,
    required this.border,
    required this.labelColor,
    required this.valueColor,
  });

  final String label;
  final int? value;
  final Color background;
  final Color border;
  final Color labelColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.0,
              fontWeight: FontWeight.w800,
              color: labelColor.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value == null ? l10n.notAvailable : '$value',
            maxLines: 1,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
