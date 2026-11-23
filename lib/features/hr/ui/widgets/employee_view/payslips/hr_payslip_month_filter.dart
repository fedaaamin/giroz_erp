import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayslipMonthFilter extends StatelessWidget {
  const HrPayslipMonthFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int? selected;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(l10n.all),
              selected: selected == null,
              onSelected: (_) => onChanged(null),
              selectedColor: AppColors.secondary.withValues(alpha: 0.15),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: selected == null
                    ? AppColors.secondary
                    : scheme.onSurfaceVariant,
              ),
              side: BorderSide(
                color: selected == null
                    ? AppColors.secondary
                    : scheme.outlineVariant.withValues(alpha: 0.6),
              ),
              showCheckmark: false,
            ),
          ),
          for (var m = 1; m <= 12; m++)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(DateFormat.MMM(locale).format(DateTime(2020, m))),
                selected: selected == m,
                onSelected: (_) => onChanged(m),
                selectedColor: AppColors.secondary.withValues(alpha: 0.15),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: selected == m
                      ? AppColors.secondary
                      : scheme.onSurfaceVariant,
                ),
                side: BorderSide(
                  color: selected == m
                      ? AppColors.secondary
                      : scheme.outlineVariant.withValues(alpha: 0.6),
                ),
                showCheckmark: false,
              ),
            ),
        ],
      ),
    );
  }
}
