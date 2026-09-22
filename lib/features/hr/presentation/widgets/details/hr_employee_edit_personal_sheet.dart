import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_action_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPersonalEditResult {
  const HrPersonalEditResult({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.dateOfBirth,
  });

  final String name;
  final String email;
  final String? phone;
  final String address;
  final DateTime dateOfBirth;
}

Future<HrPersonalEditResult?> showHrEmployeeEditPersonalSheet({
  required BuildContext context,
  required Employee employee,
  required String address,
  required DateTime dateOfBirth,
}) async {
  final l10n = AppLocalizations.of(context);
  final name = TextEditingController(text: employee.name);
  final email = TextEditingController(text: employee.email);
  final phone = TextEditingController(text: employee.phone ?? '');
  final addressCtrl = TextEditingController(text: address);
  var dob = dateOfBirth;

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          return HrEmployeeActionSheet(
            title: l10n.editPersonalDetails,
            primaryLabel: l10n.save,
            onPrimary: () {
              if (name.text.trim().isEmpty || email.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Column(
              children: [
                TextField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: l10n.fullName,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: email,
                  decoration: InputDecoration(
                    labelText: l10n.emailAddress,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phone,
                  decoration: InputDecoration(
                    labelText: l10n.phoneNumber,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.dateOfBirth),
                  subtitle: Text(DateFormat('MMMM d, yyyy').format(dob)),
                  trailing: const Icon(Icons.calendar_today_rounded),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: dob,
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setModal(() => dob = picked);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: addressCtrl,
                  minLines: 2,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.residentialAddress,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  Future<void>.delayed(const Duration(milliseconds: 350), () {
    name.dispose();
    email.dispose();
    phone.dispose();
    addressCtrl.dispose();
  });

  if (saved != true) return null;
  return HrPersonalEditResult(
    name: name.text.trim(),
    email: email.text.trim(),
    phone: phone.text.trim().isEmpty ? null : phone.text.trim(),
    address: addressCtrl.text.trim(),
    dateOfBirth: dob,
  );
}
