import 'package:flutter/material.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_meta_cell.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/return_card_header.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/return_card_status.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ReturnCard extends StatelessWidget {
  const ReturnCard({
    super.key,
    required this.salesReturn,
    this.onTap,
  });

  final SalesReturn salesReturn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');
    final status = returnCardStatusStyle(salesReturn.status, isDark);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerLow : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReturnCardHeader(
                salesReturn: salesReturn,
                status: status,
                money: money,
              ),
              const SizedBox(height: 18),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.25),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SalesDocumentMetaCell(
                      label: l10n.returnDate,
                      value: AppDateFormatter.short(
                        salesReturn.returnDate,
                        locale: locale,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SalesDocumentMetaCell(
                      label: l10n.orderNumber,
                      value: '#${salesReturn.orderNumber}',
                      emphasize: true,
                    ),
                  ),
                ],
              ),
              if (salesReturn.reason != null &&
                  salesReturn.reason!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  '${l10n.reason}: ${salesReturn.reason}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
