import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_activity_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class MyProfileDashboardActivityCard extends StatelessWidget {
  const MyProfileDashboardActivityCard({
    super.key,
    required this.summary,
  });

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = DateFormat.MMMd().add_Hm();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.attendance,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          MyProfileDashboardActivityTile(
            icon: Icons.login_rounded,
            label: l10n.hrCheckIn,
            value: _format(summary.lastCheckIn, fmt),
            accent: AppColors.accentGreen,
          ),
          MyProfileDashboardActivityTile(
            icon: Icons.logout_rounded,
            label: l10n.hrCheckOut,
            value: _format(summary.lastCheckOut, fmt),
            accent: AppColors.accentAmber,
          ),
        ],
      ),
    );
  }

  String _format(DateTime? value, DateFormat format) {
    if (value == null) return '—';
    return format.format(value.toLocal());
  }
}
