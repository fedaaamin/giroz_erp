import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/invoice_result_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/cart/swap_draft.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_invoice_lines_table.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class ReplacementPage extends StatefulWidget {
  const ReplacementPage({super.key});

  @override
  State<ReplacementPage> createState() => _ReplacementPageState();
}

class _ReplacementPageState extends State<ReplacementPage> {
  String? _invoiceId;
  final _swaps = <SwapDraft>[SwapDraft()];
  bool _busy = false;

  List<FieldDocument> _customerInvoices() {
    final session = context.read<TrackerSessionCubit>().state;
    final ledger = context.read<TrackerSessionCubit>().state.ledger;
    final customerId =
        session.activeVisit?.customerId ?? session.cart.customerId;
    final all = ledger.invoices;
    return [
      for (final d in all)
        if (!d.cancelled &&
            d.lines.isNotEmpty &&
            (customerId == null || d.customerId == customerId))
          d,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  FieldDocument? _selected(List<FieldDocument> invs) =>
      invs.where((d) => d.uuid == _invoiceId).firstOrNull ??
      (invs.isEmpty ? null : invs.first);

  double _outUnit(FieldDocument inv, String productId) {
    final line = inv.lines.where((l) => l.productId == productId).firstOrNull;
    return line?.unitPrice ?? 0;
  }

  double _inUnit(MasterData master, String customerId, String productId) {
    final customer = master.customerOrNull(customerId);
    final priceList = customer == null
        ? null
        : master.priceListOrNull(customer.priceListId);
    final fallback = master.priceLists.isEmpty ? null : master.priceLists.first;
    return (priceList ?? fallback)?.priceOf(productId) ?? 0;
  }

  String _productLabel(MasterData master, String productId, bool isAr) {
    return master.productOrNull(productId)?.label(isAr) ?? productId;
  }

  Future<void> _save(TrackerL10n l10n, FieldDocument inv) async {
    final swaps = <ReplacementSwap>[
      for (final s in _swaps)
        if (s.outProductId != null && s.inProductId != null && s.qty > 0)
          ReplacementSwap(
            outProductId: s.outProductId!,
            inProductId: s.inProductId!,
            qty: s.qty,
          ),
    ];
    if (swaps.isEmpty) {
      context.showError(l10n.addSwapLine);
      return;
    }
    setState(() => _busy = true);
    final updated = await context.read<TrackerSessionCubit>().postReplacement(
      invoiceUuid: inv.uuid,
      swaps: swaps,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (updated == null) return;
    context.showOk('${l10n.sameInvoiceNote} · ${updated.erpNumber}');
    TrackerNavigator.push(context, InvoiceResultPage(document: updated));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final isAr = l10n.isAr;
    final master = context.watch<TrackerSessionCubit>().state.master;
    context.watch<TrackerSessionCubit>().state.ledger;
    if (master == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final invoices = _customerInvoices();
    if (_invoiceId == null && invoices.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _invoiceId == null) {
          setState(() => _invoiceId = invoices.first.uuid);
        }
      });
    }
    final inv = _selected(invoices);
    final outIds = inv?.lines.map((l) => l.productId).toSet() ?? {};
    var priceDiff = 0.0;
    // Live preview: apply swaps in place so old + new don't both show.
    final previewLines = inv == null
        ? const <CartLine>[]
        : List<CartLine>.from(inv.lines);
    if (inv != null) {
      for (final s in _swaps) {
        if (s.outProductId == null || s.inProductId == null || s.qty <= 0) {
          continue;
        }
        priceDiff +=
            (_inUnit(master, inv.customerId, s.inProductId!) -
                _outUnit(inv, s.outProductId!)) *
            s.qty;
        final outIdx = previewLines.indexWhere(
          (l) => l.productId == s.outProductId,
        );
        if (outIdx < 0) continue;
        final outLine = previewLines[outIdx];
        final qty = s.qty.clamp(0.0, outLine.qtyBase).toDouble();
        if (qty <= 0) continue;
        final inUnit = _inUnit(master, inv.customerId, s.inProductId!);
        String uom;
        uom =
            master.productOrNull(s.inProductId!)?.baseUom.code ??
            outLine.uomCode;
        final newIn = CartLine(
          productId: s.inProductId!,
          uomCode: uom,
          qty: qty,
          unitPrice: inUnit,
          discountPct: 0,
          vatRate: outLine.vatRate,
          factorToBase: 1,
        );
        final leftQty = outLine.qty - qty / outLine.factorToBase;
        final existingIn = previewLines.indexWhere(
          (l) => l.productId == s.inProductId,
        );
        if (leftQty <= 0.001) {
          if (existingIn >= 0 && existingIn != outIdx) {
            previewLines.removeAt(outIdx);
            final idx = existingIn > outIdx ? existingIn - 1 : existingIn;
            final cur = previewLines[idx];
            previewLines[idx] = cur.copyWith(
              qty: cur.qty + qty / cur.factorToBase,
            );
          } else {
            previewLines[outIdx] = newIn;
          }
        } else {
          previewLines[outIdx] = outLine.copyWith(qty: leftQty);
          if (existingIn >= 0) {
            final cur = previewLines[existingIn];
            previewLines[existingIn] = cur.copyWith(
              qty: cur.qty + qty / cur.factorToBase,
            );
          } else {
            previewLines.insert(outIdx + 1, newIn);
          }
        }
      }
    }
    final newTotal = (inv?.total ?? 0) + priceDiff;

    return TrackerNestedScaffold(
      title: l10n.replacement,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TrackerCard(
            color: TrackerColors.warningSoft,
            child: Text(
              l10n.replacementHint,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.sameInvoiceNote,
            style: TextStyle(
              fontSize: 12,
              color: TrackerColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (invoices.isEmpty)
            TrackerCard(
              child: Text(
                l10n.noOpenInvoices,
                style: const TextStyle(color: TrackerColors.danger),
              ),
            )
          else ...[
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: invoices.any((d) => d.uuid == _invoiceId)
                  ? _invoiceId
                  : invoices.first.uuid,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.replaceFromInvoice,
                prefixIcon: const Icon(Icons.receipt_long),
              ),
              items: [
                for (final d in invoices)
                  DropdownMenuItem(
                    value: d.uuid,
                    child: Text(
                      '${d.erpNumber} · ${Money.format(d.total)} · ${d.lines.length} ${l10n.syncProducts}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
              onChanged: (id) => setState(() {
                _invoiceId = id;
                for (final s in _swaps) {
                  s.outProductId = null;
                }
              }),
            ),
            if (inv == null || inv.lines.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  l10n.noInvoiceLines,
                  style: const TextStyle(color: TrackerColors.danger),
                ),
              )
            else ...[
              const SizedBox(height: 12),
              Text(
                l10n.inventorySold,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              TrackerCard(
                child: TrackerInvoiceLinesTable(
                  l10n: l10n,
                  lines: previewLines,
                  productLabel: (id) => _productLabel(master, id, isAr),
                ),
              ),
              const Divider(height: 24),
              for (var i = 0; i < _swaps.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                TrackerCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${l10n.replacement} ${i + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (_swaps.length > 1)
                            IconButton(
                              onPressed: () =>
                                  setState(() => _swaps.removeAt(i)),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: TrackerColors.danger,
                              ),
                            ),
                        ],
                      ),
                      DropdownButtonFormField<String>(
                        // ignore: deprecated_member_use
                        value: outIds.contains(_swaps[i].outProductId)
                            ? _swaps[i].outProductId
                            : null,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.replaceOutItem,
                        ),
                        items: [
                          for (final line in inv.lines)
                            DropdownMenuItem(
                              value: line.productId,
                              child: Text(
                                '${_productLabel(master, line.productId, isAr)} · ${l10n.qtyOfProduct(AppFormat.qty(line.qtyBase))} · ${Money.format(line.unitPrice)}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() {
                          _swaps[i].outProductId = v;
                          // Default: replace whole line so old + new don't both stay.
                          final line = inv.lines
                              .where((l) => l.productId == v)
                              .firstOrNull;
                          if (line != null) _swaps[i].qty = line.qtyBase;
                        }),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        // ignore: deprecated_member_use
                        value:
                            master.products.any(
                              (p) =>
                                  p.id == _swaps[i].inProductId &&
                                  p.id != _swaps[i].outProductId,
                            )
                            ? _swaps[i].inProductId
                            : null,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.replaceInItem,
                        ),
                        items: [
                          for (final p in master.products)
                            if (p.id != _swaps[i].outProductId)
                              DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${p.label(isAr)} · ${Money.format(_inUnit(master, inv.customerId, p.id))} · ${l10n.inStock(l10n.qtyWithUnit(AppFormat.qty(master.stockOf(p.id))))}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                        ],
                        onChanged: (v) =>
                            setState(() => _swaps[i].inProductId = v),
                      ),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (_) {
                          final maxQty =
                              inv.lines
                                  .where(
                                    (l) =>
                                        l.productId == _swaps[i].outProductId,
                                  )
                                  .firstOrNull
                                  ?.qtyBase ??
                              999.0;
                          return Row(
                            children: [
                              IconButton(
                                onPressed: () => setState(
                                  () => _swaps[i].qty = (_swaps[i].qty - 1)
                                      .clamp(0.0, maxQty)
                                      .toDouble(),
                                ),
                                icon: const Icon(Icons.remove),
                              ),
                              Text(
                                l10n.swapQtyLabel(AppFormat.qty(_swaps[i].qty)),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              IconButton(
                                onPressed: () => setState(
                                  () => _swaps[i].qty = (_swaps[i].qty + 1)
                                      .clamp(0.0, maxQty)
                                      .toDouble(),
                                ),
                                icon: const Icon(Icons.add),
                              ),
                              const Spacer(),
                              if (_swaps[i].outProductId != null &&
                                  _swaps[i].inProductId != null)
                                Text(
                                  Money.format(
                                    (_inUnit(
                                              master,
                                              inv.customerId,
                                              _swaps[i].inProductId!,
                                            ) -
                                            _outUnit(
                                              inv,
                                              _swaps[i].outProductId!,
                                            )) *
                                        _swaps[i].qty,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: TrackerColors.accent,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
              TextButton.icon(
                onPressed: () => setState(() => _swaps.add(SwapDraft())),
                icon: const Icon(Icons.add),
                label: Text(l10n.addSwapLine),
              ),
              const SizedBox(height: 12),
              TrackerCard(
                color: TrackerColors.primarySoft,
                child: Column(
                  children: [
                    _kv(l10n.invoices, Money.format(inv.total)),
                    const Divider(),
                    _kv(
                      l10n.priceDiff,
                      Money.format(priceDiff),
                      valueColor: priceDiff >= 0
                          ? TrackerColors.danger
                          : TrackerColors.success,
                    ),
                    const Divider(),
                    _kv(
                      l10n.invoiceSummary,
                      Money.format(newTotal),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TrackerPrimaryButton(
                label: l10n.confirmReplacement,
                loading: _busy,
                icon: Icons.swap_horiz,
                onPressed: () => _save(l10n, inv),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {Color? valueColor, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          Text(
            v,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontSize: bold ? 18 : 15,
            ),
          ),
        ],
      ),
    );
  }
}
