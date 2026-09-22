import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/returns_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AddReturnFields extends StatelessWidget {
  const AddReturnFields({
    super.key,
    required this.customers,
    required this.returnDate,
    required this.status,
    required this.customer,
    required this.orderCtrl,
    required this.amountCtrl,
    required this.reasonCtrl,
    required this.onPickDate,
    required this.onCustomer,
    required this.onStatus,
  });

  static const defaultCustomers = [
    'Global Logistics Inc.',
    'Starlight Retail Group',
    'Apex Manufacturing',
    'Horizon Tech Solutions',
    'Al Noor Trading',
  ];

  final List<String> customers;
  final DateTime returnDate;
  final String status;
  final String? customer;
  final TextEditingController orderCtrl;
  final TextEditingController amountCtrl;
  final TextEditingController reasonCtrl;
  final VoidCallback onPickDate;
  final ValueChanged<String?> onCustomer;
  final ValueChanged<String?> onStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFmt = DateFormat.yMMMd();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(l10n.customerName),
        DropdownButtonFormField<String>(
          initialValue: customer,
          decoration: salesFieldDecoration(context, hint: l10n.selectCustomer),
          items: customers
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: onCustomer,
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.orderNumber),
        TextField(
          controller: orderCtrl,
          decoration: salesFieldDecoration(context, hint: 'SO-2001'),
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.totalAmount),
        TextField(
          controller: amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: salesFieldDecoration(context, hint: '0.00'),
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.returnDate),
        InkWell(
          onTap: onPickDate,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: salesFieldDecoration(context),
            child: Text(dateFmt.format(returnDate)),
          ),
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.status),
        DropdownButtonFormField<String>(
          initialValue: status,
          decoration: salesFieldDecoration(context),
          items: ReturnsCubit.statuses
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: onStatus,
        ),
        const SizedBox(height: 14),
        SalesFormLabel(l10n.reason),
        TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: salesFieldDecoration(context, hint: l10n.reasonHint),
        ),
      ],
    );
  }
}
