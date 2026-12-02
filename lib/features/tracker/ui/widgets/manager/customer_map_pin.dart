import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_map_label_pin.dart';

/// Customer marker. Selected is blue; the top debtor is outlined in red.
class CustomerMapPin extends StatelessWidget {
  const CustomerMapPin({
    super.key,
    required this.customer,
    required this.selected,
    required this.isTopDebt,
    required this.isAr,
    required this.topOutstandingLabel,
    required this.onTap,
  });

  final Customer customer;
  final bool selected;
  final bool isTopDebt;
  final bool isAr;
  final String topOutstandingLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final highlightDebt = isTopDebt && !selected;
    final name = customer.label(isAr);
    return ManagerMapLabelPin(
      label: highlightDebt ? '$name · $topOutstandingLabel' : name,
      icon: Icons.storefront,
      iconColor: selected ? TrackerColors.primary : TrackerColors.danger,
      iconSize: 30,
      labelBackground: selected ? TrackerColors.primary : TrackerColors.card,
      labelColor: selected
          ? Colors.white
          : (highlightDebt ? TrackerColors.danger : TrackerColors.text),
      labelBorder: highlightDebt
          ? Border.all(color: TrackerColors.danger, width: 1.5)
          : null,
      onTap: onTap,
    );
  }
}
