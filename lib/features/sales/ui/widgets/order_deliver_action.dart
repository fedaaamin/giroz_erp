import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDeliverAction extends StatelessWidget {
  const OrderDeliverAction({
    super.key,
    required this.onPressed,
    this.compact = false,
  });

  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = compact ? 36.0 : 48.0;
    final iconSize = compact ? 18.0 : 22.0;
    final radius = compact ? 10.0 : 14.0;

    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: l10n.sendToDelivery,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.secondary.withValues(alpha: 0.2)
                  : const Color(0xFFDCE9FF),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.25),
              ),
            ),
            child: Icon(
              Icons.local_shipping_rounded,
              color: AppColors.secondary,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}
