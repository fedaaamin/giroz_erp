import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/load_out_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/low_stock_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/move_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/side_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_category_chip.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  String? _cat;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    final isAr = l10n.isAr;
    if (master == null) return const Center(child: CircularProgressIndicator());
    final prices = master.priceLists.first;
    final cats = master.products.map((p) => p.category).toSet().toList();
    final lines = [
      for (final s in master.stock)
        if (_cat == null || master.product(s.productId).category == _cat) s,
    ];
    double expectedOf(String id) {
      final hit = master.load.lines.where((l) => l.productId == id);
      if (hit.isEmpty) return 0;
      return hit.first.qtyExpected;
    }

    final totalQty = master.stock.fold<double>(0, (a, s) => a + s.qtySaleable);
    final totalVal = master.stock.fold<double>(
      0,
      (a, s) => a + s.qtySaleable * prices.priceOf(s.productId),
    );
    final ledger = context.watch<TrackerSessionCubit>().state.ledger;
    final now = DateTime.now();
    final sales = [
      ...ledger.invoices.where(
        (d) =>
            !d.cancelled &&
            d.createdAt.year == now.year &&
            d.createdAt.month == now.month &&
            d.createdAt.day == now.day,
      ),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final soldIds = {
      for (final inv in sales)
        for (final l in inv.lines) l.productId,
    };
    final low = [
      for (final s in lines)
        if (soldIds.contains(s.productId) ||
            (master.load.confirmed &&
                expectedOf(s.productId) > 0 &&
                s.qtySaleable < expectedOf(s.productId)))
          s,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        SideCard(
          accent: TrackerColors.primary,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.vanStockOverview,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.totalValue,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: TrackerColors.textMuted,
                            ),
                          ),
                          Text(
                            Money.format(totalVal),
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: TrackerColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.totalItems,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                        Text(
                          '${AppFormat.qty(totalQty)} ${l10n.cartons}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TrackerPrimaryButton(
                  label: l10n.refillRequest,
                  icon: Icons.add_shopping_cart,
                  onPressed: () =>
                      TrackerNavigator.push(context, const LoadOutPage()),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              TrackerCategoryChip(
                label: l10n.all,
                selected: _cat == null,
                onTap: () => setState(() => _cat = null),
              ),
              for (final c in cats) ...[
                const SizedBox(width: 8),
                TrackerCategoryChip(
                  label: c,
                  selected: _cat == c,
                  onTap: () => setState(() => _cat = c),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.liveStock,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (lines.isEmpty)
          Text('—', style: TextStyle(color: TrackerColors.textMuted))
        else
          for (final s in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TrackerCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            master.product(s.productId).label(false),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${l10n.skuNo}: ${master.product(s.productId).sku}',
                            style: TextStyle(
                              color: TrackerColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppFormat.qty(s.qtySaleable),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: TrackerColors.primary,
                          ),
                        ),
                        Text(
                          l10n.saleable,
                          style: TextStyle(
                            fontSize: 11,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppFormat.qty(s.qtyQuarantine),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: TrackerColors.warning,
                          ),
                        ),
                        Text(
                          l10n.quarantine,
                          style: TextStyle(
                            fontSize: 11,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.lowStockAlerts,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (low.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: TrackerColors.dangerSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 14,
                      color: TrackerColors.danger,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.itemsBadge(low.length),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: TrackerColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (low.isEmpty)
          Text('—', style: TextStyle(color: TrackerColors.textMuted))
        else
          for (final s in low)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LowStockCard(
                product: master.product(s.productId),
                qty: s.qtySaleable,
                expected: expectedOf(s.productId),
                isAr: false,
                l10n: l10n,
              ),
            ),
        const SizedBox(height: 16),
        Text(
          l10n.todayStockMove,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        TrackerCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              if (master.load.confirmed)
                MoveTile(
                  inbound: true,
                  title: l10n.loadedFromWh,
                  subtitle:
                      '${l10n.warehouseGiza} • ${AppFormat.time(master.syncedAt)}',
                  qtyLabel:
                      '+ ${AppFormat.qty(master.load.lines.fold<double>(0, (a, l) => a + l.qtyConfirmed))} ${l10n.cartons}',
                  note: l10n.fullAssortment,
                  last: sales.isEmpty,
                ),
              for (var i = 0; i < sales.take(5).length; i++)
                MoveTile(
                  inbound: false,
                  title: l10n.soldInvoice('#${sales[i].erpNumber}'),
                  subtitle:
                      '${master.customer(sales[i].customerId).label(isAr)} • ${AppFormat.time(sales[i].createdAt)}',
                  qtyLabel:
                      '- ${AppFormat.qty(sales[i].lines.isEmpty ? 1 : sales[i].lines.fold<double>(0, (a, l) => a + l.qty))} ${l10n.cartons}',
                  note: sales[i].lines.isEmpty
                      ? l10n.stock
                      : master.product(sales[i].lines.first.productId).category,
                  last: i == sales.take(5).length - 1,
                ),
              if (!master.load.confirmed && sales.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '—',
                    style: TextStyle(color: TrackerColors.textMuted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
