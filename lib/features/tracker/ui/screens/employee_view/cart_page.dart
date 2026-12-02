import 'package:giroz_erp/features/tracker/ui/screens/employee_view/barcode_scan_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/invoice_draft_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/cart/cart_fill_last_order_button.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/cart/catalog_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_category_chip.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_signal_icon.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _search = TextEditingController();
  final _qty = <String, int>{};
  String? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _ensureCustomer(MasterData master) {
    final session = context.read<TrackerSessionCubit>().state;
    final customerId =
        session.cart.customerId ??
        session.activeVisit?.customerId ??
        (master.journey.isEmpty ? null : master.journey.first.customerId);
    if (customerId != null && session.cart.customerId == null) {
      context.read<TrackerSessionCubit>().setCart(
        session.cart.copyWith(customerId: customerId),
      );
    }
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
    final customer = cart.customerId == null
        ? null
        : master.customer(cart.customerId!);
    final isAr = l10n.isAr;
    final q = _search.text.trim();
    final cats = master.products.map((p) => p.category).toSet().toList();
    final products = master.products.where((p) {
      final matchQ =
          q.isEmpty ||
          p.name.contains(q) ||
          p.nameEn.toLowerCase().contains(q.toLowerCase()) ||
          p.barcode.contains(q) ||
          p.sku.contains(q) ||
          p.category.contains(q);
      final matchC = _category == null || p.category == _category;
      return matchQ && matchC;
    }).toList();
    final list = customer != null
        ? master.priceList(customer.priceListId)
        : (master.priceLists.isEmpty ? null : master.priceLists.first);
    if (list == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: TrackerColors.border),
                    ),
                    child: Icon(
                      Icons.person,
                      size: 18,
                      color: TrackerColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.appName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: TrackerColors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        TrackerNavigator.push(context, const BarcodeScanPage()),
                    icon: Icon(
                      Icons.qr_code_scanner,
                      color: TrackerColors.primary,
                    ),
                  ),
                  const TrackerSignalIcon(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.searchProductHint,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        TrackerCategoryChip(
                          label: l10n.all,
                          selected: _category == null,
                          onTap: () => setState(() => _category = null),
                        ),
                        for (final c in cats) ...[
                          const SizedBox(width: 8),
                          TrackerCategoryChip(
                            label: c,
                            selected: _category == c,
                            onTap: () => setState(() => _category = c),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  if (customer != null) const CartFillLastOrderButton(),
                  for (final p in products)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CatalogCard(
                        product: p,
                        price: list.priceOf(p.id),
                        available: master.stockOf(p.id),
                        expected: master.load.lines
                            .where((l) => l.productId == p.id)
                            .fold(0.0, (a, l) => a + l.qtyExpected),
                        qty: _qty[p.id] ?? 0,
                        promo:
                            customer != null &&
                            master.promotions.any(
                              (pr) =>
                                  customer.promoIds.contains(pr.id) &&
                                  pr.detail.contains(p.sku),
                            ),
                        isAr: isAr,
                        l10n: l10n,
                        onQty: (n) =>
                            setState(() => _qty[p.id] = n < 0 ? 0 : n.round()),
                        onAdd: () {
                          _ensureCustomer(master);
                          final add = (_qty[p.id] ?? 0).toDouble();
                          if (add < 1) {
                            context.read<TrackerSessionCubit>().addLine(
                              p,
                              list,
                              qty: 0,
                            );
                            return;
                          }
                          final inCart = cart.lines
                              .where((l) => l.productId == p.id)
                              .fold(0.0, (a, l) => a + l.qtyBase);
                          if (inCart + add > master.stockOf(p.id)) {
                            context.showError(l10n.overStock);
                            return;
                          }
                          context.read<TrackerSessionCubit>().addLine(
                            p,
                            list,
                            qty: add,
                          );
                          setState(() => _qty[p.id] = 0);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: TrackerColors.card,
        elevation: 8,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.subtotal,
                        style: TextStyle(
                          fontSize: 12,
                          color: TrackerColors.textMuted,
                        ),
                      ),
                    ),
                    Text(
                      Money.format(cart.gross),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                if (cart.discount > 0)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.discount,
                          style: TextStyle(
                            fontSize: 12,
                            color: TrackerColors.primary,
                          ),
                        ),
                      ),
                      Text(
                        '-${Money.format(cart.discount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: TrackerColors.primary,
                        ),
                      ),
                    ],
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.vat,
                        style: TextStyle(
                          fontSize: 12,
                          color: TrackerColors.textMuted,
                        ),
                      ),
                    ),
                    Text(
                      Money.format(cart.vat),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.totalInclTax,
                        style: TextStyle(color: TrackerColors.textMuted),
                      ),
                    ),
                    Text(
                      Money.format(cart.total),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: TrackerColors.primary,
                      ),
                    ),
                  ],
                ),
                if (cart.promoLabel != null || cart.discount > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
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
                            '${l10n.promoApplied} (-${Money.format(cart.discount)})',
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
                const SizedBox(height: 8),
                TrackerPrimaryButton(
                  label: l10n.issueInvoice(cart.lines.length),
                  icon: Icons.receipt_long,
                  onPressed: () {
                    _ensureCustomer(master);
                    TrackerNavigator.push(context, const InvoiceDraftPage());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
