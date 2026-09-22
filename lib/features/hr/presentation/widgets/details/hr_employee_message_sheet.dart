import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_action_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<bool> showHrEmployeeMessageSheet({
  required BuildContext context,
  required String employeeName,
  required String employeeEmail,
}) async {
  final l10n = AppLocalizations.of(context);
  final body = TextEditingController();
  final subject = TextEditingController(text: 'Hello $employeeName');
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => HrEmployeeActionSheet(
      title: l10n.message,
      primaryLabel: l10n.send,
      onPrimary: () {
        if (body.text.trim().isEmpty) return;
        Navigator.pop(ctx, true);
      },
      child: Column(
        children: [
          TextField(
            controller: subject,
            decoration: InputDecoration(
              labelText: l10n.subject,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: body,
            minLines: 4,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: l10n.messageTo(employeeEmail),
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    ),
  );
  Future<void>.delayed(const Duration(milliseconds: 350), () {
    body.dispose();
    subject.dispose();
  });
  return sent == true;
}
