import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/returns_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

Future<SalesReturn?> showAddReturnSheet(BuildContext context) {
  return showModalBottomSheet<SalesReturn>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => const _AddReturnSheet(),
  );
}

class _AddReturnSheet extends StatefulWidget {
  const _AddReturnSheet();

  @override
  State<_AddReturnSheet> createState() => _AddReturnSheetState();
}

class _AddReturnSheetState extends State<_AddReturnSheet> {
  static const _customers = [
    'Global Logistics Inc.',
    'Starlight Retail Group',
    'Apex Manufacturing',
    'Horizon Tech Solutions',
    'Al Noor Trading',
  ];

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
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);
    final dateFmt = DateFormat.yMMMd();

    InputDecoration fieldDeco({String? hint}) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        );

    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            text.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: scheme.onSurfaceVariant,
            ),
          ),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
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
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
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
                label(l10n.customerName),
                DropdownButtonFormField<String>(
                  initialValue: _customer,
                  decoration: fieldDeco(hint: l10n.selectCustomer),
                  items: _customers
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _customer = v),
                ),
                const SizedBox(height: 14),
                label(l10n.orderNumber),
                TextField(
                  controller: _orderCtrl,
                  decoration: fieldDeco(hint: 'SO-2001'),
                ),
                const SizedBox(height: 14),
                label(l10n.totalAmount),
                TextField(
                  controller: _amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: fieldDeco(hint: '0.00'),
                ),
                const SizedBox(height: 14),
                label(l10n.returnDate),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: fieldDeco(),
                    child: Text(dateFmt.format(_returnDate)),
                  ),
                ),
                const SizedBox(height: 14),
                label(l10n.status),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: fieldDeco(),
                  items: ReturnsCubit.statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: 14),
                label(l10n.reason),
                TextField(
                  controller: _reasonCtrl,
                  maxLines: 3,
                  decoration: fieldDeco(hint: l10n.reasonHint),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _save,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(l10n.saveReturn.toUpperCase()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: isDark
                                ? scheme.surfaceContainerHigh
                                : const Color(0xFFE9E7EF),
                            foregroundColor: scheme.onSurface,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(l10n.discard.toUpperCase()),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
