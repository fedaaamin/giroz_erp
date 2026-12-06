import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ProjectHomeByUsersXLabel extends StatelessWidget {
  const ProjectHomeByUsersXLabel({
    super.key,
    required this.name,
    this.isSelected = false,
  });

  final String name;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Transform.rotate(
        angle: -0.6,
        child: Text(
          name.isEmpty ? '—' : name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppColors.secondary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
