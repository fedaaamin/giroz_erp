import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_form_dropdown.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class ReturnsPage extends StatefulWidget {
  const ReturnsPage({super.key});

  @override
  State<ReturnsPage> createState() => _ReturnsPageState();
}

class _ReturnsPageState extends State<ReturnsPage> {
  String? _invoiceId;
  String? _productId;
  double _qty = 1;
  String _reason = 'unsold';
  ReturnDisposition _disp = ReturnDisposition.saleable;
  bool _busy = false;
  bool _ready = false;
  final _qtyController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = context.read<TrackerSessionCubit>().state;
      final master = session.master;
      if (master == null) return;
      final options = _invoiceOptions();
      setState(() {
        _invoiceId = options.firstOrNull?.$1;
        _productId = master.products.first.id;
        _ready = true;
      });
    });
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  List<(String, String)> _invoiceOptions() {
    final session = context.read<TrackerSessionCubit>().state;
    final ledger = context.read<TrackerSessionCubit>().state.ledger;
    final seen = <String>{};
    final out = <(String, String)>[];
    void add(String id, String label) {
      if (seen.add(id)) out.add((id, label));
    }

    for (final i in ledger.invoices.where((e) => !e.cancelled)) {
      add(i.uuid, i.erpNumber);
    }
    final customerId =
        session.activeVisit?.customerId ?? session.cart.customerId;
    if (customerId != null && session.master != null) {
      for (final no
          in session.master!.customerOrNull(customerId)?.lastInvoiceNos ??
              <String>[]) {
        add(no, no);
      }
    }
    return out;
  }

  Future<void> _save(TrackerL10n l10n) async {
    final invoiceId = _invoiceId;
    final productId = _productId;
    if (invoiceId == null || productId == null) return;
    setState(() => _busy = true);
    final result = await context.read<TrackerSessionCubit>().postReturn(
      invoiceId,
      [
        ReturnLine(
          productId: productId,
          qtyBase: _qty,
          reason: _reason,
          disposition: _disp,
        ),
      ],
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == null) return;
    if (result.needsApproval != null) {
      context.showOk(l10n.waitingSupervisor);
      return;
    }
    final document = result.document;
    if (document == null) return;
    context.showOk('${l10n.creditNote} ${document.erpCreditNote}');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    context.watch<TrackerSessionCubit>().state.ledger;
    final master = session.master;
    if (!_ready || master == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isAr = l10n.isAr;
    final invoices = _invoiceOptions();
    return TrackerNestedScaffold(
      title: l10n.returns,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TrackerCard(
            color: TrackerColors.infoSoft,
            child: Text(
              l10n.returnInvoiceHint,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _qtyController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.qty),
            onChanged: (value) {
              final parsed = double.tryParse(value.trim());
              if (parsed == null || parsed < 1) return;
              setState(() => _qty = parsed.clamp(1, 999));
            },
          ),
          const SizedBox(height: 12),
          TrackerFormDropdown<String>(
            label: l10n.againstInvoice,
            value: invoices.any((e) => e.$1 == _invoiceId)
                ? _invoiceId
                : invoices.firstOrNull?.$1,
            entries: [
              for (final i in invoices)
                DropdownMenuEntry(value: i.$1, label: i.$2),
            ],
            onSelected: (v) => setState(() => _invoiceId = v),
          ),
          const SizedBox(height: 12),
          TrackerFormDropdown<String>(
            label: l10n.syncProducts,
            value: master.products.any((p) => p.id == _productId)
                ? _productId
                : master.products.first.id,
            entries: [
              for (final p in master.products)
                DropdownMenuEntry(value: p.id, label: p.label(isAr)),
            ],
            onSelected: (v) => setState(() => _productId = v),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final r in {
                'unsold': l10n.unsold,
                'damaged': l10n.damaged,
                'expired': l10n.expired,
                'wrong': l10n.wrongItem,
              }.entries)
                ChoiceChip(
                  selected: _reason == r.key,
                  label: Text(r.value),
                  onSelected: (_) => setState(() => _reason = r.key),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                selected: _disp == ReturnDisposition.saleable,
                label: Text(l10n.saleable),
                onSelected: (_) =>
                    setState(() => _disp = ReturnDisposition.saleable),
              ),
              ChoiceChip(
                selected: _disp == ReturnDisposition.quarantine,
                label: Text(l10n.quarantine),
                onSelected: (_) =>
                    setState(() => _disp = ReturnDisposition.quarantine),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TrackerPrimaryButton(
            label: l10n.save,
            loading: _busy,
            icon: Icons.save,
            onPressed: () => _save(l10n),
          ),
        ],
      ),
    );
  }
}
