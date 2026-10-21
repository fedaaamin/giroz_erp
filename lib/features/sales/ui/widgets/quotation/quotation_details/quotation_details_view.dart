import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_details_app_bar.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_bottom_actions.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';

class QuotationDetailsView extends StatefulWidget {
  const QuotationDetailsView({
    super.key,
    required this.quotation,
    this.onHome,
    this.onQuotationUpdated,
  });

  final Quotation quotation;
  final VoidCallback? onHome;
  final ValueChanged<Quotation>? onQuotationUpdated;

  @override
  State<QuotationDetailsView> createState() => _QuotationDetailsViewState();
}

class _QuotationDetailsViewState extends State<QuotationDetailsView> {
  bool _downloadingPdf = false;
  bool _confirming = false;
  bool _deleting = false;
  bool _showAllItems = false;

  Quotation get _quotation => widget.quotation;

  Future<void> _edit() async {
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canEditQuotation(claims) || !_quotation.canEdit) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final updated = await showAddQuotationSheet(
      context,
      initial: _quotation,
    );
    if (updated == null || !mounted) return;
    final cubit = context.read<QuotationsCubit>();
    cubit.applyUpdated(updated);
    Quotation synced = updated;
    try {
      synced = await cubit.fetchDetail(updated.id);
    } catch (_) {}
    if (!mounted) return;
    widget.onQuotationUpdated?.call(synced);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.quotationUpdated)));
  }

  Future<void> _delete() async {
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canDeleteQuotation(claims) ||
        !_quotation.canDelete ||
        _deleting) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteQuotation),
        content: Text(l10n.confirmDeleteQuotation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteQuotation),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await context.read<QuotationsCubit>().delete(_quotation.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.quotationDeleted)));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _confirm() async {
    if (_confirming || !_quotation.canConfirm) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _confirming = true);
    try {
      final updated =
          await context.read<QuotationsCubit>().confirm(_quotation.id);
      if (!mounted) return;
      if (updated != null) {
        widget.onQuotationUpdated?.call(updated);
      } else {
        final refreshed =
            await context.read<QuotationsCubit>().fetchDetail(_quotation.id);
        if (!mounted) return;
        widget.onQuotationUpdated?.call(refreshed);
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.quotationConfirmed)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  Future<void> _downloadPdf() async {
    if (_downloadingPdf || !_quotation.canDownloadPdf) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloadingPdf = true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.pdfDownloadStarted)));
    try {
      final path =
          await context.read<QuotationsCubit>().downloadPdf(_quotation);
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

    return BlocBuilder<ClaimsCubit, ClaimsState>(
      buildWhen: (prev, next) =>
          prev.claimCodes != next.claimCodes || prev.status != next.status,
      builder: (context, claims) {
        final canEdit = CrmClaimAccess.canEditQuotation(claims) &&
            _quotation.canEdit;
        final canDelete = CrmClaimAccess.canDeleteQuotation(claims) &&
            _quotation.canDelete;
        final canConfirm = _quotation.canConfirm;
        final canDownloadPdf = _quotation.canDownloadPdf;

        final showBottomBar = canDownloadPdf || canConfirm;

        return AppScaffoldBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                SalesDetailsAppBar(
                  title: l10n.quotationDetails,
                  showHome: false,
                  actions: [
                    if (canEdit)
                      IconButton(
                        tooltip: l10n.editQuotation,
                        onPressed: _edit,
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    if (canDelete)
                      IconButton(
                        tooltip: l10n.deleteQuotation,
                        onPressed: _deleting ? null : _delete,
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
                Expanded(
                  child: QuotationDetailsBody(
                    quotation: _quotation,
                    showAllItems: _showAllItems,
                    onToggleItems: () =>
                        setState(() => _showAllItems = !_showAllItems),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: showBottomBar
                ? QuotationDetailsBottomActions(
                    onDownloadPdf: canDownloadPdf ? _downloadPdf : null,
                    pdfEnabled: !_downloadingPdf,
                    onConfirm: canConfirm ? _confirm : null,
                    confirmEnabled: !_confirming,
                    confirmLoading: _confirming,
                  )
                : null,
          ),
        );
      },
    );
  }
}
