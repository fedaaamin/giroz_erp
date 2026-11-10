import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_detail_input_field.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_detail_meta_pill.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EmployeeKpiAttributeBlock extends StatefulWidget {
  const EmployeeKpiAttributeBlock({
    super.key,
    required this.attribute,
    required this.isAr,
    required this.scheme,
    required this.l10n,
    this.canEditManagerScores = false,
    this.onManagerScoreChanged,
    this.onManagerCommentChanged,
  });

  final KpiScoreAttributeModel attribute;
  final bool isAr;
  final ColorScheme scheme;
  final AppLocalizations l10n;
  final bool canEditManagerScores;
  final ValueChanged<String>? onManagerScoreChanged;
  final ValueChanged<String>? onManagerCommentChanged;

  @override
  State<EmployeeKpiAttributeBlock> createState() =>
      _EmployeeKpiAttributeBlockState();
}

class _EmployeeKpiAttributeBlockState extends State<EmployeeKpiAttributeBlock> {
  late final TextEditingController _employeeScore;
  late final TextEditingController _employeePercent;
  late final TextEditingController _employeeComment;
  late final TextEditingController _managerScore;
  late final TextEditingController _managerPercent;
  late final TextEditingController _managerComment;
  bool _isSyncingFields = false;

  @override
  void initState() {
    super.initState();
    _employeeScore = TextEditingController();
    _employeePercent = TextEditingController();
    _employeeComment = TextEditingController();
    _managerScore = TextEditingController();
    _managerPercent = TextEditingController();
    _managerComment = TextEditingController();
    _fillControllers(widget.attribute);
    _managerScore.addListener(_onManagerScoreEdited);
    _managerPercent.addListener(_onManagerPercentEdited);
    _managerComment.addListener(_emitManagerComment);
  }

  @override
  void didUpdateWidget(covariant EmployeeKpiAttributeBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attribute != widget.attribute) {
      _fillControllers(widget.attribute);
    }
  }

  @override
  void dispose() {
    _managerScore.removeListener(_onManagerScoreEdited);
    _managerPercent.removeListener(_onManagerPercentEdited);
    _managerComment.removeListener(_emitManagerComment);
    _employeeScore.dispose();
    _employeePercent.dispose();
    _employeeComment.dispose();
    _managerScore.dispose();
    _managerPercent.dispose();
    _managerComment.dispose();
    super.dispose();
  }

  void _fillControllers(KpiScoreAttributeModel attribute) {
    _isSyncingFields = true;
    _employeeScore.text = attribute.employeeScore?.toString() ?? '';
    _employeePercent.text = _formatPercentLabel(attribute.employeeScorePercent);
    _employeeComment.text = attribute.employeeComment ?? '';
    _managerScore.text = attribute.managerScore?.toString() ?? '';
    // Editable percent = bare number so typing updates score cleanly.
    _managerPercent.text = widget.canEditManagerScores
        ? _percentText(attribute.managerScorePercent)
        : _formatPercentLabel(attribute.managerScorePercent);
    _managerComment.text = attribute.managerComment ?? '';
    _isSyncingFields = false;
  }

  String _formatPercentLabel(double? value) {
    final text = _percentText(value);
    if (text.isEmpty) return '';
    return '$text%';
  }

  double? _parsePercentInput(String raw) {
    final cleaned = raw.trim().replaceAll('%', '').trim();
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  void _setControllerText(TextEditingController controller, String text) {
    if (controller.text == text) return;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _onManagerScoreEdited() {
    if (_isSyncingFields) return;
    _isSyncingFields = true;
    _clampScoreToWeightAndSyncPercent();
    _isSyncingFields = false;
    widget.onManagerScoreChanged?.call(_managerScore.text);
  }

  void _onManagerPercentEdited() {
    if (_isSyncingFields) return;
    _isSyncingFields = true;
    _clampPercentAndSyncScore();
    _isSyncingFields = false;
    widget.onManagerScoreChanged?.call(_managerScore.text);
  }

  void _emitManagerComment() {
    widget.onManagerCommentChanged?.call(_managerComment.text);
  }

  void _clampScoreToWeightAndSyncPercent() {
    final weight = widget.attribute.weight;
    final score = int.tryParse(_managerScore.text.trim());
    if (weight == null || weight <= 0 || score == null) {
      if (_managerPercent.text.isNotEmpty) {
        _setControllerText(_managerPercent, '');
      }
      return;
    }

    final cappedScore = score > weight ? weight : (score < 0 ? 0 : score);
    if (cappedScore != score) {
      _setControllerText(_managerScore, '$cappedScore');
    }

    final percent = (cappedScore / weight) * 100;
    final percentText = widget.canEditManagerScores
        ? _percentText(percent)
        : '${_percentText(percent)}%';
    _setControllerText(_managerPercent, percentText);
  }

  void _clampPercentAndSyncScore() {
    final weight = widget.attribute.weight;
    final percent = _parsePercentInput(_managerPercent.text);
    if (percent == null) {
      _setControllerText(_managerScore, '');
      return;
    }
    if (weight == null || weight <= 0) return;

    final cappedPercent = percent.clamp(0, 100).toDouble();
    // score = percent of weight (API still stores ManagerScore number)
    final score = ((cappedPercent / 100) * weight).round().clamp(0, weight);
    _setControllerText(_managerScore, '$score');
  }

  @override
  Widget build(BuildContext context) {
    final attribute = widget.attribute;
    final l10n = widget.l10n;
    final scheme = widget.scheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canEditManager = widget.canEditManagerScores;
    final empty = l10n.notAvailable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                attribute.displayName(widget.isAr),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ),
            if (!canEditManager)
              Text(
                l10n.readOnly,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            KpiDetailMetaPill(
              text: '${l10n.weight}: ${attribute.weight ?? empty}',
              isDark: isDark,
              scheme: scheme,
            ),
            KpiDetailMetaPill(
              text:
                  '${l10n.minLabel}: ${attribute.minAcceptedScore ?? empty}',
              isDark: isDark,
              scheme: scheme,
            ),
          ],
        ),
        KpiDetailInputField(
          label: l10n.employeeScore,
          controller: _employeeScore,
          readOnly: true,
        ),
        KpiDetailInputField(
          label: l10n.employeeScorePercent,
          controller: _employeePercent,
          readOnly: true,
        ),
        KpiDetailInputField(
          label: l10n.employeeComment,
          controller: _employeeComment,
          readOnly: true,
          maxLines: 3,
        ),
        KpiDetailInputField(
          label: l10n.managerScore,
          controller: _managerScore,
          readOnly: !canEditManager,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        KpiDetailInputField(
          label: l10n.managerScorePercent,
          controller: _managerPercent,
          readOnly: !canEditManager,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: canEditManager
              ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
              : null,
          suffixText: canEditManager ? '%' : null,
        ),
        KpiDetailInputField(
          label: l10n.managerComment,
          controller: _managerComment,
          readOnly: !canEditManager,
          maxLines: 3,
        ),
      ],
    );
  }

  String _percentText(double? value) {
    if (value == null) return '';
    final decimals = value % 1 == 0 ? 0 : 1;
    return value.toStringAsFixed(decimals);
  }
}
