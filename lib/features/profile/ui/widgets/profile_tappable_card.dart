import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_theme_colors.dart';

class ProfileTappableCard extends StatefulWidget {
  const ProfileTappableCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<ProfileTappableCard> createState() => _ProfileTappableCardState();
}

class _ProfileTappableCardState extends State<ProfileTappableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(16);
    final canOpen = widget.onTap != null;
    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: Material(
        color: scheme.surface,
        elevation: canOpen ? 1 : 0,
        shadowColor: profileBlue.withValues(alpha: 0.2),
        borderRadius: radius,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: _setPressed,
          borderRadius: radius,
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: canOpen
                    ? profileBlue.withValues(alpha: 0.28)
                    : scheme.outlineVariant,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }

  void _setPressed(bool pressed) => setState(() => _pressed = pressed);
}
