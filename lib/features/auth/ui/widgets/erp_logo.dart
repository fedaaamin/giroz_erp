import 'package:flutter/material.dart';
import 'package:giroz_erp/core/constants/app_assets.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ErpLogo extends StatefulWidget {
  const ErpLogo({super.key, this.size = 88});

  final double size;

  @override
  State<ErpLogo> createState() => _ErpLogoState();
}

class _ErpLogoState extends State<ErpLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _offset = Tween<double>(
      begin: 0,
      end: -10,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final borderColor = isDark
        ? Theme.of(context).colorScheme.outlineVariant
        : AppColors.outlineVariant;

    return AnimatedBuilder(
      animation: _offset,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _offset.value),
          child: child,
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        padding: EdgeInsets.all(widget.size * 0.1),
        decoration: BoxDecoration(
          color: AppColors.logoBackground(brightness),
          borderRadius: BorderRadius.circular(widget.size * 0.18),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.1),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          AppAssets.logoForBrightness(brightness),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, error, _) => Icon(
            Icons.hub_rounded,
            color: isDark ? Colors.white70 : AppColors.secondary,
            size: widget.size * 0.45,
          ),
        ),
      ),
    );
  }
}
