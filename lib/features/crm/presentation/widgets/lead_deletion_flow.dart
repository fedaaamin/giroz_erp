import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/crm_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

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
    builder: (_) => const _AddDeletionReasonSheet(),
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

class _AddDeletionReasonSheet extends StatefulWidget {
  const _AddDeletionReasonSheet();

  @override
  State<_AddDeletionReasonSheet> createState() => _AddDeletionReasonSheetState();
}

class _AddDeletionReasonSheetState extends State<_AddDeletionReasonSheet> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.crmAddNewDeletionReason,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: l10n.crmCustomDeletionReasonHint,
                      filled: true,
                      fillColor:
                          isDark ? scheme.surfaceContainerLowest : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.crmFieldRequired
                        : null,
                    onFieldSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(l10n.crmSaveReason),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _controller.text.trim());
  }
}
