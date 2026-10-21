import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_secondary_action.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsBottomActions extends StatelessWidget {
  const QuotationDetailsBottomActions({
    super.key,
    this.onDownloadPdf,
    this.pdfEnabled = true,
    this.onConfirm,
    this.confirmEnabled = true,
    this.confirmLoading = false,
  });

  final VoidCallback? onDownloadPdf;
  final bool pdfEnabled;
  final VoidCallback? onConfirm;
  final bool confirmEnabled;
  final bool confirmLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final showPdf = onDownloadPdf != null;
    final showConfirm = onConfirm != null;
    if (!showPdf && !showConfirm) return const SizedBox.shrink();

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
            if (showPdf && showConfirm) const SizedBox(width: 10),
            if (showConfirm)
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: confirmEnabled && !confirmLoading
                        ? onConfirm
                        : null,
                    icon: confirmLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(l10n.confirm),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
