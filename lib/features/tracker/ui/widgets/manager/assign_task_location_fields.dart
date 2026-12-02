import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_field.dart';

/// Area and customer pickers of a new task.
class AssignTaskLocationFields extends StatelessWidget {
  const AssignTaskLocationFields({
    super.key,
    required this.areaLabel,
    required this.customerLabel,
    required this.hasArea,
    required this.onPickArea,
    required this.onPickCustomer,
    this.areaOptional = false,
  });

  final String? areaLabel;
  final String? customerLabel;
  final bool hasArea;
  final VoidCallback onPickArea;
  final VoidCallback onPickCustomer;
  final bool areaOptional;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManagerPickerField(
          label: areaOptional ? l10n.areaOptionalFilter : l10n.areaRequired,
          hint: areaOptional ? l10n.allAreas : l10n.mustPickArea,
          valueText: areaLabel,
          onTap: onPickArea,
        ),
        const SizedBox(height: 16),
        ManagerPickerField(
          label: l10n.customerRequired,
          hint: areaOptional
              ? l10n.myAvailableCustomers
              : (hasArea ? l10n.mustPickCustomer : l10n.pickAreaFirst),
          valueText: customerLabel,
          onTap: onPickCustomer,
        ),
      ],
    );
  }
}
