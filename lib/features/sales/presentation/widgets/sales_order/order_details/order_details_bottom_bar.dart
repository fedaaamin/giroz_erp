import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_secondary_action.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsBottomBar extends StatelessWidget {
  const OrderDetailsBottomBar({
    super.key,
    required this.onDownloadPdf,
    required this.onEdit,
    required this.onApprove,
  });

  final VoidCallback onDownloadPdf;
  final VoidCallback onEdit;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? scheme.surface : Colors.white,
      elevation: 12,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: OrderSecondaryAction(
                      icon: Icons.picture_as_pdf_outlined,
                      label: l10n.downloadPdf,
                      onTap: onDownloadPdf,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OrderSecondaryAction(
                      icon: Icons.edit_outlined,
                      label: l10n.editOrder,
                      onTap: onEdit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.verified_rounded),
                  label: Text(
                    l10n.approveAndConfirm,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
