import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_reject_reason.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RejectRequestResult {
  const RejectRequestResult({
    required this.rejectReasonId,
    required this.rejectReasonNotes,
  });

  final int rejectReasonId;
  final String rejectReasonNotes;
}

Future<RejectRequestResult?> showRequestRejectSheet({
  required BuildContext context,
  required Future<List<RequestRejectReason>> Function() loadReasons,
}) {
  return showModalBottomSheet<RejectRequestResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => RequestRejectSheet(loadReasons: loadReasons),
  );
}

class RequestRejectSheet extends StatefulWidget {
  const RequestRejectSheet({
    super.key,
    required this.loadReasons,
  });

  final Future<List<RequestRejectReason>> Function() loadReasons;

  @override
  State<RequestRejectSheet> createState() => _RequestRejectSheetState();
}

class _RequestRejectSheetState extends State<RequestRejectSheet> {
  final _notesController = TextEditingController();
  List<RequestRejectReason> _reasons = const [];
  int? _selectedReasonId;
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final reasons = await widget.loadReasons();
      if (!mounted) return;
      setState(() {
        _reasons = reasons;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load reject reasons';
      });
    }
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
              l10n.rejectRequest,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: scheme.error),
                ),
              )
            else
              DropdownButtonFormField<int>(
                key: ValueKey('reject-reason-$_selectedReasonId'),
                initialValue: _selectedReasonId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.selectRejectReason,
                ),
                items: [
                  for (final reason in _reasons)
                    DropdownMenuItem(
                      value: reason.id,
                      child: Text(
                        reason.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  setState(() => _selectedReasonId = value);
                },
              ),
            const SizedBox(height: 12),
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
                onPressed: _selectedReasonId == null
                    ? null
                    : () {
                        Navigator.pop(
                          context,
                          RejectRequestResult(
                            rejectReasonId: _selectedReasonId!,
                            rejectReasonNotes: _notesController.text.trim(),
                          ),
                        );
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.rejectRequest),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
