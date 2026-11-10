import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class KpiManagerScoreActions extends StatelessWidget {
  const KpiManagerScoreActions({
    super.key,
    required this.isSaving,
    required this.showDraftAndSave,
    required this.showConfirm,
    required this.onDraft,
    required this.onSave,
    required this.onConfirm,
    required this.l10n,
  });

  final bool isSaving;
  final bool showDraftAndSave;
  final bool showConfirm;
  final VoidCallback onDraft;
  final VoidCallback onSave;
  final VoidCallback onConfirm;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (!showDraftAndSave && !showConfirm) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Row(
          children: [
            if (showDraftAndSave) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: isSaving ? null : onDraft,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: AppColors.secondary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(l10n.draft),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: isSaving ? null : onSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.save),
                ),
              ),
            ],
            if (showDraftAndSave && showConfirm) const SizedBox(width: 12),
            if (showConfirm)
              Expanded(
                child: FilledButton(
                  onPressed: isSaving ? null : onConfirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.confirm),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
