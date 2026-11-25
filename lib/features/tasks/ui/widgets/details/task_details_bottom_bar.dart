import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDetailsBottomBar extends StatelessWidget {
  const TaskDetailsBottomBar({
    super.key,
    required this.onClose,
    required this.onSave,
    this.isEditing = false,
  });

  final VoidCallback onClose;
  final VoidCallback onSave;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!isEditing) return const SizedBox.shrink();

    return Material(
      color: isDark ? const Color(0xFF121820) : Colors.white,
      elevation: 8,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              IconButton.outlined(
                onPressed: onClose,
                tooltip: l10n.close,
                style: IconButton.styleFrom(
                  foregroundColor: isDark
                      ? Colors.white70
                      : AppColors.onSurfaceVariant,
                  side: BorderSide(
                    color: isDark ? Colors.white24 : const Color(0xFFD5DEEA),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.close_rounded),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: onSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      l10n.saveChanges,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
