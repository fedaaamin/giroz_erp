import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/buttons/return_details_cancel_button.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_secondary_action.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsBottomBar extends StatelessWidget {
  const ReturnDetailsBottomBar({
    super.key,
    required this.onDownloadPdf,
    this.pdfEnabled = true,
    this.showReceive = false,
    this.onReceive,
    this.receiveEnabled = true,
    this.onCancel,
    this.cancelLoading = false,
  });

  final VoidCallback? onDownloadPdf;
  final bool pdfEnabled;
  final bool showReceive;
  final VoidCallback? onReceive;
  final bool receiveEnabled;
  final VoidCallback? onCancel;
  final bool cancelLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showCancel = onCancel != null;
    final showPdf = onDownloadPdf != null;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            if (showPdf)
              Expanded(
                child: Opacity(
                  opacity: pdfEnabled ? 1 : 0.5,
                  child: IgnorePointer(
                    ignoring: !pdfEnabled,
                    child: OrderSecondaryAction(
                      icon: Icons.picture_as_pdf_outlined,
                      label: l10n.downloadPdf,
                      onTap: onDownloadPdf!,
                    ),
                  ),
                ),
              ),
            if (showReceive && onReceive != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Opacity(
                  opacity: receiveEnabled ? 1 : 0.5,
                  child: IgnorePointer(
                    ignoring: !receiveEnabled,
                    child: OrderSecondaryAction(
                      icon: Icons.inventory_2_outlined,
                      label: l10n.receive,
                      onTap: onReceive!,
                    ),
                  ),
                ),
              ),
            ],
            if (showCancel) ...[
              const SizedBox(width: 10),
              Expanded(
                child: ReturnDetailsCancelButton(
                  label: l10n.cancel,
                  onPressed: onCancel!,
                  loading: cancelLoading,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
