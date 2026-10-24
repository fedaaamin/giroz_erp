import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_failure.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_shell.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsPage extends StatefulWidget {
  const ReturnDetailsPage({
    super.key,
    required this.returnId,
    this.onHome,
  });

  final String returnId;
  final VoidCallback? onHome;

  @override
  State<ReturnDetailsPage> createState() => _ReturnDetailsPageState();
}

class _ReturnDetailsPageState extends State<ReturnDetailsPage> {
  SalesReturn? _details;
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
      final details = await context.read<ReturnsCubit>().getReturn(
        widget.returnId,
      );
      if (!mounted) return;
      setState(() {
        _details = details;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return ReturnDetailsShell(
        title: l10n.returnDetails,
        onHome: widget.onHome,
        homeTooltip: l10n.home,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _details == null) {
      return ReturnDetailsShell(
        title: l10n.returnDetails,
        onHome: widget.onHome,
        homeTooltip: l10n.home,
        child: ReturnDetailsFailure(
          message: _failureMessage(l10n),
          onRetry: _load,
        ),
      );
    }
    return ReturnDetailsView(
      salesReturn: _details!,
      onHome: widget.onHome,
      onReturnUpdated: _onUpdated,
    );
  }

  void _onUpdated(SalesReturn salesReturn) {
    setState(() => _details = salesReturn);
  }

  String _failureMessage(AppLocalizations l10n) {
    final error = _error;
    if (error is ApiException && error.message.isNotEmpty) return error.message;
    return l10n.errorGeneric;
  }
}
