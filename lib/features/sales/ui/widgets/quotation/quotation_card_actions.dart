import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationCardActions extends StatefulWidget {
  const QuotationCardActions({
    super.key,
    required this.quotation,
    this.onConfirm,
    this.onConvertToOrder,
  });

  final Quotation quotation;
  final Future<void> Function()? onConfirm;
  final Future<void> Function()? onConvertToOrder;

  @override
  State<QuotationCardActions> createState() => _QuotationCardActionsState();
}

class _QuotationCardActionsState extends State<QuotationCardActions> {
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
    final canConfirm =
        widget.quotation.canConfirm && widget.onConfirm != null;
    final canConvert = widget.quotation.canConvertToOrder &&
        widget.onConvertToOrder != null;
    if (!canConfirm && !canConvert) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
      child: Row(
        children: [
          if (canConfirm)
            Expanded(
              child: FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(widget.onConfirm!),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      AppColors.secondary.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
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
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
              ),
            ),
          if (canConfirm && canConvert) const SizedBox(width: 8),
          if (canConvert)
            canConfirm
                ? SizedBox(
                    height: 40,
                    width: 48,
                    child: IconButton.filled(
                      onPressed: _busy
                          ? null
                          : () => _run(widget.onConvertToOrder!),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFDCE9FF),
                        foregroundColor: AppColors.secondary,
                        disabledBackgroundColor:
                            const Color(0xFFDCE9FF).withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      tooltip: l10n.convertToOrder,
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.receipt_long_outlined,
                              size: 22,
                            ),
                    ),
                  )
                : Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _run(widget.onConvertToOrder!),
                      icon: const Icon(
                        Icons.receipt_long_outlined,
                        size: 18,
                      ),
                      label: Text(
                        l10n.convertToOrder,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFDCE9FF),
                        foregroundColor: AppColors.secondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
        ],
      ),
    );
  }
}
