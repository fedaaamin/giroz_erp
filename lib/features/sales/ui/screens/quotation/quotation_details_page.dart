import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsPage extends StatefulWidget {
  const QuotationDetailsPage({
    super.key,
    required this.quotationId,
    this.onHome,
  });

  final String quotationId;
  final VoidCallback? onHome;

  @override
  State<QuotationDetailsPage> createState() => _QuotationDetailsPageState();
}

class _QuotationDetailsPageState extends State<QuotationDetailsPage> {
  Quotation? _quotation;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await context.read<QuotationsCubit>().fetchDetail(
        widget.quotationId,
      );
      if (!mounted) return;
      setState(() {
        _quotation = detail;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _onUpdated(Quotation quotation) {
    setState(() => _quotation = quotation);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(l10n.quotationDetails),
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null || _quotation == null) {
      final message = _error is ApiException
          ? (_error! as ApiException).message
          : l10n.noResults;
      return AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(l10n.quotationDetails),
            backgroundColor: Colors.transparent,
          ),
          body: Center(child: Text(message)),
        ),
      );
    }

    return QuotationDetailsView(
      quotation: _quotation!,
      onHome: widget.onHome,
      onQuotationUpdated: _onUpdated,
    );
  }
}
