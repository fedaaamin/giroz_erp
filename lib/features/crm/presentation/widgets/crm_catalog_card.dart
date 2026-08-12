import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';

/// Shared catalog list card (icon + title + description + more).
class CrmCatalogCard extends StatelessWidget {
  const CrmCatalogCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onMore,
    required this.onTap,
    this.isErrorAccent = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onMore;
  final VoidCallback onTap;
  final bool isErrorAccent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isErrorAccent ? scheme.error : AppColors.secondary;

    return Material(
      color: isDark ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.8),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? scheme.surfaceContainerHigh
                      : const Color(0xFFDCE9FF),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: onMore,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: scheme.outline,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
