import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

class IdentityCard extends StatelessWidget {
  const IdentityCard({
    super.key,
    required this.name,
    required this.customerNo,
    required this.address,
    required this.onMap,
    required this.start,
    required this.call,
    required this.directions,
    required this.l10n,
  });

  final String name;
  final String customerNo;
  final String address;
  final VoidCallback onMap;
  final Widget? start;
  final VoidCallback call;
  final VoidCallback directions;
  final TrackerL10n l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: TrackerColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TrackerColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: TrackerColors.primary,
                    ),
                  ),
                ),
                Material(
                  color: TrackerColors.fill,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onMap,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.location_on,
                        color: TrackerColors.textOnPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.storefront,
                  size: 16,
                  color: TrackerColors.textMuted,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    customerNo,
                    style: TextStyle(
                      fontSize: 14,
                      color: TrackerColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(
                  Icons.map_outlined,
                  size: 16,
                  color: TrackerColors.textMuted,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    address,
                    style: TextStyle(
                      fontSize: 14,
                      color: TrackerColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ?start,
            if (start != null) const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: call,
                    icon: const Icon(Icons.call, size: 18),
                    label: Text(l10n.call),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: directions,
                    icon: const Icon(Icons.directions, size: 18),
                    label: Text(l10n.directions),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: TrackerColors.text,
                      side: BorderSide(color: TrackerColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
