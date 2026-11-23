import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_data_by_user.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_home/project_home_by_users_status_keys.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_home/project_home_hex_color.dart';

List<BarChartGroupData> projectHomeByUsersBarGroups({
  required List<TaskStatusDataByUser> users,
  required List<TaskStatusDataItem> statusKeys,
  int? selectedUserIndex,
}) {
  return [
    for (var index = 0; index < users.length; index++)
      _groupForUser(
        index,
        users[index],
        statusKeys,
        isSelected: selectedUserIndex == index,
      ),
  ];
}

BarChartGroupData _groupForUser(
  int index,
  TaskStatusDataByUser user,
  List<TaskStatusDataItem> statusKeys, {
  required bool isSelected,
}) {
  final stacks = <BarChartRodStackItem>[];
  var fromY = 0.0;
  for (final key in statusKeys) {
    final count = projectHomeUserStatusCount(user, key.statusId).toDouble();
    final toY = fromY + count;
    if (count > 0) {
      stacks.add(
        BarChartRodStackItem(
          fromY,
          toY,
          projectHomeHexColor(key.statusBgColor) ?? AppColors.secondary,
        ),
      );
    }
    fromY = toY;
  }

  return BarChartGroupData(
    x: index,
    barRods: [
      BarChartRodData(
        toY: fromY <= 0 ? 0.01 : fromY,
        width: isSelected ? 26 : 22,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        rodStackItems: stacks,
        color: stacks.isEmpty
            ? AppColors.secondary.withValues(alpha: 0.15)
            : stacks.first.color,
        borderSide: isSelected
            ? const BorderSide(color: AppColors.secondary, width: 1.5)
            : BorderSide.none,
      ),
    ],
  );
}
