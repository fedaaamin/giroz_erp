import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';

class ReturnDateButton extends StatelessWidget {
  const ReturnDateButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: salesFieldDecoration(context).copyWith(
          suffixIcon: Icon(
            Icons.calendar_today_outlined,
            color: scheme.onSurfaceVariant,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
