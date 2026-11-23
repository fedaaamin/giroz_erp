import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_app_bar.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/design/return_details_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/design/return_details_bottom_bar.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/buttons/return_details_confirm_button.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_edit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_edit_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';

class ReturnDetailsView extends StatefulWidget {
  const ReturnDetailsView({
    super.key,
    required this.salesReturn,
    this.onHome,
    this.onReturnUpdated,
  });

  final SalesReturn salesReturn;
  final VoidCallback? onHome;
  final ValueChanged<SalesReturn>? onReturnUpdated;

  @override
  State<ReturnDetailsView> createState() => _ReturnDetailsViewState();
}

class _ReturnDetailsViewState extends State<ReturnDetailsView> {
  bool _showAllItems = false;
  bool _confirming = false;
  bool _cancelling = false;
  bool _downloadingPdf = false;
  bool _deleting = false;
  bool _receiving = false;
  bool _savingItem = false;

  SalesReturn get _salesReturn => widget.salesReturn;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirm() async {
    if (_confirming || !_salesReturn.canConfirm) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _confirming = true);
    try {
      final updated = await context.read<ReturnsCubit>().confirm(
        _salesReturn.id,
      );
      if (!mounted) return;
      widget.onReturnUpdated?.call(updated);
      _showMessage(l10n.confirmed);
    } catch (error) {
      if (!mounted) return;
      _showMessage('$error');
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  Future<void> _cancel() async {
    if (_cancelling || !_salesReturn.canCancel) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _cancelling = true);
    try {
      final updated = await context.read<ReturnsCubit>().cancel(
        _salesReturn.id,
      );
      if (!mounted) return;
      widget.onReturnUpdated?.call(updated);
      _showMessage(l10n.cancelled);
    } catch (error) {
      if (!mounted) return;
      _showMessage('$error');
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  Future<void> _receive() async {
    if (_receiving || !_salesReturn.canReceive) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _receiving = true);
    try {
      final updated = await context.read<ReturnsCubit>().receive(
        _salesReturn.id,
      );
      if (!mounted) return;
      widget.onReturnUpdated?.call(updated);
      _showMessage(l10n.receive);
    } catch (error) {
      if (!mounted) return;
      _showMessage('$error');
    } finally {
      if (mounted) setState(() => _receiving = false);
    }
  }

  Future<void> _editItem(ReturnLineItem item) async {
    if (_savingItem || item.id.isEmpty) return;
    final edit = await showReturnLineItemEditSheet(context, item: item);
    if (edit == null || !mounted) return;
    await _saveItem(item.id, edit);
  }

  Future<void> _saveItem(String itemId, ReturnLineItemEdit edit) async {
    setState(() => _savingItem = true);
    try {
      final updated = await context.read<ReturnsCubit>().updateItem(
        returnId: _salesReturn.id,
        itemId: itemId,
        quantity: edit.quantity,
        issueNote: edit.issueNote,
      );
      if (!mounted) return;
      widget.onReturnUpdated?.call(updated);
    } catch (error) {
      if (!mounted) return;
      _showMessage('$error');
    } finally {
      if (mounted) setState(() => _savingItem = false);
    }
  }

  Future<void> _deleteItem(ReturnLineItem item) async {
    if (_savingItem || item.id.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmRemoveItem(l10n);
    if (confirmed != true || !mounted) return;
    setState(() => _savingItem = true);
    try {
      final updated = await context.read<ReturnsCubit>().deleteItem(
        returnId: _salesReturn.id,
        itemId: item.id,
      );
      if (!mounted) return;
      widget.onReturnUpdated?.call(updated);
    } catch (error) {
      if (!mounted) return;
      _showMessage('$error');
    } finally {
      if (mounted) setState(() => _savingItem = false);
    }
  }

  Future<bool?> _confirmRemoveItem(AppLocalizations l10n) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeItem),
        content: Text(l10n.confirmRemoveReturnItem),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.removeItem),
          ),
        ],
      ),
    );
  }

  Future<void> _delete() async {
    if (_deleting || !_salesReturn.canDelete) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmDelete(l10n);
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await context.read<ReturnsCubit>().delete(_salesReturn.id);
      if (!mounted) return;
      _showMessage(l10n.deleteReturn);
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      _showMessage('$error');
    }
  }

  Future<bool?> _confirmDelete(AppLocalizations l10n) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteReturn),
        content: Text(l10n.confirmDeleteReturn),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteReturn),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadPdf() async {
    if (_downloadingPdf) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloadingPdf = true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.pdfDownloadStarted)));
    try {
      final path = await context.read<ReturnsCubit>().downloadPdf(_salesReturn);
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
    final salesReturn = _salesReturn;
    final claims = context.watch<ClaimsCubit>().state;
    final canConfirm =
        salesReturn.canConfirm &&
        SalesClaimAccess.canChangeReturnStatus(claims);
    final canDelete =
        salesReturn.canDelete && SalesClaimAccess.canDeleteReturn(claims);
    final canEditItems = SalesClaimAccess.canEditReturn(claims);
    final canDownloadPdf = SalesClaimAccess.canDownloadReturnPdf(claims);
    final canReceive =
        salesReturn.canReceive &&
        SalesClaimAccess.canChangeReturnStatus(claims);
    final canCancel =
        salesReturn.canCancel && SalesClaimAccess.canChangeReturnStatus(claims);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: canConfirm
            ? ReturnDetailsConfirmButton(
                label: l10n.confirm,
                loading: _confirming,
                onPressed: _confirm,
              )
            : null,
        body: Column(
          children: [
            SalesDetailsAppBar(
              title: l10n.returnDetails,
              showHome: false,
              onHome: widget.onHome,
              homeTooltip: l10n.home,
              actions: [
                if (canDelete)
                  IconButton(
                    tooltip: l10n.deleteReturn,
                    onPressed: _deleting ? null : _delete,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            Expanded(
              child: ReturnDetailsBody(
                salesReturn: salesReturn,
                showAllItems: _showAllItems,
                onToggleItems: () =>
                    setState(() => _showAllItems = !_showAllItems),
                onEditItem: canEditItems ? _editItem : null,
                onDeleteItem: canEditItems ? _deleteItem : null,
              ),
            ),
          ],
        ),
        bottomNavigationBar: ReturnDetailsBottomBar(
          onDownloadPdf: canDownloadPdf ? _downloadPdf : null,
          pdfEnabled: !_downloadingPdf,
          showReceive: canReceive,
          onReceive: _receive,
          receiveEnabled: !_receiving,
          onCancel: canCancel ? _cancel : null,
          cancelLoading: _cancelling,
        ),
      ),
    );
  }
}
