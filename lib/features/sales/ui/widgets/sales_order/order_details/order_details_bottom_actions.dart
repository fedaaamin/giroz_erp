import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_secondary_action.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsBottomActions extends StatelessWidget {
  const OrderDetailsBottomActions({
    super.key,
    this.onDownloadPdf,
    this.pdfEnabled = true,
    this.onCancel,
    this.cancelLoading = false,
  });

  final VoidCallback? onDownloadPdf;
  final bool pdfEnabled;
  final VoidCallback? onCancel;
  final bool cancelLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showPdf = onDownloadPdf != null;
    final showCancel = onCancel != null;
    if (!showPdf && !showCancel) return const SizedBox.shrink();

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
            if (showPdf && showCancel) const SizedBox(width: 10),
            if (showCancel)
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: cancelLoading ? null : onCancel,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.danger.withValues(
                        alpha: 0.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: cancelLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.cancel),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
