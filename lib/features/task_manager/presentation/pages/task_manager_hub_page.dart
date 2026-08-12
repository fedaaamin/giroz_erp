import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_management_page.dart';

class TaskManagerHubPage extends StatelessWidget {
  const TaskManagerHubPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return TaskManagementPage(onHome: onBack);
  }
}
