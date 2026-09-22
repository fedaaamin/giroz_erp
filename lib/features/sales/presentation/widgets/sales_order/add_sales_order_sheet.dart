import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_fields.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_items_section.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_line_item_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<SalesOrder?> showAddSalesOrderSheet(
  BuildContext context, {
  SalesOrder? initial,
}) {
  return showDialog<SalesOrder>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (context) => AddSalesOrderSheet(initial: initial),
  );
}

class AddSalesOrderSheet extends StatefulWidget {
  const AddSalesOrderSheet({super.key, this.initial});

  final SalesOrder? initial;

  @override
  State<AddSalesOrderSheet> createState() => _AddSalesOrderSheetState();
}

class _AddSalesOrderSheetState extends State<AddSalesOrderSheet> {
  String? _customer;
  String? _status = 'Draft';
  String _currency = 'EGP';
  String? _paymentTerms = 'Net 30';
  String? _salesRep;
  DateTime _orderDate = DateTime.now();
  DateTime? _expectedDelivery;
  late final TextEditingController _quotationCtrl;
  late final TextEditingController _notesCtrl;
  late final List<SalesOrderLineItem> _lineItems;
  double _taxPercent = 14;
  double _shippingFee = 250;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _customer = initial?.customerName;
    _status = initial?.status ?? 'Draft';
    _currency = initial?.currency ?? 'EGP';
    _paymentTerms = initial?.paymentTerms ?? 'Net 30';
    _salesRep = initial?.salesRep;
    _orderDate = initial?.orderDate ?? DateTime.now();
    _expectedDelivery = initial?.expectedDelivery;
    _quotationCtrl = TextEditingController(text: initial?.quotationNumber ?? '');
    _notesCtrl = TextEditingController(text: initial?.notes ?? '');
    _lineItems = List<SalesOrderLineItem>.from(initial?.lineItems ?? const []);
    _taxPercent = initial?.taxPercent ?? 14;
    _shippingFee = initial?.shippingFee ?? 250;
  }

  @override
  void dispose() {
    _quotationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _addOrEditItem({int? index}) async {
    final result = await showAddSalesOrderLineItemSheet(
      context: context,
      initial: index == null ? null : _lineItems[index],
      currency: _currency,
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _lineItems.add(result);
      } else {
        _lineItems[index] = result;
      }
    });
  }

  Future<void> _pickDate({required bool expected}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: expected
          ? (_expectedDelivery ?? _orderDate.add(const Duration(days: 7)))
          : _orderDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (expected) {
        _expectedDelivery = picked;
      } else {
        _orderDate = picked;
      }
    });
  }

  void _create() {
    if (_customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).selectCustomer)),
      );
      return;
    }
    final initial = widget.initial;
    final id = initial?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final number = initial?.number ?? 'SO-${id.substring(id.length - 4)}';
    final itemsSubtotal = _lineItems.fold<double>(0, (sum, e) => sum + e.total);
    final taxAmount = itemsSubtotal * (_taxPercent / 100);
    final grandTotal = itemsSubtotal + taxAmount + _shippingFee;
    Navigator.pop(
      context,
      SalesOrder(
        id: id,
        number: number,
        customerName: _customer!,
        amount: grandTotal,
        status: _status ?? 'Draft',
        orderDate: _orderDate,
        quotationNumber: _quotationCtrl.text.trim().isEmpty
            ? null
            : _quotationCtrl.text.trim(),
        currency: _currency,
        salesRep: _salesRep,
        paymentTerms: _paymentTerms,
        expectedDelivery: _expectedDelivery,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        lineItems: List.unmodifiable(_lineItems),
        taxPercent: _taxPercent,
        shippingFee: _shippingFee,
        primaryContact: initial?.primaryContact,
        billingAddress: initial?.billingAddress,
        shippingAddress: initial?.shippingAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF8F9FF);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEdit ? l10n.editOrder : l10n.addNewSalesOrder,
                      style: TextStyle(
                        fontSize: 20,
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
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AddSalesOrderFields(
                      customer: _customer,
                      status: _status,
                      currency: _currency,
                      paymentTerms: _paymentTerms,
                      salesRep: _salesRep,
                      orderDate: _orderDate,
                      expectedDelivery: _expectedDelivery,
                      quotationCtrl: _quotationCtrl,
                      onCustomer: (v) => setState(() => _customer = v),
                      onStatus: (v) => setState(() => _status = v),
                      onCurrency: (v) => setState(() => _currency = v),
                      onPaymentTerms: (v) => setState(() => _paymentTerms = v),
                      onSalesRep: (v) => setState(() => _salesRep = v),
                      onPickOrderDate: () => _pickDate(expected: false),
                      onPickExpected: () => _pickDate(expected: true),
                    ),
                    const SizedBox(height: 16),
                    AddSalesOrderItemsSection(
                      items: _lineItems,
                      currency: _currency,
                      onAdd: () => _addOrEditItem(),
                      onEdit: (i) => _addOrEditItem(index: i),
                      onDelete: (i) => setState(() => _lineItems.removeAt(i)),
                    ),
                    const SizedBox(height: 14),
                    SalesFormLabel(l10n.internalNotes),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: salesFieldDecoration(
                        context,
                        hint: l10n.specialInstructionsHint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SalesActionsRow(
                primaryLabel: _isEdit ? l10n.save : l10n.createOrder,
                secondaryLabel: l10n.cancel,
                primaryFirst: false,
                uppercase: false,
                onPrimary: _create,
                onSecondary: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
