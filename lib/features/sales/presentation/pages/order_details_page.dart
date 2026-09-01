
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_state.dart';
import 'package:giroz_erp/features/sales/data/services/sales_order_pdf_service.dart';
import '../widgets/sales_order/add_sales_order_sheet.dart';
import '../widgets/sales_order/order_details/order_bento_tile.dart';
import '../widgets/sales_order/order_details/order_customer_card.dart';
import '../widgets/sales_order/order_details/order_financial_summary.dart';
import '../widgets/sales_order/order_details/order_line_item_card.dart';
import '../widgets/sales_order/order_details/order_secondary_action.dart';
import '../widgets/sales_order/order_details/order_status_visual.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({
    super.key,
    required this.orderId,
    this.onHome,
  });

  final String orderId;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<OrdersCubit, OrdersListState>(
      builder: (context, state) {
        final matches = state.items.where((e) => e.id == orderId);
        final order = matches.isEmpty ? null : matches.first;
        if (order == null) {
          return AppScaffoldBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text(l10n.orderDetails),
                backgroundColor: Colors.transparent,
              ),
              body: Center(child: Text(l10n.noResults)),
            ),
          );
        }

        return _OrderDetailsView(
          order: order,
          onHome: onHome,
        );
      },
    );
  }
}

class _OrderDetailsView extends StatefulWidget {
  const _OrderDetailsView({
    required this.order,
    this.onHome,
  });

  final SalesOrder order;
  final VoidCallback? onHome;

  @override
  State<_OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<_OrderDetailsView> {
  bool _showAllItems = false;

  SalesOrder get order => widget.order;

  Future<void> _approve() async {
    final l10n = AppLocalizations.of(context);
    if (order.status == 'Confirmed') {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.orderAlreadyConfirmed)));
      return;
    }
    await context.read<OrdersCubit>().update(
          order.copyWith(status: 'Confirmed'),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.orderApproved)));
  }

  Future<void> _edit() async {
    final l10n = AppLocalizations.of(context);
    final updated = await showAddSalesOrderSheet(
      context,
      initial: order,
    );
    if (updated == null || !mounted) return;
    await context.read<OrdersCubit>().update(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.orderUpdated)));
  }

  Future<void> _downloadPdf() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.pdfDownloadStarted)));
    try {
      final path = await const SalesOrderPdfService().downloadAndOpen(order);
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.pdfSavedTo(path))));
    } catch (e) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.pdfDownloadFailed}: $e')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');
    final status = OrderStatusVisual.fromStatus(order.status, isDark);
    final items = order.lineItems;
    final hasLines = items.isNotEmpty;
    final visibleCount = (!_showAllItems && items.length > 3) ? 3 : items.length;
    final total = hasLines ? order.grandTotal : order.amount;
    final units = hasLines ? order.purchasedUnits : 0;
    final subtotal = hasLines ? order.itemsSubtotal : 0.0;
    final taxAmount = hasLines ? order.taxAmount : 0.0;
    final shipping = hasLines ? order.shippingFee : 0.0;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: (isDark ? scheme.surface : const Color(0xFFF8F9FF))
                      .withValues(alpha: 0.85),
                  border: Border(
                    bottom: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.secondary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.orderDetails,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? scheme.onSurface
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.home,
                      onPressed: () {
                        if (widget.onHome != null) {
                          Navigator.of(context).pop();
                          widget.onHome!();
                        } else {
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        }
                      },
                      icon: Icon(
                        Icons.home_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.orderReference.toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '#${order.number}',
                              style: const TextStyle(
                                fontSize: 24,
                                height: 32 / 24,
                                letterSpacing: -0.4,
                                fontWeight: FontWeight.w800,
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: status.bg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(status.icon, size: 16, color: status.fg),
                            const SizedBox(width: 4),
                            Text(
                              order.status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: status.fg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      OrderBentoTile(
                        icon: Icons.calendar_today_outlined,
                        label: l10n.orderDate,
                        value: AppDateFormatter.short(
                          order.orderDate,
                          locale: locale,
                        ),
                      ),
                      OrderBentoTile(
                        icon: Icons.payments_outlined,
                        label: l10n.totalAmount,
                        value: '${money.format(total)} ${order.currency}',
                      ),
                      OrderBentoTile(
                        icon: Icons.shopping_bag_outlined,
                        label: l10n.purchasedItems,
                        value: l10n.unitsCount(units),
                      ),
                      OrderBentoTile(
                        icon: Icons.person_search_outlined,
                        label: l10n.salesPerson,
                        value: order.salesRep ?? '—',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OrderCustomerCard(order: order),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l10n.lineItems} (${items.length})',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      if (items.isNotEmpty)
                        TextButton(
                          onPressed: items.length <= 3
                              ? null
                              : () => setState(
                                    () => _showAllItems = !_showAllItems,
                                  ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.secondary,
                            disabledForegroundColor: AppColors.secondary,
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          child: Text(
                            _showAllItems && items.length > 3
                                ? l10n.showLess
                                : l10n.viewAll,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.noItemsAddedYet,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    )
                  else
                    ...List.generate(visibleCount, (index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: OrderLineItemCard(
                          index: index + 1,
                          item: item,
                        ),
                      );
                    }),
                  const SizedBox(height: 12),
                  OrderFinancialSummary(
                    subtotal: subtotal,
                    taxPercent: order.taxPercent,
                    taxAmount: taxAmount,
                    shipping: shipping,
                    total: total,
                    currency: order.currency,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Material(
          color: isDark ? scheme.surface : Colors.white,
          elevation: 12,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OrderSecondaryAction(
                          icon: Icons.picture_as_pdf_outlined,
                          label: l10n.downloadPdf,
                          onTap: _downloadPdf,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OrderSecondaryAction(
                          icon: Icons.edit_outlined,
                          label: l10n.editOrder,
                          onTap: _edit,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _approve,
                      icon: const Icon(Icons.verified_rounded),
                      label: Text(
                        l10n.approveAndConfirm,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
