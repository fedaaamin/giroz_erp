import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_category_expand.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_score_summary_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Shared expandable KPI details (summary + categories + attributes).
class ManagerKpiScoreExpandableBody extends StatefulWidget {
  const ManagerKpiScoreExpandableBody({
    super.key,
    required this.score,
    required this.canEdit,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 32),
  });

  final ManagerKpiScore score;
  final bool canEdit;
  final EdgeInsets padding;

  @override
  State<ManagerKpiScoreExpandableBody> createState() =>
      _ManagerKpiScoreExpandableBodyState();
}

class _ManagerKpiScoreExpandableBodyState
    extends State<ManagerKpiScoreExpandableBody> {
  static final _dateFmt = DateFormat('d MMM yyyy');
  final Set<String> _openCats = {};
  final Set<String> _openAttrs = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final score = widget.score;

    return ListView(
      padding: widget.padding,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        ManagerKpiScoreSummaryCard(
          score: score,
          dateFmt: _dateFmt,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.details,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: isDark ? scheme.onSurface : AppColors.secondary,
          ),
        ),
        const SizedBox(height: 10),
        for (final cat in score.categories) ...[
          ManagerKpiCategoryExpand(
            category: cat,
            expanded: _openCats.contains(cat.id),
            openAttrs: _openAttrs,
            canEdit: widget.canEdit,
            isDark: isDark,
            scheme: scheme,
            l10n: l10n,
            onToggleCat: () => setState(() {
              if (_openCats.contains(cat.id)) {
                _openCats.remove(cat.id);
              } else {
                _openCats.add(cat.id);
              }
            }),
            onToggleAttr: (id) => setState(() {
              if (_openAttrs.contains(id)) {
                _openAttrs.remove(id);
              } else {
                _openAttrs.add(id);
              }
            }),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
