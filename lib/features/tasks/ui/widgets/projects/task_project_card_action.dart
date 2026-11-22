import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class TaskProjectCardAction extends StatelessWidget {
  const TaskProjectCardAction({
    super.key,
    required this.hasSubprojects,
    this.isExpanded = false,
    this.onToggleExpand,
    this.onLightSurface = false,
  });

  final bool hasSubprojects;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;
  final bool onLightSurface;

  @override
  Widget build(BuildContext context) {
    final canExpand = hasSubprojects && onToggleExpand != null;

    if (!canExpand) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.secondary.withValues(alpha: 0.08),
        ),
        child: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 12,
          color: AppColors.secondary,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggleExpand,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isExpanded
                ? AppColors.secondary
                : AppColors.secondary.withValues(alpha: 0.1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isExpanded
                    ? Icons.unfold_less_rounded
                    : Icons.unfold_more_rounded,
                size: 16,
                color: isExpanded ? Colors.white : AppColors.secondary,
              ),
              const SizedBox(width: 2),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  Icons.expand_more_rounded,
                  size: 18,
                  color: isExpanded ? Colors.white : AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
