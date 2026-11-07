import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_category_tab.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrRequestsCategoryToggle extends StatelessWidget {
  const HrRequestsCategoryToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final HrRequestCategory value;
  final ValueChanged<HrRequestCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HrRequestsCategoryTab(
            label: l10n.hrRequestCategoryLeave,
            selected: value == HrRequestCategory.leave,
            onTap: () => onChanged(HrRequestCategory.leave),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '·',
              style: TextStyle(
                fontSize: 16,
                color: scheme.outlineVariant,
                height: 1,
              ),
            ),
          ),
          HrRequestsCategoryTab(
            label: l10n.hrRequestCategoryGeneral,
            selected: value == HrRequestCategory.general,
            onTap: () => onChanged(HrRequestCategory.general),
          ),
        ],
      ),
    );
  }
}
