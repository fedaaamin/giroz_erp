import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrProfileStatusCell extends StatelessWidget {
  const HrProfileStatusCell({
    super.key,
    required this.active,
    required this.scheme,
    required this.isDark,
  });

  final bool active;
  final ColorScheme scheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.status.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xFF006A60)
                    : scheme.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              active ? l10n.activeLabel : l10n.inactive,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: active
                    ? const Color(0xFF006A60)
                    : (isDark ? scheme.onSurface : AppColors.onSurface),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
