import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/details/request_detail_status_badge.dart';

class RequestDetailsSummaryCard extends StatelessWidget {
  const RequestDetailsSummaryCard({
    super.key,
    required this.request,
    required this.status,
  });

  final EmployeeRequest request;
  final HrRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.requestTypeName ?? 'Request',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              RequestDetailStatusBadge(status: status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '#RQ-${request.id ?? '—'}',
            style: TextStyle(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
