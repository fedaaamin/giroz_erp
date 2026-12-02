import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_status_chip.dart';

/// Labels, icons and colors for tracker enums shown on manager screens.
String repStatusLabel(TrackerL10n l10n, RepStatus status) {
  return switch (status) {
    RepStatus.visiting => l10n.visiting,
    RepStatus.traveling => l10n.traveling,
    RepStatus.idle => l10n.idle,
  };
}

Color repStatusColor(RepStatus status) {
  return switch (status) {
    RepStatus.visiting => TrackerColors.success,
    RepStatus.traveling => TrackerColors.primary,
    RepStatus.idle => TrackerColors.warning,
  };
}

String taskPriorityLabel(TrackerL10n l10n, TaskPriority priority) {
  return switch (priority) {
    TaskPriority.high => l10n.priorityHigh,
    TaskPriority.medium => l10n.priorityMedium,
    TaskPriority.low => l10n.priorityLow,
  };
}

IconData taskPriorityIcon(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.high => Icons.priority_high,
    TaskPriority.medium => Icons.drag_handle,
    TaskPriority.low => Icons.low_priority,
  };
}

Color taskPriorityColor(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.high => TrackerColors.danger,
    TaskPriority.medium => TrackerColors.warning,
    TaskPriority.low => TrackerColors.info,
  };
}

String taskKindLabel(TrackerL10n l10n, VisitTaskKind kind) {
  return switch (kind) {
    VisitTaskKind.check => l10n.taskKindCheck,
    VisitTaskKind.shelf => l10n.taskKindShelf,
    VisitTaskKind.photo => l10n.taskKindPhoto,
    VisitTaskKind.file => l10n.taskKindFile,
  };
}

IconData taskKindIcon(VisitTaskKind kind) {
  return switch (kind) {
    VisitTaskKind.photo => Icons.photo_camera_outlined,
    VisitTaskKind.file => Icons.upload_file_outlined,
    VisitTaskKind.shelf => Icons.inventory_2_outlined,
    VisitTaskKind.check => Icons.task_alt_outlined,
  };
}

String approvalTypeLabel(TrackerL10n l10n, ApprovalType type) {
  return switch (type) {
    ApprovalType.newCustomer => l10n.approvalNewCustomer,
    ApprovalType.returnApproval => l10n.approvalReturn,
    ApprovalType.creditOverride => l10n.approvalCredit,
    ApprovalType.discount => l10n.approvalDiscount,
  };
}

String approvalStatusLabel(TrackerL10n l10n, ApprovalStatus status) {
  return switch (status) {
    ApprovalStatus.pending => l10n.pending,
    ApprovalStatus.approved => l10n.approved,
    ApprovalStatus.rejected => l10n.rejected,
  };
}

ManagerChipTone approvalStatusTone(ApprovalStatus status) {
  return switch (status) {
    ApprovalStatus.pending => ManagerChipTone.warning,
    ApprovalStatus.approved => ManagerChipTone.success,
    ApprovalStatus.rejected => ManagerChipTone.danger,
  };
}
