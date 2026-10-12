import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Returns the lookup reason the user picked, or null if cancelled.
Future<String?> showLeadDeletionReasonFlow({
  required BuildContext context,
  required CrmCubit cubit,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => LeadDeletionReasonDialog(reasons: cubit.deletionReasons),
  );
}

class LeadDeletionReasonDialog extends StatefulWidget {
  const LeadDeletionReasonDialog({super.key, required this.reasons});

  final List<String> reasons;

  @override
  State<LeadDeletionReasonDialog> createState() =>
      _LeadDeletionReasonDialogState();
}

class _LeadDeletionReasonDialogState extends State<LeadDeletionReasonDialog> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.crmReasonForDeletion),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.crmDeletionReasonHint,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.reasons.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final reason = widget.reasons[index];
                  final selected = _selected == reason;
                  return Material(
                    color: selected
                        ? AppColors.secondaryBright.withValues(alpha: 0.12)
                        : scheme.surfaceContainerHighest.withValues(
                            alpha: 0.35,
                          ),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _selected = reason),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Text(
                          reason,
                          style: TextStyle(
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? AppColors.secondaryBright
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _selected == null
              ? null
              : () => Navigator.pop(context, _selected),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(l10n.crmDeleteLead),
        ),
      ],
    );
  }
}
