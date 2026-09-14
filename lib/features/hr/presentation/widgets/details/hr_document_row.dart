import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';


class HrDocumentRow extends StatelessWidget {
  const HrDocumentRow({super.key, 
    required this.doc,
    required this.scheme,
    required this.isDark,
    required this.onDownload,
  });

  final HrDocItem doc;
  final ColorScheme scheme;
  final bool isDark;
  final VoidCallback onDownload;

  (Color, Color) get _colors => switch (doc.tone) {
        HrDocTone.error => (
            AppColors.danger.withValues(alpha: 0.12),
            AppColors.danger,
          ),
        HrDocTone.secondary => (
            const Color(0xFFD5E3FC).withValues(alpha: 0.5),
            const Color(0xFF515F74),
          ),
        HrDocTone.primary => (
            const Color(0xFFDBE1FF).withValues(alpha: 0.6),
            const Color(0xFF004AC6),
          ),
        HrDocTone.muted => (
            const Color(0xFFD8E3FB),
            const Color(0xFF515F74),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.$1,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(doc.icon, color: colors.$2, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.name.mock(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  doc.meta.mock(context),
                  style: TextStyle(
                    fontSize: 10,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDownload,
            icon: Icon(
              Icons.download_rounded,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
