import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiAttributeDialogHeader extends StatelessWidget {
  const ManagerKpiAttributeDialogHeader({
    super.key,
    required this.editable,
    required this.saving,
    required this.onDiscard,
    required this.onConfirm,
  });

  final bool editable;
  final bool saving;
  final VoidCallback onDiscard;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      child: Row(
        children: [
          if (editable) ...[
            TextButton(
              onPressed: saving ? null : onDiscard,
              child: Text(l10n.discard),
            ),
            const Spacer(),
            FilledButton(
              onPressed: saving ? null : onConfirm,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
              ),
              child: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(l10n.confirm),
            ),
          ] else ...[
            Expanded(
              child: Text(
                l10n.details,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ),
            IconButton(
              onPressed: onDiscard,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ],
      ),
    );
  }
}
