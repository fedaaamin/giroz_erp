import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_status_badge.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_status_style.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ReturnCardHeader extends StatelessWidget {
  const ReturnCardHeader({
    super.key,
    required this.salesReturn,
    required this.status,
    required this.money,
  });

  final SalesReturn salesReturn;
  final SalesDocumentStatusStyle status;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                      '#${salesReturn.number}',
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
                    label: salesReturn.status,
                    style: status,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                salesReturn.customerName,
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              l10n.totalAmount.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              money.format(salesReturn.amount),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
