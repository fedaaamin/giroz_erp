import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payslip_models.dart';
import 'package:intl/intl.dart';

class HrPayslipComponentsList extends StatelessWidget {
  const HrPayslipComponentsList({
    super.key,
    required this.items,
    required this.money,
    required this.positive,
  });

  final List<PayslipComponentModel> items;
  final NumberFormat money;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final e in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.name.isEmpty ? '—' : e.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      if ((e.description ?? '').isNotEmpty)
                        Text(
                          e.description!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      if ((e.type ?? '').isNotEmpty)
                        Text(
                          e.type!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5B6472),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  '${positive ? '+' : '-'}${money.format(e.amount ?? 0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: positive
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFC62828),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
