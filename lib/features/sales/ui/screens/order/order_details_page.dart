import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsPage extends StatefulWidget {
  const OrderDetailsPage({
    super.key,
    required this.orderId,
    this.onHome,
  });

  final String orderId;
  final VoidCallback? onHome;

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  SalesOrder? _order;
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
      final detail =
          await context.read<OrdersCubit>().fetchDetail(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = detail;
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

  void _onUpdated(SalesOrder order) {
    setState(() => _order = order);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(l10n.orderDetails),
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null || _order == null) {
      final message = _error is ApiException
          ? (_error! as ApiException).message
          : l10n.noResults;
      return AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(l10n.orderDetails),
            backgroundColor: Colors.transparent,
          ),
          body: Center(child: Text(message)),
        ),
      );
    }

    return OrderDetailsView(
      order: _order!,
      onHome: widget.onHome,
      onOrderUpdated: _onUpdated,
    );
  }
}
