import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';

class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.qty, required this.onQty});

  final num qty;
  final ValueChanged<num> onQty;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: TrackerColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => onQty(qty + 1),
            child: const SizedBox(
              width: 32,
              height: 40,
              child: Icon(Icons.add, size: 18),
            ),
          ),
          SizedBox(
            width: 28,
            child: Text(
              AppFormat.qty(qty),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          InkWell(
            onTap: () => onQty(qty - 1),
            child: const SizedBox(
              width: 32,
              height: 40,
              child: Icon(Icons.remove, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
