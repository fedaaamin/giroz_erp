import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_record.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_activity.dart';
import 'package:giroz_erp/features/kpi/presentation/pages/kpi_activity_history_page.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/details/kpi_details_app_bar.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/details/kpi_details_hero_header.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/details/kpi_goal_progress_card.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/details/kpi_metric_breakdown.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/details/kpi_section_title.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/kpi_activity_timeline.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class KpiDetailsPage extends StatelessWidget {
  const KpiDetailsPage({super.key, required this.record});

  final KpiRecord record;

  static final _dateFmt = DateFormat('d MMM yyyy');
  static const _previewCount = 3;

  @override
  Widget build(BuildContext context) {
    final range =
        '${_dateFmt.format(record.startDate)} - ${_dateFmt.format(record.endDate)}';
    final activities = kpiActivitySeed(record.managerName);
    final preview = activities.take(_previewCount).toList(growable: false);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            const KpiDetailsAppBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                children: [
                  KpiDetailsHeroHeader(
                    title: record.title,
                    dateRange: range,
                    status: record.status,
                  ),
                  const SizedBox(height: 20),
                  KpiGoalProgressCard(
                    progress: record.progressPercent,
                    targetScore: record.targetScore,
                    currentScore: record.currentScore,
                  ),
                  const SizedBox(height: 24),
                  KpiSectionTitle(
                    label: AppLocalizations.of(context).metricBreakdown,
                  ),
                  const SizedBox(height: 12),
                  const KpiMetricBreakdownGrid(),
                  const SizedBox(height: 24),
                  KpiSectionTitle(
                    label: AppLocalizations.of(context).historyAndActivity,
                    trailing: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          AppPageRoute<void>(
                            builder: (_) => KpiActivityHistoryPage(
                              kpiTitle: record.title,
                              activities: activities,
                            ),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.secondary,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        AppLocalizations.of(context).viewAll,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  KpiActivityTimeline(items: preview),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
