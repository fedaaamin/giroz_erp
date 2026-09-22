import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_customer_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_header.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/delivery/delivery_details/delivery_date_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/delivery/delivery_details/delivery_info_row.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/delivery/delivery_details/delivery_line_item_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DeliveryDetailsBody extends StatelessWidget {
  const DeliveryDetailsBody({
    super.key,
    required this.delivery,
    required this.status,
    required this.deliveryDate,
    required this.trackingCtrl,
    required this.driverCtrl,
    required this.notesCtrl,
    required this.onPickDate,
    required this.onStatus,
  });

  final Delivery delivery;
  final String status;
  final DateTime deliveryDate;
  final TextEditingController trackingCtrl;
  final TextEditingController driverCtrl;
  final TextEditingController notesCtrl;
  final VoidCallback onPickDate;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SalesDetailsHeader(
          referenceLabel: l10n.reference,
          referenceValue: '#${delivery.number}',
          status: status,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onPickDate,
                borderRadius: BorderRadius.circular(14),
                child: DeliveryDateCard(
                  icon: Icons.local_shipping_outlined,
                  label: l10n.deliveryDate,
                  value: AppDateFormatter.short(deliveryDate, locale: locale),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DeliveryDateCard(
                icon: Icons.event_outlined,
                label: l10n.createdOn,
                value: delivery.createdAt == null
                    ? '—'
                    : AppDateFormatter.short(
                        delivery.createdAt!,
                        locale: locale,
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SalesDetailsCustomerCard(
          name: delivery.customerName,
          subtitle: delivery.phone == null
              ? null
              : Text(
                  delivery.phone!,
                  style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                ),
          children: [
            if (delivery.shippingAddress != null) ...[
              const SizedBox(height: 16),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.45)),
              const SizedBox(height: 12),
              SalesDetailsSectionLabel(l10n.shippingAddress),
              const SizedBox(height: 6),
              Text(
                delivery.shippingAddress!,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? scheme.onSurface
                      : AppColors.onSurface,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        DeliveryInfoRow(
          icon: Icons.receipt_long_outlined,
          label: l10n.orderNumber,
          value: '#${delivery.orderNumber}',
        ),
        const SizedBox(height: 10),
        DeliveryInfoRow(
          icon: Icons.inventory_2_outlined,
          label: l10n.packagesCount,
          value: '${delivery.packagesCount}',
        ),
        if (delivery.carrier != null) ...[
          const SizedBox(height: 10),
          DeliveryInfoRow(
            icon: Icons.airport_shuttle_outlined,
            label: l10n.carrier,
            value: delivery.carrier!,
          ),
        ],
        const SizedBox(height: 16),
        SalesDetailsSectionLabel(l10n.trackingNumber),
        const SizedBox(height: 8),
        TextField(
          controller: trackingCtrl,
          decoration: salesDetailsFieldDeco(context, hint: 'TRK-000000'),
        ),
        const SizedBox(height: 14),
        SalesDetailsSectionLabel(l10n.driverName),
        const SizedBox(height: 8),
        TextField(
          controller: driverCtrl,
          decoration: salesDetailsFieldDeco(context, hint: l10n.driverName),
        ),
        const SizedBox(height: 14),
        SalesDetailsSectionLabel(l10n.status),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: status,
          decoration: salesDetailsFieldDeco(context),
          items: DeliveriesCubit.statuses
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) {
            if (v != null) onStatus(v);
          },
        ),
        const SizedBox(height: 20),
        SalesDetailsSectionLabel(l10n.lineItems),
        const SizedBox(height: 8),
        if (delivery.lineItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.noItemsAddedYet,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          )
        else
          ...List.generate(delivery.lineItems.length, (i) {
            final item = delivery.lineItems[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DeliveryLineItemCard(
                index: i + 1,
                title: item.name,
                subtitle: [
                  if (item.sku != null) item.sku!,
                  '${item.quantity} ${item.unit}',
                ].join(' • '),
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
