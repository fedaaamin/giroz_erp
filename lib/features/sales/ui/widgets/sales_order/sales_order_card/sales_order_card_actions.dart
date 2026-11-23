import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/send_to_delivery_dialog.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesOrderCardActions extends StatefulWidget {
  const SalesOrderCardActions({super.key, required this.order, this.onConfirm});

  final SalesOrder order;
  final Future<void> Function()? onConfirm;

  @override
  State<SalesOrderCardActions> createState() => _SalesOrderCardActionsState();
}

class _SalesOrderCardActionsState extends State<SalesOrderCardActions> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final claims = context.watch<ClaimsCubit>().state;
    final canConfirm =
        widget.order.canConfirm &&
        widget.onConfirm != null &&
        SalesClaimAccess.canConfirmOrder(claims);
    final canDeliver =
        widget.order.canCreateDelivery &&
        SalesClaimAccess.canCreateDeliveryFromOrder(claims);
    if (!canConfirm && !canDeliver) return const SizedBox.shrink();

    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(15)),
    );
    final confirmStyle = FilledButton.styleFrom(
      backgroundColor: AppColors.secondary,
      foregroundColor: Colors.white,
      disabledBackgroundColor: AppColors.secondary.withValues(alpha: 0.4),
      shape: buttonShape,
    );
    final deliveryStyle = FilledButton.styleFrom(
      backgroundColor: const Color(0xFFDCE9FF),
      foregroundColor: AppColors.secondary,
      shape: buttonShape,
    );
    const labelStyle = TextStyle(fontWeight: FontWeight.w700, fontSize: 13);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          if (canConfirm)
            Expanded(
              child: FilledButton(
                onPressed: _busy ? null : () => _run(widget.onConfirm!),
                style: confirmStyle,
                child: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.confirm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
              ),
            ),
          if (canConfirm && canDeliver) const SizedBox(width: 8),
          if (canDeliver)
            Expanded(
              child: FilledButton(
                onPressed: () {
                  final ordersCubit = context.read<OrdersCubit>();
                  showSendToDeliveryDialog(
                    context,
                    orderId: widget.order.id,
                    onCreated: ordersCubit.load,
                  );
                },
                style: deliveryStyle,
                child: Text(
                  l10n.sendToDelivery,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
