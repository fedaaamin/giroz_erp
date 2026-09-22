import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_status_badge.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_status_style.dart';

class DeliveryCardHeader extends StatelessWidget {
  const DeliveryCardHeader({
    super.key,
    required this.delivery,
    required this.status,
  });

  final Delivery delivery;
  final SalesDocumentStatusStyle status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '#${delivery.number}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SalesDocumentStatusBadge(
                    label: delivery.status,
                    style: status,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                delivery.customerName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Icon(
          Icons.local_shipping_rounded,
          color: AppColors.secondary.withValues(alpha: 0.7),
        ),
      ],
    );
  }
}
