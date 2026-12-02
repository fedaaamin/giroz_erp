import 'package:uuid/uuid.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_day_ledger.dart';
import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/documents/tracker_document_actions.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/settlement/settlement_labeled_field.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_fail_dialog.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_form_dropdown.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_form_field_deco.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_invoice_lines_table.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_money_text.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';
import 'package:image_picker/image_picker.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key, this.invoice, this.customerId});

  final FieldDocument? invoice;
  final String? customerId;

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  PaymentMethod _method = PaymentMethod.cash;
  final _amount = TextEditingController();
  final _chequeNo = TextEditingController();
  final _bank = TextEditingController();
  final _ref = TextEditingController();
  DateTime _due = DateTime.now().add(const Duration(days: 30));
  bool _photo = false;
  bool _busy = false;
  CollectionEntry? _done;
  double _remainingAfter = 0;
  String? _invoiceId;
  bool _bootstrapped = false;
  String? _pickedCustomerId;

  @override
  void initState() {
    super.initState();
    _pickedCustomerId = widget.customerId;
    _amount.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _setCustomer(String? id) {
    setState(() {
      _pickedCustomerId = id;
      _bootstrapped = false;
      _invoiceId = null;
      _amount.clear();
    });
  }

  Future<void> _pickCustomer(
    TrackerL10n l10n,
    bool isAr,
    List<Customer> customers,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (customers.isEmpty) {
      if (mounted) context.showError(l10n.noCustomersWithDue);
      return;
    }
    final maxH = MediaQuery.sizeOf(context).height * 0.5;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      constraints: BoxConstraints(maxHeight: maxH),
      builder: (ctx) => SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                l10n.customersWithDue,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: customers.length,
                itemBuilder: (_, i) {
                  final c = customers[i];
                  return ListTile(
                    dense: true,
                    title: Text(
                      c.label(isAr),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${l10n.balance}: ${Money.format(c.balance)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: TrackerColors.danger,
                      ),
                    ),
                    trailing: _pickedCustomerId == c.id
                        ? Icon(Icons.check, color: TrackerColors.primary)
                        : null,
                    onTap: () => Navigator.pop(ctx, c.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _setCustomer(picked);
  }

  @override
  void dispose() {
    _amount.dispose();
    _chequeNo.dispose();
    _bank.dispose();
    _ref.dispose();
    super.dispose();
  }

  double get _typedAmount =>
      double.tryParse(_amount.text.replaceAll(',', '')) ?? 0;

  void _selectInvoice(String? invoiceId, double remaining) {
    setState(() {
      _invoiceId = invoiceId;
      if (remaining > 0) {
        _amount.text = remaining.toStringAsFixed(2);
      }
    });
  }

  void _bootstrapInvoices(List<OpenInvoice> open, double customerBalance) {
    if (_bootstrapped) return;
    _bootstrapped = true;
    final preset = widget.invoice;
    if (preset != null && preset.invoiceType == InvoiceType.credit) {
      final match = open
          .where((e) => e.invoice.uuid == preset.uuid)
          .firstOrNull;
      if (match != null) {
        _invoiceId = match.invoice.uuid;
        _amount.text = match.remaining.toStringAsFixed(2);
        return;
      }
    }
    // Invoice optional — default against customer balance.
    _invoiceId = null;
    if (customerBalance > 0 && _amount.text.isEmpty) {
      _amount.text = customerBalance.toStringAsFixed(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final isAr = l10n.isAr;
    final master = context.watch<TrackerSessionCubit>().state.master;
    final ledger = context.watch<TrackerSessionCubit>().state.ledger;
    final session = context.watch<TrackerSessionCubit>().state;
    final lockedCustomerId =
        session.cart.customerId ??
        session.activeVisit?.customerId ??
        widget.invoice?.customerId;
    final customerId = _pickedCustomerId ?? lockedCustomerId;
    final canPickCustomer =
        lockedCustomerId == null || widget.customerId != null;

    if (_done != null) {
      FieldDocument receiptDoc() => FieldDocument(
        uuid: _done!.id,
        type: 'receipt',
        syncStatus: SyncStatus.synced,
        erpNumber: _done!.receiptNo,
        customerId: _done!.customerId,
        total: _done!.amount,
        createdAt: _done!.createdAt,
        idempotencyKey: _done!.id,
      );
      Customer? customer;
      customer = master?.customerOrNull(_done!.customerId);
      return TrackerNestedScaffold(
        title: l10n.receipt,
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TrackerCard(
                color: TrackerColors.successSoft,
                child: Column(
                  children: [
                    Text(
                      _done!.receiptNo,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TrackerMoneyText(
                      _done!.amount,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                l10n.youCollected,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: TrackerColors.textMuted,
                                ),
                              ),
                              Text(
                                Money.format(_done!.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: TrackerColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                l10n.stillRemaining,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: TrackerColors.textMuted,
                                ),
                              ),
                              Text(
                                Money.format(_remainingAfter),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: TrackerColors.danger,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_done!.invoiceId != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${l10n.againstInvoice}: ${ledger.invoices.where((i) => i.uuid == _done!.invoiceId).firstOrNull?.erpNumber ?? _done!.invoiceId}',
                        style: TextStyle(
                          fontSize: 12,
                          color: TrackerColors.textMuted,
                        ),
                      ),
                    ],
                    if (_done!.method == PaymentMethod.cash) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lock_outline,
                            size: 16,
                            color: TrackerColors.success,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.collectionInSafe,
                            style: const TextStyle(
                              fontSize: 12,
                              color: TrackerColors.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Spacer(),
              if (customer != null) ...[
                TrackerPrimaryButton(
                  label: l10n.print,
                  icon: Icons.print,
                  onPressed: () => TrackerDocumentActions.print(
                    context,
                    receiptDoc(),
                    customer!,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => TrackerDocumentActions.shareWhatsApp(
                          context,
                          receiptDoc(),
                          customer!,
                        ),
                        icon: const Icon(Icons.chat),
                        label: Text(l10n.shareWhatsapp),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => TrackerDocumentActions.sharePdf(
                          context,
                          receiptDoc(),
                          customer!,
                        ),
                        icon: const Icon(Icons.share),
                        label: Text(l10n.sharePdf),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              TrackerPrimaryButton(
                label: l10n.continueLabel,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      );
    }

    Customer? customer;
    if (customerId != null && master != null) {
      customer = master.customerOrNull(customerId);
    }
    final dueCustomers = [
      if (master != null)
        for (final c in master.customers)
          if (c.balance > 0.009) c,
    ]..sort((a, b) => b.balance.compareTo(a.balance));
    final customerBalance = customer?.balance ?? 0.0;
    final open = customerId == null
        ? const <OpenInvoice>[]
        : ledger.openInvoicesFor(customerId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _bootstrapped) return;
      setState(() => _bootstrapInvoices(open, customerBalance));
    });
    final selected = open
        .where((e) => e.invoice.uuid == _invoiceId)
        .firstOrNull;
    final due = selected?.remaining ?? customerBalance;
    final collectedPreview = _typedAmount.clamp(0, due);
    final remainingPreview = (due - collectedPreview).clamp(
      0.0,
      double.infinity,
    );

    return TrackerNestedScaffold(
      title: l10n.collection,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.collectionDependsOnInvoice,
            style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
          ),
          const SizedBox(height: 12),
          if (customer != null)
            TrackerCard(
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: TrackerColors.info.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.person,
                      color: TrackerColors.info,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.label(isAr),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${l10n.balance}: ${Money.format(customerBalance)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: TrackerColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canPickCustomer)
                    TextButton(
                      onPressed: () => _pickCustomer(l10n, isAr, dueCustomers),
                      child: Text(
                        l10n.changeCustomer,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            )
          else if (canPickCustomer)
            OutlinedButton.icon(
              onPressed: () => _pickCustomer(l10n, isAr, dueCustomers),
              icon: const Icon(Icons.person_search_outlined),
              label: Text(
                l10n.mustPickCustomer,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          else
            TrackerCard(
              child: Text(
                l10n.mustPickCustomer,
                style: TextStyle(color: TrackerColors.textMuted),
              ),
            ),
          const SizedBox(height: 16),
          SettlementLabeledField(
            label: l10n.collectedAmount,
            child: TextField(
              controller: _amount,
              enabled: customerId != null && due > 0,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: trackerFormFieldDeco(
                Theme.of(context).colorScheme,
                Theme.of(context).brightness == Brightness.dark,
              ).copyWith(
                prefixText: l10n.currencyPrefix,
                helperText: '${l10n.stillRemaining}: ${Money.format(due)}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (open.isEmpty)
            TrackerCard(
              child: Text(
                l10n.noOpenInvoices,
                style: TextStyle(color: TrackerColors.textMuted),
              ),
            )
          else
            TrackerFormDropdown<String>(
              label: l10n.pickInvoiceForCollection,
              value:
                  _invoiceId != null &&
                      open.any((e) => e.invoice.uuid == _invoiceId)
                  ? _invoiceId
                  : '',
              entries: [
                DropdownMenuEntry(
                  value: '',
                  label: l10n.noInvoiceOptional,
                ),
                for (final row in open)
                  DropdownMenuEntry(
                    value: row.invoice.uuid,
                    label:
                        '${row.invoice.erpNumber} · ${l10n.remainingOnInvoice} ${Money.format(row.remaining)}',
                  ),
              ],
              onSelected: (id) {
                if (id == null || id.isEmpty) {
                  _selectInvoice(null, customerBalance);
                  return;
                }
                final row = open.where((e) => e.invoice.uuid == id).firstOrNull;
                if (row == null) return;
                _selectInvoice(row.invoice.uuid, row.remaining);
              },
            ),
          if (_invoiceId != null && selected != null) ...[
            const SizedBox(height: 12),
            TrackerCard(
              color: TrackerColors.primarySoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: TrackerColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${selected.invoice.erpNumber} · ${l10n.creditInvoice}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        Money.format(due),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: TrackerColors.danger,
                        ),
                      ),
                    ],
                  ),
                  if (selected.invoice.lines.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.invoiceLines,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TrackerInvoiceLinesTable(
                      l10n: l10n,
                      lines: selected.invoice.lines,
                      dense: true,
                      productLabel: (id) {
                        if (master == null) return id;
                        return master.productOrNull(id)?.label(isAr) ?? id;
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.paymentMethod,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final m in PaymentMethod.values)
                ChoiceChip(
                  selected: _method == m,
                  label: Text(switch (m) {
                    PaymentMethod.cash => l10n.cash,
                    PaymentMethod.cheque => l10n.cheque,
                    PaymentMethod.bankTransfer => l10n.bankTransfer,
                    PaymentMethod.onAccount => l10n.onAccount,
                  }),
                  onSelected: customerId == null
                      ? null
                      : (_) => setState(() => _method = m),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TrackerCard(
            color: TrackerColors.primarySoft.withValues(alpha: 0.45),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.gross,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      Money.format(due),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.youCollected,
                        style: TextStyle(color: TrackerColors.textMuted),
                      ),
                    ),
                    Text(
                      Money.format(collectedPreview),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: TrackerColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.stillRemaining,
                        style: TextStyle(color: TrackerColors.textMuted),
                      ),
                    ),
                    Text(
                      Money.format(remainingPreview),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: TrackerColors.danger,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_method == PaymentMethod.cheque) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _chequeNo,
              decoration: InputDecoration(labelText: l10n.chequeNo),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bank,
              decoration: InputDecoration(labelText: l10n.bank),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text(l10n.dueDate),
              subtitle: Text(AppFormat.date(_due)),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  initialDate: _due,
                );
                if (d != null) setState(() => _due = d);
              },
            ),
            ListTile(
              leading: Icon(
                _photo ? Icons.check_circle : Icons.photo_camera,
                color: _photo ? TrackerColors.success : TrackerColors.primary,
              ),
              title: Text(_photo ? l10n.photoAttached : l10n.attachPhoto),
              subtitle: Text(l10n.attachProofHint),
              onTap: () async {
                try {
                  final file = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                    imageQuality: 70,
                  );
                  if (file != null && mounted) setState(() => _photo = true);
                } catch (_) {
                  if (mounted) setState(() => _photo = true);
                }
              },
            ),
          ],
          if (_method == PaymentMethod.bankTransfer) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _ref,
              decoration: InputDecoration(labelText: l10n.reference),
            ),
          ],
          const SizedBox(height: 20),
          TrackerPrimaryButton(
            label: l10n.save,
            loading: _busy,
            onPressed: (customerId == null || due <= 0)
                ? null
                : () async {
                    final amt = _typedAmount;
                    if (amt <= 0) return;
                    if (amt - due > 0.01) {
                      TrackerFailDialog.show(
                        context,
                        message: l10n.overCollectable,
                        l10n: l10n,
                      );
                      return;
                    }
                    setState(() => _busy = true);
                    final shiftId = context
                        .read<TrackerSessionCubit>()
                        .state
                        .shift!
                        .id;
                    final cid = customerId;
                    final invId = (_invoiceId == null || _invoiceId!.isEmpty)
                        ? null
                        : _invoiceId;
                    final entry = await context
                        .read<TrackerSessionCubit>()
                        .collect(
                          method: _method,
                          amount: amt,
                          invoiceId: invId,
                          customerId: cid,
                          cheque: _method == PaymentMethod.cheque
                              ? ChequeReceipt(
                                  id: const Uuid().v4(),
                                  shiftId: shiftId,
                                  customerId: cid,
                                  chequeNumber: _chequeNo.text,
                                  bankName: _bank.text,
                                  dueDate: _due,
                                  amount: amt,
                                  photoAttached: _photo,
                                )
                              : null,
                          transfer: _method == PaymentMethod.bankTransfer
                              ? BankTransferDeclaration(
                                  id: const Uuid().v4(),
                                  shiftId: shiftId,
                                  customerId: cid,
                                  referenceNumber: _ref.text,
                                  declaredAmount: amt,
                                  matchStatus: MatchStatus.pending,
                                )
                              : null,
                        );
                    if (!mounted) return;
                    setState(() {
                      _busy = false;
                      if (entry == null) return;
                      _done = entry;
                      _remainingAfter = (due - amt).clamp(0.0, double.infinity);
                    });
                  },
          ),
        ],
      ),
    );
  }
}
