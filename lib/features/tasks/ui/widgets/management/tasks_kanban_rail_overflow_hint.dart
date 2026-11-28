import 'package:flutter/material.dart';

/// Bounce chevron when rail has statuses off-screen.
class TasksKanbanRailOverflowHint extends StatefulWidget {
  const TasksKanbanRailOverflowHint({
    super.key,
    required this.visible,
    required this.up,
  });

  final bool visible;
  final bool up;

  @override
  State<TasksKanbanRailOverflowHint> createState() =>
      _TasksKanbanRailOverflowHintState();
}

class _TasksKanbanRailOverflowHintState
    extends State<TasksKanbanRailOverflowHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offset;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _offset = Tween<double>(begin: 0, end: widget.up ? -4 : 4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacity = Tween<double>(begin: 0.45, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant TasksKanbanRailOverflowHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.up != widget.up) {
      _offset = Tween<double>(begin: 0, end: widget.up ? -4 : 4).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      );
    }
    if (oldWidget.visible != widget.visible) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.visible) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: widget.visible ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _offset.value),
              child: Opacity(opacity: _opacity.value, child: child),
            );
          },
          child: Container(
            width: double.infinity,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: widget.up ? Alignment.topCenter : Alignment.bottomCenter,
                end: widget.up ? Alignment.bottomCenter : Alignment.topCenter,
                colors: [
                  scheme.surfaceContainerLow,
                  scheme.surfaceContainerLow.withValues(alpha: 0),
                ],
              ),
            ),
            child: Icon(
              widget.up
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
