import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreatedDeliveryConfirmButton extends StatelessWidget {
  const CreatedDeliveryConfirmButton({
    super.key,
    required this.loading,
    required this.onPressed,
  });

  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return FloatingActionButton.extended(
      heroTag: null,
      onPressed: loading ? null : onPressed,
      backgroundColor: AppColors.secondary,
      foregroundColor: Colors.white,
      elevation: 8,
      icon: loading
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
    );
  }
}
