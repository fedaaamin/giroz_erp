import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/sales/data/models/deliverable_order_item.dart';
import 'package:giroz_erp/features/sales/data/models/delivery_create_request.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/screens/created_delivery_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/deliverable_shipment_status.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/send_to_delivery_items.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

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
  State<SendToDeliveryDialog> createState() => _SendToDeliveryDialogState();
}

class _SendToDeliveryDialogState extends State<SendToDeliveryDialog> {
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _createError;
  List<DeliverableOrderItem> _items = const [];
  List<TextEditingController> _quantities = const [];
  int _shipmentStatusId = fullyShippedStatusId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _quantities) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = await sl<SalesRepository>().getDeliverableItems(
        widget.orderId,
      );
      if (!mounted) return;
      setState(() {
        _items = items;
        _quantities = [
          for (final item in items)
            TextEditingController(text: _plainQuantity(item.remainingQuantity)),
        ];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  void _setShipmentStatus(int statusId) {
    setState(() => _shipmentStatusId = statusId);
  }

  Future<void> _create() async {
    if (_saving || _items.isEmpty) return;
    final request = DeliveryCreateRequest(
      salesOrderId: widget.orderId,
      shipDate: DateTime.now(),
      status: _shipmentStatusId,
      items: [
        for (var index = 0; index < _items.length; index++)
          _itemRequest(_items[index], _quantities[index].text),
      ],
    );
    setState(() {
      _saving = true;
      _createError = null;
    });
    try {
      final result = await sl<SalesRepository>().createDelivery(request);
      if (!mounted) return;
      _openCreated(result);
    } catch (error) {
      _showCreateFailure(error);
    }
  }

  void _openCreated(DeliveryCreateResult result) {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    navigator.pop();
    _showCreateMessage(messenger, result.message);
    navigator.push(
      AppPageRoute<void>(
        builder: (_) => CreatedDeliveryDetailsPage(delivery: result.delivery),
      ),
    );
    widget.onCreated?.call();
  }

  void _showCreateFailure(Object error) {
    if (!mounted) return;
    final message = _createErrorText(error);
    setState(() {
      _saving = false;
      _createError = message;
    });
    _showCreateMessage(ScaffoldMessenger.of(context), message);
  }

  DeliveryCreateItem _itemRequest(DeliverableOrderItem item, String rawQty) {
    return DeliveryCreateItem(
      salesOrderItemId: item.salesOrderItemId,
      quantity: double.tryParse(rawQty.trim()) ?? 0,
      itemId: item.itemId,
      unitMeasureId: item.unitMeasureId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: isDark ? scheme.surface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.configureItemQuantity,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              if (_createError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text(
                    _createError!,
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Flexible(child: _body(l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Text(_error!),
      );
    }
    if (_items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Text(l10n.noDeliverableItems),
      );
    }
    return SendToDeliveryItems(
      items: _items,
      quantities: _quantities,
      shipmentStatusId: _shipmentStatusId,
      onShipmentStatus: _setShipmentStatus,
      onCreate: _create,
    );
  }
}

String _createErrorText(Object error) {
  if (error is! ApiException) return _fallbackError('$error');
  final lines = <String>[];
  _addErrorLine(lines, error.message);
  for (final line in error.errors) {
    _addErrorLine(lines, line);
  }
  if (lines.isEmpty) return 'Failed to create delivery';
  return lines.join('\n');
}

void _addErrorLine(List<String> lines, String raw) {
  final text = raw.trim();
  if (text.isEmpty || lines.contains(text)) return;
  lines.add(text);
}

void _showCreateMessage(ScaffoldMessengerState messenger, String message) {
  final text = message.trim();
  if (text.isEmpty) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String _fallbackError(String raw) {
  final text = raw.trim();
  return text.isEmpty ? 'Failed to create delivery' : text;
}

String _plainQuantity(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toString();
}
