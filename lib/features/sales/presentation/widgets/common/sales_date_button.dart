import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_form_label.dart';

class SalesDateButton extends StatelessWidget {
  const SalesDateButton({
    super.key,
    required this.title,
    required this.label,
    required this.onTap,
  });

  final String title;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(title),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: salesFieldDecoration(context),
              child: Text(label),
            ),
          ),
        ),
      ],
    );
  }
}
