import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_ui.dart';

/// Soft gradient card chrome shared by team/my request cards.
BoxDecoration requestSoftCardDecoration({
  required bool isDark,
  required ColorScheme scheme,
  double radius = 14,
  Color? borderColor,
  List<BoxShadow>? boxShadow,
}) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [scheme.surfaceContainerHigh, scheme.surface]
          : [Colors.white, const Color(0xFFF7FAFF)],
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: borderColor ??
          (isDark
              ? scheme.outline.withValues(alpha: 0.28)
              : Colors.white),
    ),
    boxShadow: boxShadow ?? HrUi.softShadow,
  );
}
