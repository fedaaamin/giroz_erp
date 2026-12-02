import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_kpi_tile.dart';

/// Manager KPI tile — same glass / soft tile as employee tracker.
class ManagerKpiTile extends StatelessWidget {
  const ManagerKpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.soft = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    return TrackerKpiTile(
      label: label,
      value: value,
      icon: icon,
      color: color,
      soft: soft,
    );
  }
}
