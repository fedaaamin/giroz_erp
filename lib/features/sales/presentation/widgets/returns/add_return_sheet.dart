import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/add_return_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<SalesReturn?> showAddReturnSheet(BuildContext context) {
  return showModalBottomSheet<SalesReturn>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => const AddReturnSheet(),
  );
}

class AddReturnSheet extends StatefulWidget {
  const AddReturnSheet({super.key});

  @override
  State<AddReturnSheet> createState() => _AddReturnSheetState();
}

class _AddReturnSheetState extends State<AddReturnSheet> {
  DateTime _returnDate = DateTime.now();
  String _status = 'Pending';
  String? _customer;
  final _orderCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _orderCtrl.dispose();
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _returnDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _returnDate = picked);
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    if (_customer == null || _customer!.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.selectCustomerHint)));
      return;
    }
    final order = _orderCtrl.text.trim();
    if (order.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.orderNumberRequired)));
      return;
    }
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.amountRequired)));
      return;
    }
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    Navigator.pop(
      context,
      SalesReturn(
        id: 'rt_$id',
        number: 'RT-${id.substring(id.length - 4)}',
        orderNumber: order.replaceFirst('#', ''),
        customerName: _customer!,
        amount: amount,
        status: _status,
        returnDate: _returnDate,
        reason: _reasonCtrl.text.trim().isEmpty
            ? null
            : _reasonCtrl.text.trim(),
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
            maxWidth: 560,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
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
                        l10n.addNewReturn,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? scheme.onSurface : AppColors.onSurface,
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
                AddReturnFields(
                  customers: AddReturnFields.defaultCustomers,
                  returnDate: _returnDate,
                  status: _status,
                  customer: _customer,
                  orderCtrl: _orderCtrl,
                  amountCtrl: _amountCtrl,
                  reasonCtrl: _reasonCtrl,
                  onPickDate: _pickDate,
                  onCustomer: (v) => setState(() => _customer = v),
                  onStatus: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 24),
                SalesActionsRow(
                  primaryLabel: l10n.saveReturn,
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
