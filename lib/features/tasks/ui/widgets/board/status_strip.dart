import 'package:flutter/material.dart';

class StatusStrip extends StatelessWidget {
  const StatusStrip({
    super.key,
    required this.label,
    required this.count,
    required this.accent,
    required this.showBorder,
    required this.onTap,
    required this.onAccept,
  });

  final String label;
  final int count;
  final Color accent;
  final bool showBorder;
  final VoidCallback onTap;
  final ValueChanged<String> onAccept;

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => onAccept(d.data),
      builder: (context, candidate, _) {
        final over = candidate.isNotEmpty;
        return Material(
          color: accent.withValues(alpha: over ? 0.28 : 0.1),
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: showBorder
                    ? Border(
                        bottom: BorderSide(
                          color: Colors.black.withValues(alpha: 0.06),
                        ),
                      )
                    : null,
              ),
              child: Stack(
                children: [
                  Center(
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: over ? FontWeight.w900 : FontWeight.w800,
                          letterSpacing: over ? 1.2 : 0.6,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 6,
                    child: Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerLowest
                            .withValues(alpha: 0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
