import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

enum KpiActivityKind { weightUpdate, comment, statusChange, targetUpdated, scoreLogged }

class KpiActivityItem {
  const KpiActivityItem({
    required this.kind,
    required this.actor,
    required this.timeKey,
    this.quote,
    this.statusBadgeKey,
  });

  final KpiActivityKind kind;
  final String actor;
  /// Raw time label (demo) or l10n key hint — display as-is for now.
  final String timeKey;
  final String? quote;
  final String? statusBadgeKey;

  IconData get icon => switch (kind) {
        KpiActivityKind.weightUpdate => Icons.edit_note_rounded,
        KpiActivityKind.comment => Icons.chat_bubble_outline_rounded,
        KpiActivityKind.statusChange => Icons.task_alt_rounded,
        KpiActivityKind.targetUpdated => Icons.flag_outlined,
        KpiActivityKind.scoreLogged => Icons.insights_outlined,
      };
}

List<KpiActivityItem> kpiActivitySeed(String managerName) {
  return [
    KpiActivityItem(
      kind: KpiActivityKind.weightUpdate,
      actor: 'Manager $managerName',
      timeKey: 'TODAY, 10:45',
      quote:
          'Adjusted attendance weighting to 15% of total score per Q2 update.',
    ),
    const KpiActivityItem(
      kind: KpiActivityKind.comment,
      actor: 'John Doe',
      timeKey: 'YESTERDAY',
    ),
    const KpiActivityItem(
      kind: KpiActivityKind.statusChange,
      actor: '',
      timeKey: '28 JUN',
      statusBadgeKey: 'pendingReview',
    ),
    KpiActivityItem(
      kind: KpiActivityKind.scoreLogged,
      actor: managerName,
      timeKey: '26 JUN, 14:20',
      quote: 'Logged mid-cycle score update after team review.',
    ),
    const KpiActivityItem(
      kind: KpiActivityKind.targetUpdated,
      actor: 'HR Ops',
      timeKey: '20 JUN, 09:10',
      quote: 'Target score raised from 85 to 92 for this cycle.',
    ),
    const KpiActivityItem(
      kind: KpiActivityKind.comment,
      actor: 'Sara Ahmed',
      timeKey: '15 JUN',
      quote: 'Please clarify overtime contribution in the final score.',
    ),
    const KpiActivityItem(
      kind: KpiActivityKind.statusChange,
      actor: '',
      timeKey: '10 JUN',
      statusBadgeKey: 'active',
    ),
    KpiActivityItem(
      kind: KpiActivityKind.weightUpdate,
      actor: 'Manager $managerName',
      timeKey: '01 JUN, 11:00',
      quote: 'Initial weight distribution set for Q2 KPI cycle.',
    ),
  ];
}

String kpiActivityTimeLabel(AppLocalizations l10n, String timeKey) {
  if (timeKey == 'YESTERDAY') return l10n.yesterday;
  return timeKey;
}

String kpiActivityStatusLabel(AppLocalizations l10n, String? key) {
  return switch (key) {
    'pendingReview' => l10n.pendingReview,
    'active' => l10n.activeLabel,
    _ => key ?? '',
  };
}

Widget kpiActivityTitle(
  BuildContext context,
  KpiActivityItem item,
) {
  final l10n = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  final base = TextStyle(fontSize: 14, color: scheme.onSurface);

  return switch (item.kind) {
    KpiActivityKind.weightUpdate => RichText(
        text: TextSpan(
          style: base,
          children: [
            TextSpan(
              text: item.actor,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
            ),
            TextSpan(text: ' ${l10n.kpiUpdatedWeight}'),
          ],
        ),
      ),
    KpiActivityKind.comment => RichText(
        text: TextSpan(
          style: base,
          children: [
            TextSpan(
              text: item.actor,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: l10n.addedAComment),
          ],
        ),
      ),
    KpiActivityKind.statusChange => RichText(
        text: TextSpan(
          style: base,
          children: [
            TextSpan(text: l10n.kpiStatusChangedTo),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  kpiActivityStatusLabel(l10n, item.statusBadgeKey),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    KpiActivityKind.targetUpdated => RichText(
        text: TextSpan(
          style: base,
          children: [
            TextSpan(
              text: item.actor,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
            ),
            TextSpan(text: ' ${l10n.kpiUpdatedTarget}'),
          ],
        ),
      ),
    KpiActivityKind.scoreLogged => RichText(
        text: TextSpan(
          style: base,
          children: [
            TextSpan(
              text: item.actor,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
            ),
            TextSpan(text: ' ${l10n.kpiLoggedScore}'),
          ],
        ),
      ),
  };
}

(Color bg, Color fg, Color? border) kpiActivityIconColors(
  BuildContext context,
  KpiActivityKind kind,
) {
  final scheme = Theme.of(context).colorScheme;
  return switch (kind) {
    KpiActivityKind.weightUpdate => (
        AppColors.secondary,
        scheme.onPrimary,
        null,
      ),
    KpiActivityKind.comment => (
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
        scheme.outlineVariant.withValues(alpha: 0.55),
      ),
    KpiActivityKind.statusChange => (
        AppColors.accentGreen.withValues(alpha: 0.12),
        AppColors.accentGreen,
        AppColors.accentGreen.withValues(alpha: 0.28),
      ),
    KpiActivityKind.targetUpdated => (
        AppColors.accentAmber.withValues(alpha: 0.14),
        AppColors.accentAmber,
        AppColors.accentAmber.withValues(alpha: 0.3),
      ),
    KpiActivityKind.scoreLogged => (
        AppColors.secondaryBright.withValues(alpha: 0.14),
        AppColors.secondaryBright,
        AppColors.secondaryBright.withValues(alpha: 0.3),
      ),
  };
}
