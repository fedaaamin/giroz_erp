import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class MyRequestListStatusChip extends StatelessWidget {
  const MyRequestListStatusChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final lower = label.toLowerCase();
    final pending = lower.contains('pend') || lower.contains('wait');
    final approved = lower.contains('approv');
    final rejected = lower.contains('reject') ||
        lower.contains('denied') ||
        lower.contains('cancel');

    final Color bg;
    final Color fg;
    if (approved) {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF166534);
    } else if (rejected) {
      bg = const Color(0xFFFFDAD6);
      fg = const Color(0xFF93000A);
    } else if (pending) {
      bg = const Color(0xFFFFE8D1);
      fg = const Color(0xFF9A3412);
    } else {
      bg = const Color(0xFFE8F0FE);
      fg = AppColors.secondary;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
          height: 1.2,
        ),
      ),
    );
  }
}
