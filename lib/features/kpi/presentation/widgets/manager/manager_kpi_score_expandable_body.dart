import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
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
        _SummaryCard(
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
          _CategoryExpand(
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.score,
    required this.dateFmt,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final ManagerKpiScore score;
  final DateFormat dateFmt;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final range =
        '${dateFmt.format(score.startDate)} - ${dateFmt.format(score.endDate)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : AppColors.backgroundDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.summary,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          _row(l10n.status, score.statusName),
          _row(l10n.total, '${score.totalScore ?? '—'}'),
          _row(l10n.employeeScore, '${score.totalEmployeeScore ?? '—'}'),
          _row(l10n.managerScore, '${score.totalManagerScore ?? '—'}'),
          _row(l10n.date, range),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryExpand extends StatelessWidget {
  const _CategoryExpand({
    required this.category,
    required this.expanded,
    required this.openAttrs,
    required this.canEdit,
    required this.isDark,
    required this.scheme,
    required this.l10n,
    required this.onToggleCat,
    required this.onToggleAttr,
  });

  final ManagerKpiCategory category;
  final bool expanded;
  final Set<String> openAttrs;
  final bool canEdit;
  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;
  final VoidCallback onToggleCat;
  final void Function(String id) onToggleAttr;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : AppColors.backgroundDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleCat,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      category.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: isDark ? scheme.onSurface : AppColors.secondary,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${category.totalWeight ?? '—'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Divider(
              height: 1,
              thickness: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
            for (final attr in category.attributes)
              _AttributeExpand(
                attribute: attr,
                expanded: openAttrs.contains(attr.id),
                canEdit: canEdit,
                l10n: l10n,
                scheme: scheme,
                onToggle: () => onToggleAttr(attr.id),
              ),
          ],
        ],
      ),
    );
  }
}

class _AttributeExpand extends StatelessWidget {
  const _AttributeExpand({
    required this.attribute,
    required this.expanded,
    required this.canEdit,
    required this.l10n,
    required this.scheme,
    required this.onToggle,
  });

  final ManagerKpiAttribute attribute;
  final bool expanded;
  final bool canEdit;
  final AppLocalizations l10n;
  final ColorScheme scheme;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onToggle,
          title: Text(
            attribute.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('${l10n.weight}: ${attribute.weight ?? '—'}'),
          trailing: Icon(
            expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: canEdit
                ? _EditableAttributeFields(attribute: attribute)
                : _ReadonlyAttributeFields(attribute: attribute, l10n: l10n),
          ),
      ],
    );
  }
}

class _ReadonlyAttributeFields extends StatelessWidget {
  const _ReadonlyAttributeFields({
    required this.attribute,
    required this.l10n,
  });

  final ManagerKpiAttribute attribute;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final a = attribute;
    return Column(
      children: [
        _Ro(label: l10n.descriptionLabel, value: a.description, maxLines: 3),
        const SizedBox(height: 10),
        _Ro(label: l10n.weight, value: '${a.weight ?? ''}'),
        const SizedBox(height: 10),
        _Ro(label: l10n.minLabel, value: '${a.minAcceptedScore ?? ''}'),
        const SizedBox(height: 10),
        _Ro(label: l10n.employeeScore, value: '${a.employeeScore ?? ''}'),
        const SizedBox(height: 10),
        _Ro(
          label: l10n.employeeScorePercent,
          value: a.employeeScorePercent?.toStringAsFixed(3) ?? '',
        ),
        const SizedBox(height: 10),
        _Ro(label: l10n.employeeComment, value: a.employeeComment, maxLines: 3),
        const SizedBox(height: 10),
        _Ro(label: l10n.managerScore, value: '${a.managerScore ?? ''}'),
        const SizedBox(height: 10),
        _Ro(
          label: l10n.managerScorePercent,
          value: a.managerScorePercent?.toStringAsFixed(3) ?? '',
        ),
        const SizedBox(height: 10),
        _Ro(label: l10n.managerComment, value: a.managerComment, maxLines: 3),
      ],
    );
  }
}

class _EditableAttributeFields extends StatefulWidget {
  const _EditableAttributeFields({required this.attribute});

  final ManagerKpiAttribute attribute;

  @override
  State<_EditableAttributeFields> createState() =>
      _EditableAttributeFieldsState();
}

class _EditableAttributeFieldsState extends State<_EditableAttributeFields> {
  late final TextEditingController _mgrScore;
  late final TextEditingController _mgrPercent;
  late final TextEditingController _mgrComment;

  @override
  void initState() {
    super.initState();
    final a = widget.attribute;
    _mgrScore = TextEditingController(text: a.managerScore?.toString() ?? '');
    _mgrPercent = TextEditingController(
      text: a.managerScorePercent?.toStringAsFixed(
            (a.managerScorePercent ?? 0) % 1 == 0 ? 0 : 3,
          ) ??
          '0',
    );
    _mgrComment = TextEditingController(text: a.managerComment);
  }

  @override
  void didUpdateWidget(covariant _EditableAttributeFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attribute.id != widget.attribute.id) {
      final a = widget.attribute;
      _mgrScore.text = a.managerScore?.toString() ?? '';
      _mgrPercent.text = a.managerScorePercent?.toStringAsFixed(
            (a.managerScorePercent ?? 0) % 1 == 0 ? 0 : 3,
          ) ??
          '0';
      _mgrComment.text = a.managerComment;
    }
  }

  @override
  void dispose() {
    _mgrScore.dispose();
    _mgrPercent.dispose();
    _mgrComment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final updated = widget.attribute.copyWith(
      managerScore: int.tryParse(_mgrScore.text.trim()),
      managerScorePercent: double.tryParse(_mgrPercent.text.trim()),
      managerComment: _mgrComment.text.trim(),
    );
    await context.read<ManagerKpiDetailCubit>().saveAttribute(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = widget.attribute;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Ro(label: l10n.descriptionLabel, value: a.description, maxLines: 3),
        const SizedBox(height: 10),
        _Ro(label: l10n.weight, value: '${a.weight ?? ''}'),
        const SizedBox(height: 10),
        _Ro(label: l10n.minLabel, value: '${a.minAcceptedScore ?? ''}'),
        const SizedBox(height: 10),
        _Ro(label: l10n.employeeScore, value: '${a.employeeScore ?? ''}'),
        const SizedBox(height: 10),
        _Ro(
          label: l10n.employeeScorePercent,
          value: a.employeeScorePercent?.toStringAsFixed(3) ?? '',
        ),
        const SizedBox(height: 10),
        _Ro(label: l10n.employeeComment, value: a.employeeComment, maxLines: 3),
        const SizedBox(height: 10),
        _Edit(
          label: l10n.managerScore,
          controller: _mgrScore,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 10),
        _Edit(
          label: l10n.managerScorePercent,
          controller: _mgrPercent,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 10),
        _Edit(
          label: l10n.managerComment,
          controller: _mgrComment,
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(backgroundColor: AppColors.secondary),
            child: Text(l10n.confirm),
          ),
        ),
      ],
    );
  }
}

class _Ro extends StatelessWidget {
  const _Ro({
    required this.label,
    required this.value,
    this.maxLines = 1,
  });

  final String label;
  final String value;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: AppColors.onSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
      ),
      child: Text(
        value.trim().isEmpty ? '—' : value,
        maxLines: maxLines,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _Edit extends StatelessWidget {
  const _Edit({
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: AppColors.onSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.7),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
