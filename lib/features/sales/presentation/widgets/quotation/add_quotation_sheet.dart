import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/add_quotation_fields.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/add_quotation_notes_field.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/add_quotation_items_section.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_line_item_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<Quotation?> showAddQuotationSheet(
  BuildContext context, {
  QuotationLeadPrefill? leadPrefill,
}) {
  return showModalBottomSheet<Quotation>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => AddQuotationSheet(leadPrefill: leadPrefill),
  );
}

class AddQuotationSheet extends StatefulWidget {
  const AddQuotationSheet({super.key, this.leadPrefill});

  final QuotationLeadPrefill? leadPrefill;

  @override
  State<AddQuotationSheet> createState() => _AddQuotationSheetState();
}

class _AddQuotationSheetState extends State<AddQuotationSheet> {
  DateTime _startDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 14));
  String _currency = 'EGP';
  String _status = 'Draft';
  String? _customer;
  String? _lead;
  String? _associatedBy;
  String? _paymentTerm;
  final _notesCtrl = TextEditingController();
  final List<SalesOrderLineItem> _items = [];

  List<String> get _customerOptions {
    final set = <String>{...QuotationsCubit.customers};
    final customer = _customer;
    if (customer != null && customer.trim().isNotEmpty) {
      set.add(customer.trim());
    }
    return set.toList()..sort();
  }

  List<String> get _userOptions {
    final set = <String>{...QuotationsCubit.users};
    final user = _associatedBy;
    if (user != null && user.trim().isNotEmpty) {
      set.add(user.trim());
    }
    return set.toList()..sort();
  }

  double get _total => _items.fold<double>(0, (sum, item) => sum + item.total);

  @override
  void initState() {
    super.initState();
    _applyPrefill(widget.leadPrefill);
  }

  void _applyPrefill(QuotationLeadPrefill? prefill) {
    if (prefill == null) return;
    if (prefill.customerName.trim().isNotEmpty) {
      _customer = prefill.customerName.trim();
    }
    if (prefill.leadName.trim().isNotEmpty) {
      _lead = prefill.leadName.trim();
    }
    if (prefill.associatedBy?.trim().isNotEmpty ?? false) {
      _associatedBy = prefill.associatedBy!.trim();
    }
    final amount = prefill.estimatedAmount;
    if (amount != null && amount > 0) {
      _items.add(
        SalesOrderLineItem(
          name: 'Estimated value',
          quantity: 1,
          unit: 'EA',
          unitPrice: amount,
        ),
      );
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _startDate : _expiryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _startDate = picked;
      } else {
        _expiryDate = picked;
      }
    });
  }

  Future<void> _editItem({int? index}) async {
    final item = await showAddSalesOrderLineItemSheet(
      context: context,
      currency: _currency,
      initial: index == null ? null : _items[index],
    );
    if (item == null || !mounted) return;
    setState(() {
      if (index == null) {
        _items.add(item);
      } else {
        _items[index] = item;
      }
    });
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    if (_customer == null || _customer!.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.selectCustomerHint)));
      return;
    }
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    Navigator.pop(
      context,
      Quotation(
        id: 'q_$id',
        number: 'QTN-${id.substring(id.length - 4)}',
        customerName: _customer!,
        amount: _total,
        status: _status,
        createdAt: _startDate,
        expiryDate: _expiryDate,
        currency: _currency,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        associatedBy: _associatedBy,
        leadName: _lead,
        paymentTerm: _paymentTerm,
        lineItems: List<SalesOrderLineItem>.from(_items),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              children: [
                const SalesSheetHandle(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.addNewQuotation,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: isDark ? scheme.onSurface : AppColors.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AddQuotationFields(
                  startDate: _startDate,
                  expiryDate: _expiryDate,
                  currency: _currency,
                  status: _status,
                  customer: _customer,
                  lead: _lead,
                  associatedBy: _associatedBy,
                  paymentTerm: _paymentTerm,
                  customerOptions: _customerOptions,
                  userOptions: _userOptions,
                  onPickStart: () => _pickDate(start: true),
                  onPickExpiry: () => _pickDate(start: false),
                  onCurrency: (v) => setState(() => _currency = v),
                  onStatus: (v) => setState(() => _status = v),
                  onCustomer: (v) => setState(() => _customer = v),
                  onLead: (v) => setState(() => _lead = v),
                  onAssociatedBy: (v) => setState(() => _associatedBy = v),
                  onPaymentTerm: (v) => setState(() => _paymentTerm = v),
                ),
                const SizedBox(height: 20),
                Divider(color: scheme.outlineVariant.withValues(alpha: 0.35)),
                const SizedBox(height: 12),
                AddQuotationItemsSection(
                  items: _items,
                  currency: _currency,
                  total: _total,
                  onAdd: () => _editItem(),
                  onEdit: (i) => _editItem(index: i),
                  onDelete: (i) => setState(() => _items.removeAt(i)),
                ),
                const SizedBox(height: 14),
                AddQuotationNotesField(controller: _notesCtrl),
                const SizedBox(height: 20),
                SalesActionsRow(
                  primaryLabel: l10n.saveQuotation,
                  secondaryLabel: l10n.discard,
                  onPrimary: _save,
                  onSecondary: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
