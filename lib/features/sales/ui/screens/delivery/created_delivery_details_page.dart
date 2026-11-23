import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery_create_result.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_app_bar.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/created_details/created_delivery_confirm_button.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/created_details/created_delivery_details_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_bottom_actions.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';

class CreatedDeliveryDetailsPage extends StatefulWidget {
  const CreatedDeliveryDetailsPage({
    super.key,
    required this.delivery,
    this.cubit,
  });

  final Delivery delivery;
  final DeliveriesCubit? cubit;

  @override
  State<CreatedDeliveryDetailsPage> createState() =>
      _CreatedDeliveryDetailsPageState();
}

class _CreatedDeliveryDetailsPageState
    extends State<CreatedDeliveryDetailsPage> {
  late Delivery _delivery;
  bool _downloadingPdf = false;
  bool _savingDate = false;
  bool _confirming = false;
  bool _cancelling = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _delivery = widget.delivery;
  }

  Future<void> _confirm() async {
    if (_confirming || !_delivery.canMarkDelivered) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _confirming = true);
    try {
      final result = await _markDelivered();
      if (!mounted) return;
      setState(() => _delivery = result.delivery);
      _showMessage(messenger, result.message);
    } catch (error) {
      if (!mounted) return;
      _showMessage(messenger, '$error');
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  Future<void> _cancel() async {
    if (_cancelling || !_delivery.canCancel) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _cancelling = true);
    try {
      final message = await _cancelDelivery();
      final updated = await _reload();
      if (!mounted) return;
      setState(() => _delivery = updated);
      _showMessage(messenger, message);
    } catch (error) {
      if (!mounted) return;
      _showMessage(messenger, '$error');
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  Future<void> _delete() async {
    if (_deleting || !_delivery.canDelete) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _deleting = true);
    try {
      final message = await _deleteDelivery();
      if (!mounted) return;
      _showMessage(messenger, message);
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      _showMessage(messenger, '$error');
    }
  }

  Future<void> _editShipDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _delivery.deliveryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    await _saveShipDate(picked);
  }

  Future<void> _saveShipDate(DateTime shipDate) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _savingDate = true);
    try {
      final updated = await _updateShipDate(shipDate);
      if (!mounted) return;
      setState(() => _delivery = updated);
    } catch (error) {
      _showMessage(messenger, '$error');
    } finally {
      if (mounted) setState(() => _savingDate = false);
    }
  }

  Future<void> _downloadPdf() async {
    if (_downloadingPdf) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloadingPdf = true);
    _showMessage(messenger, l10n.pdfDownloadStarted);
    try {
      final path = await _pdfPath();
      if (!mounted) return;
      await _openPdf(path, messenger, l10n);
    } catch (error) {
      if (!mounted) return;
      _showMessage(messenger, '${l10n.pdfDownloadFailed}: $error');
    } finally {
      if (mounted) setState(() => _downloadingPdf = false);
    }
  }

  Future<void> _openPdf(
    String path,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    final result = await OpenFilex.open(path, type: 'application/pdf');
    if (!mounted) return;
    if (result.type == ResultType.fileNotFound ||
        result.type == ResultType.permissionDenied ||
        result.type == ResultType.error) {
      throw StateError(result.message);
    }
    _showMessage(messenger, l10n.pdfSavedTo(path));
  }

  Future<Delivery> _updateShipDate(DateTime shipDate) {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().updateDeliveryShipDate(
        id: _delivery.id,
        shipDate: shipDate,
      );
    }
    return cubit.updateShipDate(_delivery.id, shipDate);
  }

  Future<DeliveryCreateResult> _markDelivered() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().markDeliveryDelivered(_delivery.id);
    }
    return cubit.markDelivered(_delivery.id);
  }

  Future<String> _cancelDelivery() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().cancelDelivery(_delivery.id);
    }
    return cubit.cancelDelivery(_delivery.id);
  }

  Future<String> _deleteDelivery() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().deleteDelivery(_delivery.id);
    }
    return cubit.deleteDelivery(_delivery.id);
  }

  Future<Delivery> _reload() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().getDeliveryById(_delivery.id);
    }
    return cubit.fetchDetail(_delivery.id);
  }

  Future<String> _pdfPath() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().downloadDeliveryPdf(
        id: _delivery.id,
        fileName: _delivery.number,
      );
    }
    return cubit.downloadPdf(_delivery);
  }

  void _showMessage(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final claims = context.watch<ClaimsCubit>().state;
    final canConfirm =
        _delivery.canMarkDelivered &&
        SalesClaimAccess.canChangeDeliveryStatus(claims);
    final canDelete =
        _delivery.canDelete && SalesClaimAccess.canDeleteDelivery(claims);
    final canUpdateDate = SalesClaimAccess.canUpdateDeliveryDate(claims);
    final canDownloadPdf = SalesClaimAccess.canDownloadDeliveryPdf(claims);
    final canCancel =
        _delivery.canCancel && SalesClaimAccess.canChangeDeliveryStatus(claims);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: canConfirm
            ? CreatedDeliveryConfirmButton(
                loading: _confirming,
                onPressed: _confirm,
              )
            : null,
        body: Column(
          children: [
            SalesDetailsAppBar(
              title: l10n.deliveryDetails,
              showHome: false,
              actions: [
                if (canDelete)
                  IconButton(
                    tooltip: l10n.delete,
                    onPressed: _deleting ? null : _delete,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            Expanded(
              child: CreatedDeliveryDetailsBody(
                delivery: _delivery,
                onEditDeliveryDate: _savingDate || !canUpdateDate
                    ? null
                    : _editShipDate,
              ),
            ),
          ],
        ),
        bottomNavigationBar: OrderDetailsBottomActions(
          onDownloadPdf: canDownloadPdf ? _downloadPdf : null,
          pdfEnabled: !_downloadingPdf,
          onCancel: canCancel ? _cancel : null,
          cancelLoading: _cancelling,
        ),
      ),
    );
  }
}
