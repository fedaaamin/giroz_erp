import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';

class HrProfileEmployeeBadges extends StatelessWidget {
  const HrProfileEmployeeBadges({
    super.key,
    required this.employeeId,
    required this.position,
    required this.scheme,
  });

  final String employeeId;
  final String position;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(

        color: const Color(0xFFDBE1FF),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        position.mock(context),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF004AC6),
        ),
      ),
    );
  }
}
