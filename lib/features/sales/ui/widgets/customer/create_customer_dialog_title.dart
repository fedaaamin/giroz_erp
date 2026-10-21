import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateCustomerDialogTitle extends StatelessWidget {
  const CreateCustomerDialogTitle({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context).createCustomer,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
        ],
      ),
    );
  }
}
