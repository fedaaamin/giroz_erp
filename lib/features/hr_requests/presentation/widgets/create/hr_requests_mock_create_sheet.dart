import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_req_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<HrRequest?> showHrRequestsMockCreateSheet({
  required BuildContext context,
}) async {
  final name = TextEditingController();
  final type = TextEditingController(
    text: Localizations.localeOf(context).languageCode == 'ar'
        ? 'إجازة سنوية'
        : 'Annual Leave',
  );
  final note = TextEditingController();
  final created = await showModalBottomSheet<HrRequest>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final inset = MediaQuery.viewInsetsOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
          ),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hrReqText(context, 'New Request'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  children: [
                    TextField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: hrReqText(context, 'Employee name'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: type,
                      decoration: InputDecoration(
                        labelText: hrReqText(context, 'Request type'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: note,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: hrReqText(context, 'Description'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final n = name.text.trim();
                      if (n.isEmpty) return;
                      Navigator.pop(
                        ctx,
                        HrRequest(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          code:
                              '#RQ-${DateTime.now().millisecondsSinceEpoch % 10000}',
                          employeeName: n,
                          department: 'General',
                          type: type.text.trim().isEmpty
                              ? 'General'
                              : type.text.trim(),
                          status: HrRequestStatus.pending,
                          description: note.text.trim().isEmpty
                              ? AppLocalizations.of(ctx).requestSubmitted
                              : note.text.trim(),
                          italicNote: true,
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(hrReqText(context, 'Submit Request')),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  Future<void>.delayed(const Duration(milliseconds: 350), () {
    name.dispose();
    type.dispose();
    note.dispose();
  });
  return created;
}
