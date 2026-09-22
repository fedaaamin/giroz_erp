import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_app_bar.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_bottom_bar.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/delivery/delivery_details/delivery_details_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DeliveryDetailsView extends StatefulWidget {
  const DeliveryDetailsView({
    super.key,
    required this.delivery,
    this.onHome,
  });

  final Delivery delivery;
  final VoidCallback? onHome;

  @override
  State<DeliveryDetailsView> createState() => _DeliveryDetailsViewState();
}

class _DeliveryDetailsViewState extends State<DeliveryDetailsView> {
  late String _status;
  late DateTime _deliveryDate;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _trackingCtrl;
  late final TextEditingController _driverCtrl;

  @override
  void initState() {
    super.initState();
    final d = widget.delivery;
    _status = d.status;
    _deliveryDate = d.deliveryDate;
    _notesCtrl = TextEditingController(text: d.notes ?? '');
    _trackingCtrl = TextEditingController(text: d.trackingNumber ?? '');
    _driverCtrl = TextEditingController(text: d.driverName ?? '');
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _trackingCtrl.dispose();
    _driverCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _deliveryDate = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final tracking = _trackingCtrl.text.trim();
    final driver = _driverCtrl.text.trim();
    final notes = _notesCtrl.text.trim();
    await context.read<DeliveriesCubit>().update(
          widget.delivery.copyWith(
            status: _status,
            deliveryDate: _deliveryDate,
            trackingNumber: tracking.isEmpty ? null : tracking,
            driverName: driver.isEmpty ? null : driver,
            notes: notes.isEmpty ? null : notes,
            clearTracking: tracking.isEmpty,
            clearDriver: driver.isEmpty,
            clearNotes: notes.isEmpty,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.deliverySaved)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            SalesDetailsAppBar(
              title: l10n.deliveryDetails,
              onHome: widget.onHome,
              homeTooltip: l10n.home,
            ),
            Expanded(
              child: DeliveryDetailsBody(
                delivery: widget.delivery,
                status: _status,
                deliveryDate: _deliveryDate,
                trackingCtrl: _trackingCtrl,
                driverCtrl: _driverCtrl,
                notesCtrl: _notesCtrl,
                onPickDate: _pickDate,
                onStatus: (v) => setState(() => _status = v),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SalesDetailsBottomBar(
          discardLabel: l10n.discard,
          saveLabel: l10n.saveDelivery,
          onSave: _save,
        ),
      ),
    );
  }
}
