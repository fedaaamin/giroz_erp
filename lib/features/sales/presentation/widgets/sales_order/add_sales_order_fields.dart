import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_date_button.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AddSalesOrderFields extends StatelessWidget {
  const AddSalesOrderFields({
    super.key,
    required this.customer,
    required this.status,
    required this.currency,
    required this.paymentTerms,
    required this.salesRep,
    required this.orderDate,
    required this.expectedDelivery,
    required this.quotationCtrl,
    required this.onCustomer,
    required this.onStatus,
    required this.onCurrency,
    required this.onPaymentTerms,
    required this.onSalesRep,
    required this.onPickOrderDate,
    required this.onPickExpected,
  });

  final String? customer;
  final String? status;
  final String currency;
  final String? paymentTerms;
  final String? salesRep;
  final DateTime orderDate;
  final DateTime? expectedDelivery;
  final TextEditingController quotationCtrl;
  final ValueChanged<String?> onCustomer;
  final ValueChanged<String?> onStatus;
  final ValueChanged<String> onCurrency;
  final ValueChanged<String?> onPaymentTerms;
  final ValueChanged<String?> onSalesRep;
  final VoidCallback onPickOrderDate;
  final VoidCallback onPickExpected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFmt = DateFormat.yMMMd();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesDropdownField<String?>(
          label: l10n.selectCustomer,
          value: customer,
          hint: l10n.selectCustomerHint,
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(l10n.selectCustomerHint),
            ),
            ...OrdersCubit.customers.map(
              (e) => DropdownMenuItem(value: e, child: Text(e)),
            ),
          ],
          onChanged: onCustomer,
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.quotationNumberOptional),
        TextField(
          controller: quotationCtrl,
          decoration: salesFieldDecoration(context, hint: 'e.g. QTN-8826'),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SalesDateButton(
                title: l10n.orderDate,
                label: dateFmt.format(orderDate),
                onTap: onPickOrderDate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SalesDateButton(
                title: l10n.expectedDelivery,
                label: expectedDelivery == null
                    ? '—'
                    : dateFmt.format(expectedDelivery!),
                onTap: onPickExpected,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SalesDropdownField<String?>(
                label: l10n.status,
                value: status,
                hint: l10n.status,
                items: OrdersCubit.statuses
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: onStatus,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SalesDropdownField<String>(
                label: l10n.salesOrderCurrency,
                value: currency,
                hint: l10n.salesOrderCurrency,
                items: OrdersCubit.currencies
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) onCurrency(v);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String?>(
          label: l10n.paymentTerms,
          value: paymentTerms,
          hint: l10n.paymentTerms,
          items: OrdersCubit.paymentTerms
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onPaymentTerms,
        ),
        const SizedBox(height: 14),
        SalesDropdownField<String?>(
          label: l10n.associatedBy,
          value: salesRep,
          hint: l10n.selectRepresentative,
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(l10n.selectRepresentative),
            ),
            ...OrdersCubit.salesReps.map(
              (e) => DropdownMenuItem(value: e, child: Text(e)),
            ),
          ],
          onChanged: onSalesRep,
        ),
      ],
    );
  }
}
