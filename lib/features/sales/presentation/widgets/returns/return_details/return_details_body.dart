import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/returns_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_customer_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_header.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/return_details/return_date_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/return_details/return_info_row.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/return_details/return_line_item_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ReturnDetailsBody extends StatelessWidget {
  const ReturnDetailsBody({
    super.key,
    required this.salesReturn,
    required this.status,
    required this.returnDate,
    required this.reasonCtrl,
    required this.notesCtrl,
    required this.onPickDate,
    required this.onStatus,
  });

  final SalesReturn salesReturn;
  final String status;
  final DateTime returnDate;
  final TextEditingController reasonCtrl;
  final TextEditingController notesCtrl;
  final VoidCallback onPickDate;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SalesDetailsHeader(
          referenceLabel: l10n.reference,
          referenceValue: '#${salesReturn.number}',
          status: status,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onPickDate,
                borderRadius: BorderRadius.circular(14),
                child: ReturnDateCard(
                  icon: Icons.assignment_return_outlined,
                  label: l10n.returnDate,
                  value: AppDateFormatter.short(returnDate, locale: locale),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ReturnDateCard(
                icon: Icons.event_outlined,
                label: l10n.createdOn,
                value: salesReturn.createdAt == null
                    ? '—'
                    : AppDateFormatter.short(
                        salesReturn.createdAt!,
                        locale: locale,
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SalesDetailsCustomerCard(
          name: salesReturn.customerName,
          subtitle: salesReturn.phone == null
              ? null
              : Text(
                  salesReturn.phone!,
                  style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                ),
          children: [
            const SizedBox(height: 16),
            Divider(color: scheme.outlineVariant.withValues(alpha: 0.45)),
            const SizedBox(height: 14),
            Text(
              l10n.totalAmount,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              money.format(salesReturn.amount),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
            ),
            if (salesReturn.pickupAddress != null) ...[
              const SizedBox(height: 16),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.45)),
              const SizedBox(height: 12),
              SalesDetailsSectionLabel(l10n.pickupAddress),
              const SizedBox(height: 6),
              Text(
                salesReturn.pickupAddress!,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        ReturnInfoRow(
          icon: Icons.receipt_long_outlined,
          label: l10n.orderNumber,
          value: '#${salesReturn.orderNumber}',
        ),
        if (salesReturn.refundMethod != null) ...[
          const SizedBox(height: 10),
          ReturnInfoRow(
            icon: Icons.payments_outlined,
            label: l10n.refundMethod,
            value: salesReturn.refundMethod!,
          ),
        ],
        if (salesReturn.warehouse != null) ...[
          const SizedBox(height: 10),
          ReturnInfoRow(
            icon: Icons.warehouse_outlined,
            label: l10n.warehouse,
            value: salesReturn.warehouse!,
          ),
        ],
        if (salesReturn.approvedBy != null) ...[
          const SizedBox(height: 10),
          ReturnInfoRow(
            icon: Icons.verified_outlined,
            label: l10n.approvedBy,
            value: salesReturn.approvedBy!,
          ),
        ],
        const SizedBox(height: 16),
        SalesDetailsSectionLabel(l10n.status),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: status,
          decoration: salesDetailsFieldDeco(context),
          items: ReturnsCubit.statuses
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) {
            if (v != null) onStatus(v);
          },
        ),
        const SizedBox(height: 16),
        SalesDetailsSectionLabel(l10n.reason),
        const SizedBox(height: 8),
        TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: salesDetailsFieldDeco(context, hint: l10n.reasonHint),
        ),
        const SizedBox(height: 20),
        SalesDetailsSectionLabel(l10n.lineItems),
        const SizedBox(height: 8),
        if (salesReturn.lineItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.noItemsAddedYet,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          )
        else
          ...List.generate(salesReturn.lineItems.length, (i) {
            final item = salesReturn.lineItems[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ReturnLineItemCard(
                index: i + 1,
                title: item.name,
                subtitle: [
                  if (item.sku != null) item.sku!,
                  '${item.quantity} ${item.unit}',
                ].join(' • '),
                amount: money.format(item.total),
              ),
            );
          }),
        const SizedBox(height: 8),
        SalesDetailsSectionLabel(l10n.additionalNotes),
        const SizedBox(height: 8),
        TextField(
          controller: notesCtrl,
          maxLines: 4,
          decoration: salesDetailsFieldDeco(
            context,
            hint: l10n.specialInstructionsHint,
          ),
        ),
      ],
    );
  }
}
