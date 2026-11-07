import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ApproveRequestResult {
  const ApproveRequestResult({required this.notes});

  final String notes;
}

Future<ApproveRequestResult?> showRequestApproveSheet(BuildContext context) {
  return showModalBottomSheet<ApproveRequestResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const RequestApproveSheet(),
  );
}

class RequestApproveSheet extends StatefulWidget {
  const RequestApproveSheet({super.key});

  @override
  State<RequestApproveSheet> createState() => _RequestApproveSheetState();
}

class _RequestApproveSheetState extends State<RequestApproveSheet> {
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
              l10n.approveRequest,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.notes),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    ApproveRequestResult(
                      notes: _notesController.text.trim(),
                    ),
                  );
                },
                child: Text(l10n.approveRequest),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
