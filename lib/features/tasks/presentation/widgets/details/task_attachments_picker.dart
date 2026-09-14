import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskAttachmentsPicker extends StatelessWidget {
  const TaskAttachmentsPicker({
    super.key,
    required this.fileName,
    required this.onPickFile,
  });

  final String? fileName;
  final VoidCallback onPickFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    const primary = AppColors.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskFieldLabel(l10n.image),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: primary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Material(
                color: scheme.surfaceContainerHigh,
                child: InkWell(
                  onTap: onPickFile,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: primary.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    child: Text(
                      l10n.chooseFile,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    fileName ?? l10n.noFileChosen,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle:
                          fileName == null ? FontStyle.italic : FontStyle.normal,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: fileName == null
                      ? scheme.outlineVariant
                      : AppColors.accentGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
