import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_field.dart';

/// Salesman, areas and customer pickers of the itinerary form.
class ItineraryPickerFields extends StatelessWidget {
  const ItineraryPickerFields({
    super.key,
    required this.repLabel,
    required this.areasLabel,
    required this.hasAreas,
    required this.onPickRep,
    required this.onPickAreas,
    required this.onPickCustomer,
  });

  final String? repLabel;
  final String? areasLabel;
  final bool hasAreas;
  final VoidCallback onPickRep;
  final VoidCallback onPickAreas;
  final VoidCallback onPickCustomer;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManagerPickerField(
          label: l10n.salesmanRequired,
          hint: l10n.pickSalesman,
          valueText: repLabel,
          onTap: onPickRep,
        ),
        const SizedBox(height: 16),
        ManagerPickerField(
          label: l10n.areasRequired,
          hint: l10n.mustPickAreas,
          valueText: areasLabel,
          onTap: onPickAreas,
        ),
        const SizedBox(height: 16),
        ManagerPickerField(
          label: l10n.customerRequired,
          hint: hasAreas ? l10n.addStop : l10n.pickAreasFirst,
          onTap: onPickCustomer,
          trailingIcon: Icons.add,
        ),
      ],
    );
  }
}
