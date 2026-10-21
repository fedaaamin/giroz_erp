import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/send_to_delivery_dialog_state.dart';
import 'package:flutter/material.dart';

Future<void> showSendToDeliveryDialog(
  BuildContext context, {
  required String orderId,
  VoidCallback? onCreated,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => SendToDeliveryDialog(
      orderId: orderId,
      onCreated: onCreated,
    ),
  );
}

class SendToDeliveryDialog extends StatefulWidget {
  const SendToDeliveryDialog({
    super.key,
    required this.orderId,
    this.onCreated,
  });

  final String orderId;
  final VoidCallback? onCreated;

  @override
  State<SendToDeliveryDialog> createState() => SendToDeliveryDialogState();
}
