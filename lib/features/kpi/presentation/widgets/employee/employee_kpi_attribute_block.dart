import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_score_models.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EmployeeKpiAttributeBlock extends StatelessWidget {
  const EmployeeKpiAttributeBlock({
    super.key,
    required this.attribute,
    required this.isAr,
    required this.scheme,
    required this.l10n,
  });

  final KpiScoreAttributeModel attribute;
  final bool isAr;
  final ColorScheme scheme;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final readOnly = !attribute.isEditable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                attribute.displayName(isAr),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
            ),
            if (readOnly)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  l10n.readOnly,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB45309),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _Pill(text: '${l10n.weight}: ${attribute.weight ?? '—'}'),
            _Pill(
              text:
                  '${l10n.minLabel}: ${attribute.minAcceptedScore ?? '—'}',
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ReadonlyField(
          label: l10n.employeeScore,
          value: attribute.employeeScore?.toString() ?? '',
        ),
        const SizedBox(height: 10),
        _ReadonlyField(
          label: l10n.employeeScorePercent,
          value: attribute.employeeScorePercent == null
              ? ''
              : attribute.employeeScorePercent!.toStringAsFixed(
                  attribute.employeeScorePercent! % 1 == 0 ? 0 : 1,
                ),
        ),
        const SizedBox(height: 10),
        _ReadonlyField(
          label: l10n.employeeComment,
          value: attribute.employeeComment ?? '',
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        _ReadonlyField(
          label: l10n.managerScore,
          value: attribute.managerScore?.toString() ?? '',
        ),
        const SizedBox(height: 10),
        _ReadonlyField(
          label: l10n.managerScorePercent,
          value: attribute.managerScorePercent == null
              ? ''
              : attribute.managerScorePercent!.toStringAsFixed(
                  attribute.managerScorePercent! % 1 == 0 ? 0 : 1,
                ),
        ),
        const SizedBox(height: 10),
        _ReadonlyField(
          label: l10n.managerComment,
          value: attribute.managerComment ?? '',
          maxLines: 3,
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2F7),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF5B6472),
        ),
      ),
    );
  }
}

class _ReadonlyField extends StatelessWidget {
  const _ReadonlyField({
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
        prefixText: label,
        // labelText: label,
        // labelStyle: TextStyle(
        //   color: Colors.white.withValues(alpha: 0.85),
        //   fontWeight: FontWeight.w600,
        // ),
        prefixStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontWeight: FontWeight.w600,
          ),
        suffix:  Text(
          value.isEmpty ? '—' : value,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        filled: true,
        fillColor: AppColors.secondary,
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
      // child: Padding(
      //   padding: const EdgeInsets.only(left: 80),
      //   child: Text(
      //     value.isEmpty ? '—' : value,
      //     maxLines: maxLines,
      //     style: const TextStyle(
      //       fontSize: 14,
      //       fontWeight: FontWeight.w600,
      //       color: Colors.white,
      //     ),
      //   ),
      // ),
    );
  }
}
