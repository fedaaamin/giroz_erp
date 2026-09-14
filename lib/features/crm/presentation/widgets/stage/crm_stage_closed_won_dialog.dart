import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

Future<StageMovePayload?> showCrmClosedWonDialog(
  BuildContext context,
  Lead lead,
) async {
  final l10n = AppLocalizations.of(context);
  final valueCtrl = TextEditingController(
    text: lead.value > 0 ? lead.value.toStringAsFixed(0) : '',
  );
  final notesCtrl = TextEditingController();
  var closeDate = DateTime.now();

  final result = await showDialog<StageMovePayload>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setLocal) {
          return AlertDialog(
            title: Text(l10n.crmClosedWonTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: valueCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        InputDecoration(labelText: l10n.crmFinalDealValue),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.crmCloseDate),
                    subtitle: Text(DateFormat.yMMMd().format(closeDate)),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: closeDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setLocal(() => closeDate = picked);
                    },
                  ),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 3,
                    decoration:
                        InputDecoration(labelText: l10n.crmFeedbackNotes),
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
                onPressed: () {
                  final value = double.tryParse(valueCtrl.text.trim());
                  if (value == null || value <= 0) return;
                  Navigator.pop(
                    context,
                    StageMovePayload(
                      finalDealValue: value,
                      closeDate: closeDate,
                      feedbackNotes: notesCtrl.text.trim(),
                    ),
                  );
                },
                child: Text(l10n.crmMarkWon),
              ),
            ],
          );
        },
      );
    },
  );
  Future<void>.delayed(const Duration(milliseconds: 350), () {
    valueCtrl.dispose();
    notesCtrl.dispose();
  });
  return result;
}
