import 'package:flutter/material.dart';

class ProfileCardNudge extends StatefulWidget {
  const ProfileCardNudge({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<ProfileCardNudge> createState() => _ProfileCardNudgeState();
}

class _ProfileCardNudgeState extends State<ProfileCardNudge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _playOnce());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => _opened(child),
      child: widget.child,
    );
  }

  void _playOnce() {
    if (!mounted || _played || !widget.enabled) return;
    _played = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    _controller.forward();
  }

  Widget _opened(Widget? child) {
    final progress = Curves.easeOutCubic.transform(_controller.value);
    return Opacity(
      opacity: progress.clamp(0.0, 1.0),
      child: FractionalTranslation(
        translation: Offset(0, (1 - progress) * 0.18),
        child: child,
      ),
    );
  }
}
