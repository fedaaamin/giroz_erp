import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/nav/hr_nav_tokens.dart';

class HrCenterFabItem extends StatelessWidget {
  const HrCenterFabItem({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelColor = selected ? HrNavTokens.active : HrNavTokens.inactive;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: HrNavTokens.fabSize,
              height: HrNavTokens.fabSize,
              decoration: BoxDecoration(
                color: HrNavTokens.fab,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: HrNavTokens.fab.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: selected
                    ? Border.all(color: Colors.white, width: 3)
                    : null,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
