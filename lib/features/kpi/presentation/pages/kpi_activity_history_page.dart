import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/kpi_activity.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/kpi_activity_timeline.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class KpiActivityHistoryPage extends StatelessWidget {
  const KpiActivityHistoryPage({
    super.key,
    required this.kpiTitle,
    required this.activities,
  });

  final String kpiTitle;
  final List<KpiActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.secondary,
            ),
          ),
          title: Text(
            l10n.historyAndActivity,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Text(
              kpiTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.kpiActivityCount(activities.length),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            KpiActivityTimeline(items: activities),
          ],
        ),
      ),
    );
  }
}
