import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/document/sales_document_status_badge.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card/quotation_card_status.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreatedDeliveryHeader extends StatelessWidget {
  const CreatedDeliveryHeader({super.key, required this.delivery});

  final Delivery delivery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusStyle = quotationCardStatusStyle(
      isDark: isDark,
      severity: delivery.statusSeverity,
      label: delivery.status,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.reference.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '#${delivery.number}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
              if (delivery.orderNumber.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${l10n.orderReference}: ${delivery.orderNumber}',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
        if (delivery.status.trim().isNotEmpty)
          SalesDocumentStatusBadge(
            label: delivery.status,
            style: statusStyle,
            glowShadow: true,
          ),
      ],
    );
  }
}
