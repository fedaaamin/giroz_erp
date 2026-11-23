import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<StageMovePayload?> showCrmClosedLostSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  LeadLossReason? selected;
  final notesCtrl = TextEditingController();

  return showModalBottomSheet<StageMovePayload>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return StatefulBuilder(
        builder: (context, setLocal) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.crmClosedLostTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.crmClosedLostBody,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: LeadLossReason.values.map((reason) {
                      final on = selected == reason;
                      return ChoiceChip(
                        label: Text(reason.label),
                        selected: on,
                        onSelected: (_) => setLocal(() => selected = reason),
                        selectedColor: AppColors.secondary.withValues(
                          alpha: 0.15,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.crmFeedbackNotes,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: selected == null
                          ? null
                          : () {
                              Navigator.pop(
                                context,
                                StageMovePayload(
                                  lossReason: selected,
                                  closeDate: DateTime.now(),
                                  feedbackNotes: notesCtrl.text.trim(),
                                ),
                              );
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                      ),
                      child: Text(l10n.crmMarkLost),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  ).whenComplete(notesCtrl.dispose);
}
