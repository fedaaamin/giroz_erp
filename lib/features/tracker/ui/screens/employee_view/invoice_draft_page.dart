import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/invoice_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/cart/catalog_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/cart/draft_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/cart/pay_chip.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class InvoiceDraftPage extends StatefulWidget {
  const InvoiceDraftPage({super.key});

  @override
  State<InvoiceDraftPage> createState() => _InvoiceDraftPageState();
}

class _InvoiceDraftPageState extends State<InvoiceDraftPage> {
  bool _busy = false;
  ApprovalRequest? _waiting;

  Future<void> _confirm(TrackerL10n l10n) async {
    if (context.read<TrackerSessionCubit>().state.cart.lines.every(
      (l) => l.qty <= 0,
    )) {
      if (mounted) context.showError(l10n.emptyCart);
      return;
    }
    setState(() => _busy = true);
    final cubit = context.read<TrackerSessionCubit>();
    final result = await cubit.postInvoice(cubit.newIdempotencyKey());
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == null) return;
    if (result.needsApproval != null) {
      setState(() => _waiting = result.needsApproval);
      return;
    }
    final document = result.document;
    if (document == null) return;
    TrackerNavigator.push(context, InvoiceResultPage(document: document));
  }

  Future<void> _pickCustomer(MasterData master, bool isAr, Cart cart) async {
    final ids = {for (final s in master.journey) s.customerId};
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final id in ids)
            ListTile(
              leading: Icon(Icons.storefront, color: TrackerColors.primary),
              title: Text(
                master.customerOrNull(id)?.label(isAr) ?? id,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => Navigator.pop(ctx, id),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    context.read<TrackerSessionCubit>().setCart(
      cart.copyWith(customerId: picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    if (master == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final cart = session.cart;
    final isAr = l10n.isAr;
    final customerHits = cart.customerId == null
        ? const <Customer>[]
        : master.customers.where((c) => c.id == cart.customerId);
    final customer = customerHits.isEmpty ? null : customerHits.first;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: TrackerColors.border),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.arrow_forward,
                        color: TrackerColors.primary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.addNewInvoice,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: TrackerColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (_waiting != null) ...[
                    TrackerCard(
                      color: TrackerColors.warningSoft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.waitingSupervisor,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            _waiting!.summary,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  DraftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.customer,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickCustomer(master, isAr, cart),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: TrackerColors.border),
                              borderRadius: BorderRadius.circular(8),
                              color: TrackerColors.card,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.storefront,
                                  color: TrackerColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    customer?.label(isAr) ?? '—',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_drop_down,
                                  color: TrackerColors.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.products,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: TrackerColors.primary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.addProduct),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (cart.lines.isEmpty)
                    Text(
                      l10n.emptyCart,
                      style: TextStyle(color: TrackerColors.textMuted),
                    )
                  else
                    for (var i = 0; i < cart.lines.length; i++)
                      if (master.products.any(
                        (p) => p.id == cart.lines[i].productId,
                      ))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CatalogCard(
                            product: master.product(cart.lines[i].productId),
                            price: cart.lines[i].unitPrice,
                            available: master.stockOf(cart.lines[i].productId),
                            expected: master.load.lines
                                .where(
                                  (l) => l.productId == cart.lines[i].productId,
                                )
                                .fold(0.0, (a, l) => a + l.qtyExpected),
                            qty: cart.lines[i].qty,
                            promo: cart.lines[i].promoApplied,
                            isAr: isAr,
                            l10n: l10n,
                            lineTotal: cart.lines[i].lineTotal,
                            onDelete: () => context
                                .read<TrackerSessionCubit>()
                                .removeLine(i),
                            onQty: (n) {
                              final line = cart.lines[i];
                              final next = n < 0 ? 0.0 : n.toDouble();
                              if (next * line.factorToBase >
                                  master.stockOf(line.productId)) {
                                context.showError(l10n.overStock);
                                return;
                              }
                              context.read<TrackerSessionCubit>().updateLine(
                                i,
                                line.copyWith(qty: next),
                              );
                            },
                          ),
                        ),
                  const SizedBox(height: 8),
                  DraftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.paymentMethod,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: PayChip(
                                selected: cart.invoiceType == InvoiceType.cash,
                                icon: Icons.payments,
                                label: l10n.cash,
                                onTap: () =>
                                    context.read<TrackerSessionCubit>().setCart(
                                      cart.copyWith(
                                        invoiceType: InvoiceType.cash,
                                      ),
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: PayChip(
                                selected:
                                    cart.invoiceType == InvoiceType.credit,
                                icon: Icons.credit_card,
                                label: l10n.credit,
                                onTap: () =>
                                    context.read<TrackerSessionCubit>().setCart(
                                      cart.copyWith(
                                        invoiceType: InvoiceType.credit,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  DraftCard(
                    accent: TrackerColors.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.invoiceSummary,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: TrackerColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _kv(l10n.products, cart.lines.length, money: false),
                        _kv(l10n.subtotal, cart.gross),
                        if (cart.discount > 0)
                          _kv(l10n.discount, -cart.discount),
                        if (cart.promoLabel != null || cart.discount > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.local_offer,
                                  size: 14,
                                  color: TrackerColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    cart.promoLabel ?? l10n.promoApplied,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: TrackerColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        _kv(l10n.net, cart.net),
                        _kv(l10n.taxPct(_taxPct(cart)), cart.vat),
                        const Divider(),
                        _kv(l10n.totalInclTax, cart.total, bold: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.showError(l10n.confirmFirst),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.picture_as_pdf, size: 18),
                                const SizedBox(width: 6),
                                Text(l10n.downloadPdf),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.showError(l10n.confirmFirst),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.share, size: 18),
                                const SizedBox(width: 6),
                                Text(l10n.shareWhatsapp),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TrackerPrimaryButton(
                    label: l10n.confirmPrint,
                    icon: Icons.print,
                    loading: _busy,
                    onPressed: () => _confirm(l10n),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _taxPct(Cart cart) {
    if (cart.lines.isEmpty) return '0';
    final rate = cart.lines.first.vatRate * 100;
    return rate == rate.roundToDouble()
        ? rate.round().toString()
        : rate.toStringAsFixed(0);
  }

  Widget _kv(String k, num v, {bool bold = false, bool money = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: bold ? TrackerColors.primary : TrackerColors.textMuted,
              ),
            ),
          ),
          Text(
            money ? Money.format(v) : AppFormat.qty(v),
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontSize: bold ? 20 : 14,
              color: bold ? TrackerColors.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
