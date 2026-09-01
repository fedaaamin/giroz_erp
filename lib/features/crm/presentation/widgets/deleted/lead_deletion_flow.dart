import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import 'add_deletion_reason_sheet.dart';

/// Returns selected deletion reason, or null if cancelled.
Future<String?> showLeadDeletionReasonFlow({
  required BuildContext context,
  required CrmCubit cubit,
}) async {
  while (context.mounted) {
    final reasons = cubit.deletionReasons;
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _LeadDeletionReasonDialog(
        reasons: reasons,
        onAddNewReason: () async {
          final custom = await showAddDeletionReasonSheet(dialogContext);
          if (custom == null || custom.trim().isEmpty) return;
          cubit.addCustomDeletionReason(custom);
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop('__refresh__');
          }
        },
      ),
    );

    if (!context.mounted) return null;
    if (selected == null) return null;
    if (selected == '__refresh__') continue;
    return selected;
  }
  return null;
}

Future<String?> showAddDeletionReasonSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const AddDeletionReasonSheet(),
  );
}

class _LeadDeletionReasonDialog extends StatefulWidget {
  const _LeadDeletionReasonDialog({
    required this.reasons,
    required this.onAddNewReason,
  });

  final List<String> reasons;
  final Future<void> Function() onAddNewReason;

  @override
  State<_LeadDeletionReasonDialog> createState() =>
      _LeadDeletionReasonDialogState();
}

class _LeadDeletionReasonDialogState extends State<_LeadDeletionReasonDialog> {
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
                        : scheme.surfaceContainerHighest
                            .withValues(alpha: 0.35),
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
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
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
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async => widget.onAddNewReason(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.crmAddNewDeletionReason),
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
