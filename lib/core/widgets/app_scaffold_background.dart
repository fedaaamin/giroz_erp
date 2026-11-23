import 'package:flutter/material.dart';

import '../themes/app_colors.dart';

/// Soft gradient atmosphere for modern screens.
class AppScaffoldBackground extends StatelessWidget {
  const AppScaffoldBackground({
    super.key,
    required this.child,
    this.showOrbs = true,
  });

  final Widget child;
  final bool showOrbs;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.scaffoldGradient(brightness),
      ),
      child: Stack(
        children: [
          if (showOrbs) ...[
            Positioned(
              top: -110,
              right: -70,
              child: _Orb(
                color: AppColors.secondary.withValues(
                  alpha: isDark ? 0.16 : 0.1,
                ),
                size: 260,
              ),
            ),
            Positioned(
              top: 180,
              left: -90,
              child: _Orb(
                color: AppColors.secondaryBright.withValues(
                  alpha: isDark ? 0.08 : 0.05,
                ),
                size: 180,
              ),
            ),
            Positioned(
              bottom: -120,
              left: -50,
              child: _Orb(
                color: AppColors.accentGreen.withValues(
                  alpha: isDark ? 0.12 : 0.08,
                ),
                size: 260,
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}
