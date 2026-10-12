import 'dart:async';

import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_drop_target.dart';

class CrmStageRail extends StatefulWidget {
  const CrmStageRail({
    super.key,
    required this.state,
    required this.onSelect,
    required this.onAccept,
  });

  final CrmState state;
  final ValueChanged<CrmPipelineStageLookUp> onSelect;
  final Future<void> Function(LeadCard lead, CrmPipelineStageLookUp target)
  onAccept;

  @override
  State<CrmStageRail> createState() => CrmStageRailState();
}

class CrmStageRailState extends State<CrmStageRail> {
  static const _edgePx = 72.0;
  static const _scrollStep = 10.0;

  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  int _scrollDirection = 0;

  @override
  void dispose() {
    stopAutoScroll();
    _scrollController.dispose();
    super.dispose();
  }

  /// Auto-scroll stage list while a card is dragged near top/bottom edges.
  void handleDragPointer(Offset globalPosition) {
    if (!_scrollController.hasClients) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final local = box.globalToLocal(globalPosition);
    final nearRail =
        local.dx >= -100 && local.dx <= box.size.width + 40;
    if (!nearRail) {
      stopAutoScroll();
      return;
    }

    if (local.dy < _edgePx) {
      _startAutoScroll(-1);
    } else if (local.dy > box.size.height - _edgePx) {
      _startAutoScroll(1);
    } else {
      stopAutoScroll();
    }
  }

  void _startAutoScroll(int direction) {
    if (_scrollDirection == direction && _autoScrollTimer != null) return;
    _scrollDirection = direction;
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_scrollController.hasClients) return;
      final next = (_scrollController.offset + (_scrollStep * direction))
          .clamp(0.0, _scrollController.position.maxScrollExtent);
      if (next == _scrollController.offset) {
        stopAutoScroll();
        return;
      }
      _scrollController.jumpTo(next);
    });
  }

  void stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _scrollDirection = 0;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final state = widget.state;

    return Container(
      width: 76,
      margin: const EdgeInsets.fromLTRB(0, 8, 8, 8),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: DragTarget<LeadCard>(
        // Keep receiving drag moves over the whole rail for auto-scroll.
        onWillAcceptWithDetails: (_) => false,
        onMove: (details) => handleDragPointer(details.offset),
        onLeave: (_) => stopAutoScroll(),
        builder: (context, _, _) {
          return ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              for (final column in state.boardStages)
                CrmStageDropTarget(
                  stage: column.stage,
                  label: column.title,
                  count: state.countForStatus(column.id),
                  selected: state.stageFilter == column.id,
                  dragging: state.isDragging,
                  canAccept: state.isDragging
                      ? state.canDropOn(column)
                      : true,
                  willAccept: (card) {
                    final from = state.columnForStatus(card.statusId);
                    if (from == null) return false;
                    return StageTransitionPolicy.canDropForward(
                      fromStage: from.stage,
                      fromSortOrder: from.sortOrder,
                      toSortOrder: column.sortOrder,
                      sameColumn: from.id == column.id,
                    );
                  },
                  onSelect: () => widget.onSelect(column),
                  onAccept: (card, _) => widget.onAccept(card, column),
                ),
            ],
          );
        },
      ),
    );
  }
}
