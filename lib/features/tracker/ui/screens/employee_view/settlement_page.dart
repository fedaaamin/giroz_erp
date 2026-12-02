import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/collect_draft.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/return_draft.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/settlement/settlement_labeled_field.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_form_dropdown.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_form_field_deco.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_signal_icon.dart';

class SettlementPage extends StatefulWidget {
  const SettlementPage({super.key, this.endDayAfter = false});

  final bool endDayAfter;

  @override
  State<SettlementPage> createState() => _SettlementPageState();
}

class _SettlementPageState extends State<SettlementPage> {
  final _collects = <CollectDraft>[CollectDraft()];
  final _returns = <ReturnDraft>[ReturnDraft()];
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _collects) {
      c.amount.dispose();
    }
    for (final r in _returns) {
      r.qty.dispose();
    }
    super.dispose();
  }

  double _n(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0;

  double get _collectTotal => _collects.fold(0.0, (a, r) => a + _n(r.amount));

  Future<void> _submit(TrackerL10n l10n, MasterData master, Shift shift) async {
    setState(() => _busy = true);
    final collected = await _postCollections(l10n, shift);
    if (collected && mounted) await _settleDay(l10n, master, shift);
    if (!mounted) return;
    setState(() => _busy = false);
  }

  /// Posts each picked invoice collection; stops at the first failure.
  Future<bool> _postCollections(TrackerL10n l10n, Shift shift) async {
    final cubit = context.read<TrackerSessionCubit>();
    final open = cubit.state.ledger.openInvoices;
    for (final row in _collects) {
      final invoiceId = row.invoiceId;
      final amount = _n(row.amount);
      if (invoiceId == null || amount <= 0) continue;
      final match = open.where((e) => e.invoice.uuid == invoiceId).firstOrNull;
      if (match == null) {
        if (!mounted) return false;
        context.showError(l10n.mustPickInvoice);
        return false;
      }
      if (amount - match.remaining > 0.01) {
        if (!mounted) return false;
        context.showError(
          '${l10n.overCollectable}: ${match.invoice.erpNumber}',
        );
        return false;
      }
      final entry = await cubit.collect(
        method: row.method,
        amount: amount,
        invoiceId: invoiceId,
        customerId: match.invoice.customerId,
        cheque: _chequeFor(row, match.invoice, amount, shift),
        transfer: _transferFor(row, match.invoice, amount, shift),
      );
      if (entry == null) return false;
    }
    return true;
  }

  ChequeReceipt? _chequeFor(
    CollectDraft row,
    FieldDocument invoice,
    double amount,
    Shift shift,
  ) {
    if (row.method != PaymentMethod.cheque) return null;
    return ChequeReceipt(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      shiftId: shift.id,
      customerId: invoice.customerId,
      chequeNumber: 'CH-${invoice.erpNumber}',
      bankName: '—',
      dueDate: DateTime.now().add(const Duration(days: 30)),
      amount: amount,
      photoAttached: false,
    );
  }

  BankTransferDeclaration? _transferFor(
    CollectDraft row,
    FieldDocument invoice,
    double amount,
    Shift shift,
  ) {
    if (row.method != PaymentMethod.bankTransfer) return null;
    return BankTransferDeclaration(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      shiftId: shift.id,
      customerId: invoice.customerId,
      referenceNumber: 'TR-${invoice.erpNumber}',
      declaredAmount: amount,
      matchStatus: MatchStatus.pending,
    );
  }

  List<StockCountLine> _stockCounts(TrackerL10n l10n, MasterData master) {
    final returned = <String, double>{};
    for (final row in _returns) {
      final id = row.productId;
      final quantity = _n(row.qty);
      if (id != null && quantity > 0) {
        returned[id] = (returned[id] ?? 0) + quantity;
      }
    }
    return [
      for (final s in master.stock)
        StockCountLine(
          productId: s.productId,
          expected: s.qtySaleable,
          counted: (s.qtySaleable - (returned[s.productId] ?? 0))
              .clamp(0, 99999)
              .toDouble(),
          reason: (returned[s.productId] ?? 0) > 0 ? l10n.returnsAndDamage : '',
        ),
    ];
  }

  Future<void> _settleDay(
    TrackerL10n l10n,
    MasterData master,
    Shift shift,
  ) async {
    final cubit = context.read<TrackerSessionCubit>();
    final ledger = cubit.state.ledger;
    final hasCheque = _collects.any(
      (r) => r.method == PaymentMethod.cheque && _n(r.amount) > 0,
    );
    final handed = <String>[
      if (hasCheque)
        for (final cheque in ledger.cheques)
          if (!cheque.handed) cheque.id,
    ];
    final safeNow = ledger.safeBalance;
    final settled = await cubit.settle(
      cashDeclared: safeNow > 0 ? safeNow : _collectTotal,
      counts: _stockCounts(l10n, master),
      handedChequeIds: handed,
    );
    if (settled == null || !mounted) return;
    if (widget.endDayAfter) {
      TrackerNavigator.goToTab(context, TrackerTabId.home);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    final shift = session.shift;
    final isAr = l10n.isAr;
    if (master == null || shift == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (shift.settled && shift.cashierConfirmed) {
      return TrackerNestedScaffold(
        title: l10n.collectionDayTitle,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified,
                color: TrackerColors.success,
                size: 64,
              ),
              Text(
                l10n.dayClosed,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                l10n.cashierPosted,
                style: TextStyle(color: TrackerColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    final ledger = context.watch<TrackerSessionCubit>().state.ledger;
    final openInvs = ledger.openInvoices;
    final safeNow = ledger.safeBalance;
    final expected = safeNow;
    final actual = safeNow + _collectTotal;
    final diff = actual - expected;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_forward,
                      color: TrackerColors.primary,
                    ),
                  ),
                  Icon(Icons.person, color: TrackerColors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: TrackerColors.primary,
                      ),
                    ),
                  ),
                  const TrackerSignalIcon(),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    l10n.collectionDayTitle,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: TrackerColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.collectionDayHint,
                    style: TextStyle(color: TrackerColors.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.settlementCollectHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: TrackerColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TrackerCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.payments, color: TrackerColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.collectedAmounts,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: TrackerColors.primary,
                                ),
                              ),
                            ),
                            Text(
                              Money.format(_collectTotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: TrackerColors.success,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        if (openInvs.isEmpty)
                          Text(
                            l10n.noOpenInvoices,
                            style: TextStyle(color: TrackerColors.textMuted),
                          )
                        else
                          for (var i = 0; i < _collects.length; i++) ...[
                            if (i > 0) const SizedBox(height: 14),
                            SettlementLabeledField(
                              label: l10n.collectedAmount,
                              child: TextField(
                                controller: _collects[i].amount,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                onChanged: (_) => setState(() {}),
                                decoration: trackerFormFieldDeco(
                                  Theme.of(context).colorScheme,
                                  Theme.of(context).brightness ==
                                      Brightness.dark,
                                ).copyWith(
                                  prefixText: l10n.currencyPrefix,
                                  suffixIcon: _collects.length > 1
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: TrackerColors.danger,
                                          ),
                                          onPressed: () => setState(() {
                                            _collects[i].amount.dispose();
                                            _collects.removeAt(i);
                                          }),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TrackerFormDropdown<String>(
                              label: l10n.pickInvoiceForCollection,
                              value:
                                  openInvs.any(
                                    (e) =>
                                        e.invoice.uuid ==
                                        _collects[i].invoiceId,
                                  )
                                  ? _collects[i].invoiceId
                                  : null,
                              entries: [
                                for (final row in openInvs)
                                  DropdownMenuEntry(
                                    value: row.invoice.uuid,
                                    label:
                                        '${row.invoice.erpNumber} · ${master.customerOrNull(row.invoice.customerId)?.label(isAr) ?? ''} · ${Money.format(row.remaining)}',
                                  ),
                              ],
                              onSelected: (id) {
                                setState(() {
                                  _collects[i].invoiceId = id;
                                  final match = openInvs
                                      .where((e) => e.invoice.uuid == id)
                                      .firstOrNull;
                                  if (match != null) {
                                    _collects[i].amount.text = match.remaining
                                        .toStringAsFixed(2);
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final m in PaymentMethod.values)
                                  ChoiceChip(
                                    selected: _collects[i].method == m,
                                    label: Text(switch (m) {
                                      PaymentMethod.cash => l10n.cash,
                                      PaymentMethod.cheque => l10n.cheque,
                                      PaymentMethod.bankTransfer =>
                                        l10n.bankTransfer,
                                      PaymentMethod.onAccount => l10n.onAccount,
                                    }),
                                    onSelected: (_) =>
                                        setState(() => _collects[i].method = m),
                                  ),
                              ],
                            ),
                          ],
                        if (openInvs.isNotEmpty)
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => _collects.add(CollectDraft())),
                            icon: const Icon(Icons.add),
                            label: Text(l10n.addCollectionLine),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TrackerCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.assignment_return,
                              color: TrackerColors.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.returnsAndDamage,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        for (var i = 0; i < _returns.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          SettlementLabeledField(
                            label: l10n.qty,
                            child: TextField(
                              controller: _returns[i].qty,
                              keyboardType: TextInputType.number,
                              decoration: trackerFormFieldDeco(
                                Theme.of(context).colorScheme,
                                Theme.of(context).brightness ==
                                    Brightness.dark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TrackerFormDropdown<String>(
                            label: l10n.selectItem,
                            value: _returns[i].productId,
                            entries: [
                              for (final p in master.products)
                                DropdownMenuEntry(
                                  value: p.id,
                                  label: p.label(isAr),
                                ),
                            ],
                            onSelected: (v) =>
                                setState(() => _returns[i].productId = v),
                          ),
                          const SizedBox(height: 8),
                          TrackerFormDropdown<String>(
                            label: l10n.returnReason,
                            value: _returns[i].reason,
                            entries: [
                              DropdownMenuEntry(
                                value: 'damaged',
                                label: l10n.damaged,
                              ),
                              DropdownMenuEntry(
                                value: 'expired',
                                label: l10n.expired,
                              ),
                              DropdownMenuEntry(
                                value: 'customer_refused',
                                label: l10n.customerRefused,
                              ),
                            ],
                            onSelected: (v) => setState(
                              () => _returns[i].reason = v ?? 'damaged',
                            ),
                          ),
                        ],
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _returns.add(ReturnDraft())),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addAnotherItem),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: TrackerColors.fill,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.summarize, color: Colors.white),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.settlementSummary,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _sumRow(l10n.expectedTotal, expected, Colors.white),
                          const Divider(color: Colors.white24),
                          _sumRow(
                            l10n.actualCollected,
                            actual,
                            TrackerColors.successSoft,
                          ),
                          const Divider(color: Colors.white24),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.difference,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Icon(
                                diff.abs() < 0.001
                                    ? Icons.check_circle
                                    : Icons.warning_amber,
                                color: diff.abs() < 0.001
                                    ? TrackerColors.successSoft
                                    : TrackerColors.accent,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                Money.format(diff),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (shift.settled && !shift.cashierConfirmed)
                            Text(
                              l10n.waitingCashier,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          else
                            FilledButton(
                              onPressed: () {
                                if (_busy) return;
                                _submit(l10n, master, shift);
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: TrackerColors.success,
                                minimumSize: const Size.fromHeight(52),
                              ),
                              child: _busy
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.check_circle),
                                        const SizedBox(width: 8),
                                        Text(l10n.settleAndSend),
                                      ],
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sumRow(String k, num v, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(k, style: const TextStyle(color: Colors.white70)),
          ),
          Text(
            Money.format(v),
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
