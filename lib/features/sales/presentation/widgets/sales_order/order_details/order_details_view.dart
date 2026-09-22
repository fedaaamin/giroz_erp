import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/data/services/sales_order_pdf_service.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_sheet.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_details_app_bar.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_details_body.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_details_bottom_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsView extends StatefulWidget {
  const OrderDetailsView({
    super.key,
    required this.order,
    this.onHome,
  });

  final SalesOrder order;
  final VoidCallback? onHome;

  @override
  State<OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<OrderDetailsView> {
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
    final updated = await showAddSalesOrderSheet(context, initial: order);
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

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            OrderDetailsAppBar(
              title: l10n.orderDetails,
              onHome: widget.onHome,
              homeTooltip: l10n.home,
            ),
            Expanded(
              child: OrderDetailsBody(
                order: order,
                showAllItems: _showAllItems,
                onToggleItems: () =>
                    setState(() => _showAllItems = !_showAllItems),
              ),
            ),
          ],
        ),
        bottomNavigationBar: OrderDetailsBottomBar(
          onDownloadPdf: _downloadPdf,
          onEdit: _edit,
          onApprove: _approve,
        ),
      ),
    );
  }
}
