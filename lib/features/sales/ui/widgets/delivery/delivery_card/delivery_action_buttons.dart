import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery_create_result.dart';

class DeliveryActionButtons extends StatefulWidget {
  const DeliveryActionButtons({
    super.key,
    required this.delivery,
    this.cubit,
    this.pinned = false,
    this.markDeliveredOnly = false,
    this.onUpdated,
    this.onDeleted,
  });

  final Delivery delivery;
  final DeliveriesCubit? cubit;
  final bool pinned;
  final bool markDeliveredOnly;
  final ValueChanged<Delivery>? onUpdated;
  final VoidCallback? onDeleted;

  @override
  State<DeliveryActionButtons> createState() => _DeliveryActionButtonsState();
}

class _DeliveryActionButtonsState extends State<DeliveryActionButtons> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final delivery = widget.delivery;
    final buttons = <Widget>[
      if (delivery.canMarkDelivered && widget.markDeliveredOnly)
        _actionButton(
          label: l10n.confirm,
          color: AppColors.secondary,
          foreground: Colors.white,
          onPressed: _markDelivered,
        ),
      if (!widget.markDeliveredOnly && delivery.canCancel)
        _actionButton(
          label: l10n.cancel,
          color: const Color(0xFFDCE9FF),
          foreground: AppColors.secondary,
          onPressed: _cancel,
        ),
      if (!widget.markDeliveredOnly && delivery.canDelete)
        _actionButton(
          label: l10n.delete,
          color: AppColors.danger,
          foreground: Colors.white,
          onPressed: _delete,
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();

    final row = Padding(
      padding: EdgeInsets.fromLTRB(
        widget.pinned ? 16 : 0,
        12,
        widget.pinned ? 16 : 0,
        widget.pinned ? 12 : 0,
      ),
      child: Row(
        children: [
          for (var index = 0; index < buttons.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(child: buttons[index]),
          ],
        ],
      ),
    );
    if (!widget.pinned) return row;
    return SafeArea(top: false, child: row);
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required Color foreground,
    required Future<void> Function() onPressed,
  }) {
    return FilledButton(
      onPressed: _busy ? null : () => _run(onPressed),
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: foreground,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      _show(messenger, '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markDelivered() async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await _markResult();
    if (!mounted) return;
    widget.onUpdated?.call(result.delivery);
    _show(messenger, result.message);
  }

  Future<void> _cancel() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await _cancelMessage();
    final updated = await _loadDelivery();
    if (!mounted) return;
    widget.onUpdated?.call(updated);
    _show(messenger, message);
  }

  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await _deleteMessage();
    if (!mounted) return;
    widget.onDeleted?.call();
    _show(messenger, message);
  }

  Future<DeliveryCreateResult> _markResult() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().markDeliveryDelivered(widget.delivery.id);
    }
    return cubit.markDelivered(widget.delivery.id);
  }

  Future<String> _cancelMessage() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().cancelDelivery(widget.delivery.id);
    }
    return cubit.cancelDelivery(widget.delivery.id);
  }

  Future<String> _deleteMessage() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().deleteDelivery(widget.delivery.id);
    }
    return cubit.deleteDelivery(widget.delivery.id);
  }

  Future<Delivery> _loadDelivery() {
    final cubit = widget.cubit;
    if (cubit == null) {
      return sl<SalesRepository>().getDeliveryById(widget.delivery.id);
    }
    return cubit.fetchDetail(widget.delivery.id);
  }

  void _show(ScaffoldMessengerState messenger, String message) {
    final text = message.trim();
    if (text.isEmpty) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}
