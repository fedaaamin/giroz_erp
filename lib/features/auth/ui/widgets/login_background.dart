import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';


class LoginBackground extends StatelessWidget {
  const LoginBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background =
        isDark ? Theme.of(context).colorScheme.surface : AppColors.background;

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: DotPatternPainter(
                color: AppColors.secondary.withValues(alpha: 0.03),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: GlowOrb(
              color: AppColors.secondary.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            top: -80,
            right: -80,
            child: GlowOrb(
              color: AppColors.accentGreen.withValues(alpha: 0.08),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class GlowOrb extends StatelessWidget {
  const GlowOrb({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 256,
        height: 256,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

class DotPatternPainter extends CustomPainter {
  DotPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const step = 24.0;
    for (var y = 0.0; y < size.height; y += step) {
      for (var x = 0.0; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
