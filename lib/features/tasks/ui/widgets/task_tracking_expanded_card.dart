import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskTrackingExpandedCard extends StatelessWidget {
  const TaskTrackingExpandedCard({
    super.key,
    required this.title,
    required this.elapsed,
    required this.onCollapse,
    required this.onStop,
  });

  final String title;
  final String elapsed;
  final VoidCallback onCollapse;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF171F2A) : Colors.white;

    return Material(
      color: surface,
      elevation: 4,
      shadowColor: AppColors.secondary.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: AppColors.secondary),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l10n.trackingPrefix}: $title',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onCollapse,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.keyboard_arrow_up_rounded,
                              size: 18,
                              color: isDark
                                  ? Colors.white54
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          elapsed,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                            color: isDark
                                ? Colors.white
                                : AppColors.onSurface,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: onStop,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          child: Text(
                            l10n.stop,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
