import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_app_bar.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_bottom_actions.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';

class OrderDetailsView extends StatefulWidget {
  const OrderDetailsView({
    super.key,
    required this.order,
    this.onHome,
    this.onOrderUpdated,
  });

  final SalesOrder order;
  final VoidCallback? onHome;
  final ValueChanged<SalesOrder>? onOrderUpdated;

  @override
  State<OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<OrderDetailsView> {
  bool _showAllItems = false;
  bool _confirming = false;
  bool _cancelling = false;
  bool _downloadingPdf = false;
  bool _deleting = false;

  SalesOrder get _order => widget.order;

  Future<void> _confirm() async {
    if (_confirming || !_order.canConfirm) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _confirming = true);
    try {
      final cubit = context.read<OrdersCubit>();
      await cubit.confirm(_order.id);
      final updated = await cubit.fetchDetail(_order.id, updateList: false);
      if (!mounted) return;
      widget.onOrderUpdated?.call(updated);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.orderApproved)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  Future<void> _cancel() async {
    if (_cancelling || !_order.canCancel) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _cancelling = true);
    try {
      final updated = await context.read<OrdersCubit>().cancel(_order.id);
      if (!mounted) return;
      if (updated != null) widget.onOrderUpdated?.call(updated);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.cancelled)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  Future<void> _edit() async {
    if (!_order.canEdit) return;
    final l10n = AppLocalizations.of(context);
    final updated = await showAddSalesOrderSheet(context, initial: _order);
    if (updated == null || !mounted) return;
    try {
      await context.read<OrdersCubit>().update(updated);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
      return;
    }
    if (!mounted) return;
    SalesOrder synced = updated;
    try {
      synced = await context.read<OrdersCubit>().fetchDetail(updated.id);
    } catch (_) {}
    if (!mounted) return;
    widget.onOrderUpdated?.call(synced);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.orderUpdated)));
  }

  Future<void> _delete() async {
    if (!_order.canDelete || _deleting) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteOrder),
        content: Text(l10n.confirmDeleteOrder),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteOrder),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await context.read<OrdersCubit>().delete(_order.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.deleteOrder)));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _downloadPdf() async {
    if (_downloadingPdf || !_order.canDownloadPdf) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloadingPdf = true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.pdfDownloadStarted)));
    try {
      final path = await context.read<OrdersCubit>().downloadPdf(_order);
      if (!mounted) return;
      final result = await OpenFilex.open(path, type: 'application/pdf');
      if (!mounted) return;
      if (result.type == ResultType.fileNotFound ||
          result.type == ResultType.permissionDenied ||
          result.type == ResultType.error) {
        throw StateError(result.message);
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.pdfSavedTo(path))));
    } catch (error) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.pdfDownloadFailed}: $error')),
        );
    } finally {
      if (mounted) setState(() => _downloadingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final claims = context.watch<ClaimsCubit>().state;
    final canEdit = _order.canEdit && SalesClaimAccess.canEditOrder(claims);
    final canDelete =
        _order.canDelete && SalesClaimAccess.canDeleteOrder(claims);
    final canConfirm =
        _order.canConfirm && SalesClaimAccess.canConfirmOrder(claims);
    final canCancel =
        _order.canCancel && SalesClaimAccess.canCancelOrder(claims);
    final canDownloadPdf = _order.canDownloadPdf &&
        SalesClaimAccess.canDownloadOrderPdf(claims);
    final showBottomBar = canDownloadPdf || canCancel;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: canConfirm
            ? FloatingActionButton.extended(
                heroTag: null,
                onPressed: _confirming ? null : _confirm,
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                elevation: 8,
                icon: _confirming
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(l10n.confirm),
              )
            : null,
        body: Column(
          children: [
            SalesDetailsAppBar(
              title: l10n.orderDetails,
              showHome: false,
              actions: [
                if (canEdit)
                  IconButton(
                    tooltip: l10n.editOrder,
                    onPressed: _edit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                if (canDelete)
                  IconButton(
                    tooltip: l10n.deleteOrder,
                    onPressed: _deleting ? null : _delete,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            Expanded(
              child: OrderDetailsBody(
                order: _order,
                showAllItems: _showAllItems,
                onToggleItems: () =>
                    setState(() => _showAllItems = !_showAllItems),
              ),
            ),
          ],
        ),
        bottomNavigationBar: showBottomBar
            ? OrderDetailsBottomActions(
                onDownloadPdf: canDownloadPdf ? _downloadPdf : null,
                pdfEnabled: !_downloadingPdf,
                onCancel: canCancel ? _cancel : null,
                cancelLoading: _cancelling,
              )
            : null,
      ),
    );
  }
}
