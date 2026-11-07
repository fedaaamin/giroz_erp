import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<String?> showHrRequestsSearchSheet({
  required BuildContext context,
  required String initialQuery,
  String? hintText,
}) async {
  final ctrl = TextEditingController(text: initialQuery);
  final applied = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final l10n = AppLocalizations.of(ctx);
      final inset = MediaQuery.viewInsetsOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.searchRequests,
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
              TextField(
                controller: ctrl,
                autofocus: true,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: hintText ?? l10n.searchRequestsHint,
                  hintStyle: const TextStyle(overflow: TextOverflow.ellipsis),
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onSubmitted: (v) => Navigator.pop(ctx, v),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, ctrl.text),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                ),
                child: Text(l10n.apply),
              ),
            ],
          ),
        ),
      );
    },
  );
  Future<void>.delayed(const Duration(milliseconds: 350), ctrl.dispose);
  return applied;
}
