import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';

class CrmStageDropTarget extends StatelessWidget {
  const CrmStageDropTarget({
    super.key,
    required this.stage,
    required this.count,
    required this.selected,
    required this.dragging,
    required this.canAccept,
    required this.onSelect,
    required this.onAccept,
  });

  final LeadStage stage;
  final int count;
  final bool selected;
  final bool dragging;
  final bool canAccept;
  final VoidCallback onSelect;
  final Future<void> Function(Lead lead, LeadStage target) onAccept;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLose = stage == LeadStage.closedLost;

    return DragTarget<Lead>(
      onWillAcceptWithDetails: (details) {
        final from = details.data.stage;
        return StageTransitionPolicy.canDrop(from: from, to: stage);
      },
      onAcceptWithDetails: (details) => onAccept(details.data, stage),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        final invalidDuringDrag = dragging && !canAccept;
        final validGlow = dragging && canAccept;

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: invalidDuringDrag ? 0.3 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: hovering && canAccept
                  ? const Color(0xFF4EDEA3).withValues(alpha: 0.18)
                  : selected
                      ? AppColors.secondary.withValues(alpha: 0.1)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: validGlow
                    ? (hovering
                        ? const Color(0xFF4EDEA3)
                        : AppColors.secondary.withValues(alpha: 0.55))
                    : selected
                        ? AppColors.secondary
                        : Colors.transparent,
                width: validGlow || selected ? 2 : 1,
              ),
              boxShadow: validGlow
                  ? [
                      BoxShadow(
                        color: AppColors.secondary.withValues(alpha: 0.25),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: InkWell(
              onTap: onSelect,
              borderRadius: BorderRadius.circular(14),
              child: Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: count > 0
                          ? AppColors.secondaryBright
                          : scheme.outlineVariant,
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: count > 0
                            ? Colors.white
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      stage.railLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: isLose
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (invalidDuringDrag)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Icon(
                        Icons.block,
                        size: 14,
                        color: scheme.onSurfaceVariant,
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
