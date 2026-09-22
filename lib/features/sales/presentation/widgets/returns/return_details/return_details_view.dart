import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/returns_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_app_bar.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_bottom_bar.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/return_details/return_details_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsView extends StatefulWidget {
  const ReturnDetailsView({
    super.key,
    required this.salesReturn,
    this.onHome,
  });

  final SalesReturn salesReturn;
  final VoidCallback? onHome;

  @override
  State<ReturnDetailsView> createState() => _ReturnDetailsViewState();
}

class _ReturnDetailsViewState extends State<ReturnDetailsView> {
  late String _status;
  late DateTime _returnDate;
  late final TextEditingController _reasonCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    final r = widget.salesReturn;
    _status = r.status;
    _returnDate = r.returnDate;
    _reasonCtrl = TextEditingController(text: r.reason ?? '');
    _notesCtrl = TextEditingController(text: r.notes ?? '');
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _returnDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _returnDate = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final reason = _reasonCtrl.text.trim();
    final notes = _notesCtrl.text.trim();
    await context.read<ReturnsCubit>().update(
          widget.salesReturn.copyWith(
            status: _status,
            returnDate: _returnDate,
            reason: reason.isEmpty ? null : reason,
            notes: notes.isEmpty ? null : notes,
            clearReason: reason.isEmpty,
            clearNotes: notes.isEmpty,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.returnSaved)));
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
              title: l10n.returnDetails,
              onHome: widget.onHome,
              homeTooltip: l10n.home,
            ),
            Expanded(
              child: ReturnDetailsBody(
                salesReturn: widget.salesReturn,
                status: _status,
                returnDate: _returnDate,
                reasonCtrl: _reasonCtrl,
                notesCtrl: _notesCtrl,
                onPickDate: _pickDate,
                onStatus: (v) => setState(() => _status = v),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SalesDetailsBottomBar(
          discardLabel: l10n.discard,
          saveLabel: l10n.saveReturn,
          onSave: _save,
        ),
      ),
    );
  }
}
