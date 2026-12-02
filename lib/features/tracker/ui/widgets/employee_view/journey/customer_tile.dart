import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/customer_360_page.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/customer_tile_badge.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/customer_tile_meta.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_chip_tone.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_status_chip.dart';

class CustomerTile extends StatelessWidget {
  const CustomerTile({
    super.key,
    required this.customer,
    required this.stop,
    required this.l10n,
    required this.isAr,
    this.assignedTasks = const [],
    this.topOutstanding = false,
  });

  final Customer customer;
  final JourneyStop stop;
  final TrackerL10n l10n;
  final bool isAr;
  final List<AssignedTask> assignedTasks;
  final bool topOutstanding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final done = stop.status == VisitStatus.completed;
    final hasTasks = assignedTasks.isNotEmpty;
    final tone = switch (stop.status) {
      VisitStatus.completed => TrackerChipTone.success,
      VisitStatus.checkedIn => TrackerChipTone.accent,
      VisitStatus.planned => TrackerChipTone.neutral,
    };
    final label = switch (stop.status) {
      VisitStatus.completed => l10n.done,
      VisitStatus.checkedIn => l10n.inVisit,
      VisitStatus.planned => l10n.planned,
    };
    final badgeColor = done
        ? AppColors.accentGreen
        : topOutstanding
        ? AppColors.danger
        : AppColors.secondary;
    final titleColor = done
        ? (isDark ? scheme.onSurfaceVariant : AppColors.onSurfaceVariant)
        : (isDark ? scheme.onSurface : AppColors.onSurface);
    final muted = isDark ? scheme.onSurfaceVariant : AppColors.onSurfaceVariant;

    return TrackerCard(
      soft: false,
      padding: EdgeInsets.zero,
      onTap: () => TrackerNavigator.push(
        context,
        Customer360Page(customerId: customer.id),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: badgeColor,
              child: const SizedBox(width: 4),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (topOutstanding && !done) ...[
                      Row(
                        children: [
                          const Icon(
                            Icons.priority_high_rounded,
                            size: 16,
                            color: AppColors.danger,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              l10n.topOutstanding,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                          TrackerStatusChip(
                            label: Money.format(customer.balance),
                            tone: TrackerChipTone.danger,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomerTileBadge(
                          color: badgeColor,
                          done: done,
                          hasTasks: hasTasks,
                          topOutstanding: topOutstanding,
                          sequence: stop.sequence,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customer.label(isAr),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: titleColor,
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                customer.address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: muted, fontSize: 12),
                              ),
                              if (done) ...[
                                const SizedBox(height: 4),
                                Text(
                                  l10n.routeStopCompleted,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.accentGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ] else if (hasTasks) ...[
                                const SizedBox(height: 4),
                                Text(
                                  assignedTasks
                                      .map((t) => t.title)
                                      .join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TrackerStatusChip(label: label, tone: tone),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CustomerTileMeta(
                          icon: Icons.place_outlined,
                          text: AppFormat.km(customer.distanceKm),
                        ),
                        CustomerTileMeta(
                          icon: Icons.account_balance_wallet_outlined,
                          text: Money.format(customer.balance),
                          highlight: topOutstanding && !done,
                        ),
                        CustomerTileMeta(
                          icon: Icons.history_rounded,
                          text: customer.lastVisit == null
                              ? '—'
                              : AppFormat.date(customer.lastVisit!),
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
