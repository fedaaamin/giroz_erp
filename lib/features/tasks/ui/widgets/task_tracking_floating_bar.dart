import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tasks/logic/task_timer_sync.dart';
import 'package:giroz_erp/features/tasks/logic/task_timer_tracker.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_tracking_collapsed_chip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_tracking_expanded_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Draggable timer chip below app bar; tap expands details + Stop.
class TaskTrackingFloatingBar extends StatefulWidget {
  const TaskTrackingFloatingBar({super.key});

  @override
  State<TaskTrackingFloatingBar> createState() =>
      _TaskTrackingFloatingBarState();
}

class _TaskTrackingFloatingBarState extends State<TaskTrackingFloatingBar> {
  static const double _edgePad = 8;
  static const double _collapsedWidth = 130;
  static const double _expandedWidth = 280;
  static const double _approxHeight = 56;
  static const double _dragSlop = 8;

  bool _expanded = false;
  String? _lastActiveTaskId;
  Offset? _offset;
  Offset? _pointerStart;
  Offset _dragAccum = Offset.zero;
  bool _dragging = false;
  final GlobalKey _barKey = GlobalKey();

  void _collapse() {
    if (!_expanded) return;
    setState(() => _expanded = false);
  }

  void _expand() {
    if (_expanded) return;
    setState(() => _expanded = true);
  }

  Future<void> _stop() async {
    final result = await stopTaskTimerAndSync();
    if (!mounted) return;
    setState(() => _expanded = false);
    final error = result?.errorMessage;
    if (error != null && error.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Offset _defaultOffset(Size screen, EdgeInsets padding) {
    final width = _expanded ? _expandedWidth : _collapsedWidth;
    final top = padding.top + kToolbarHeight + 6;
    final left = screen.width - width - _edgePad;
    return Offset(left.clamp(_edgePad, screen.width - _edgePad), top);
  }

  Size _childSize() {
    final box = _barKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) return box.size;
    return Size(
      _expanded ? _expandedWidth : _collapsedWidth,
      _approxHeight,
    );
  }

  Offset _clampOffset(Offset next, Size screen, EdgeInsets padding) {
    final child = _childSize();
    final minX = _edgePad;
    final maxX = (screen.width - child.width - _edgePad).clamp(
      minX,
      screen.width,
    );
    final minY = padding.top + kToolbarHeight + 4;
    final maxY = (screen.height - child.height - padding.bottom - _edgePad)
        .clamp(minY, screen.height);
    return Offset(
      next.dx.clamp(minX, maxX),
      next.dy.clamp(minY, maxY),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointerStart = event.position;
    _dragAccum = Offset.zero;
    _dragging = false;
  }

  void _onPointerMove(
    PointerMoveEvent event,
    Size screen,
    EdgeInsets padding,
  ) {
    if (_pointerStart == null) return;
    _dragAccum += event.delta;
    if (!_dragging && _dragAccum.distance >= _dragSlop) {
      _dragging = true;
    }
    if (!_dragging) return;
    final current = _offset ?? _defaultOffset(screen, padding);
    setState(() {
      _offset = _clampOffset(current + event.delta, screen, padding);
    });
  }

  void _onPointerUp(PointerUpEvent event) {
    final wasDragging = _dragging;
    _pointerStart = null;
    _dragAccum = Offset.zero;
    _dragging = false;
    if (wasDragging || _expanded) return;
    _expand();
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _pointerStart = null;
    _dragAccum = Offset.zero;
    _dragging = false;
  }

  @override
  Widget build(BuildContext context) {
    final tracker = sl<TaskTimerTracker>();
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final screen = media.size;
    final padding = media.padding;

    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) {
        if (!tracker.hasActiveTimer) {
          if (_expanded || _lastActiveTaskId != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              setState(() {
                _expanded = false;
                _lastActiveTaskId = null;
              });
            });
          }
          return const SizedBox.shrink();
        }

        final activeId = tracker.activeTaskId;
        if (activeId != _lastActiveTaskId) {
          _lastActiveTaskId = activeId;
        }

        final title = tracker.activeTaskTitle.trim().isEmpty
            ? l10n.trackTime
            : tracker.activeTaskTitle.trim();
        final elapsed = tracker.activeElapsedLabel ?? '00:00:00';
        final position = _clampOffset(
          _offset ?? _defaultOffset(screen, padding),
          screen,
          padding,
        );

        return Stack(
          children: [
            Positioned(
              left: position.dx,
              top: position.dy,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _onPointerDown,
                onPointerMove: (event) =>
                    _onPointerMove(event, screen, padding),
                onPointerUp: _onPointerUp,
                onPointerCancel: _onPointerCancel,
                child: AnimatedSize(
                  key: _barKey,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: _expanded ? _expandedWidth : _collapsedWidth,
                    ),
                    child: _expanded
                        ? TaskTrackingExpandedCard(
                            title: title,
                            elapsed: elapsed,
                            onCollapse: _collapse,
                            onStop: _stop,
                          )
                        : TaskTrackingCollapsedChip(elapsed: elapsed),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
