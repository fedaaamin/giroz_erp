import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/request_status_colors.dart';

/// Shared status pill used by my-request cards (label-based colors).
class RequestStatusChip extends StatelessWidget {
  const RequestStatusChip({
    super.key,
    required this.label,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  final String label;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = RequestStatusColors.fromLabel(label);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: colors.foreground,
        ),
      ),
    );
  }
}
